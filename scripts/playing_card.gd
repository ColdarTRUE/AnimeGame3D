@tool
extends Node3D

## Mapa opisów kart powiązana z nazwą pliku tekstury (np. "card_spades_Q" dla card_spades_Q.png).
## Nową kartę wystarczy dopisać tutaj lub ustawić pola w Inspektorze.
const CARD_CATALOG: Dictionary = {
	"card_spades_Q": {
		"id": "queen_of_spades",
		"name": "Królowa Pik",
		"description": "Królowa Pik — znaleziona na biurku.",
	},
}

@export var card_texture: Texture2D:
	set(value):
		card_texture = value
		_refresh_card_visuals()

@export var back_texture: Texture2D:
	set(value):
		back_texture = value
		_refresh_card_visuals()

@export var back_fallback_color: Color = Color(0.15, 0.22, 0.42, 1.0):
	set(value):
		back_fallback_color = value
		_refresh_card_visuals()

@export var card_width: float = 0.063:
	set(value):
		card_width = maxf(value, 0.005)
		_refresh_card_visuals()

@export var card_height: float = 0.088:
	set(value):
		card_height = maxf(value, 0.005)
		_refresh_card_visuals()

@export var crop_transparent_margins: bool = true:
	set(value):
		crop_transparent_margins = value
		_refresh_card_visuals()

@export_group("Interakcja i komunikat")
@export var collectible: bool = true
@export var card_id: String = ""
@export var card_name: String = ""
@export_multiline var card_description: String = ""
@export var prompt_text: String = "Podnieś kartę"
@export var collect_message: String = "Zebrano kartę"
@export var toast_hold_seconds: float = 2.6
@export var toast_fade_seconds: float = 0.45
@export var pickup_sound: AudioStream
@export var pickup_volume_db: float = -10.0

@onready var front_mesh: MeshInstance3D = get_node_or_null("FrontMesh") as MeshInstance3D
@onready var back_mesh: MeshInstance3D = get_node_or_null("BackMesh") as MeshInstance3D
@onready var interact_area: Area3D = get_node_or_null("InteractArea") as Area3D
@onready var interact_col: CollisionShape3D = get_node_or_null("InteractArea/CollisionShape3D") as CollisionShape3D

var _collected: bool = false


func _ready() -> void:
	_refresh_card_visuals()
	if not Engine.is_editor_hint() and interact_area:
		interact_area.monitorable = collectible
		if interact_col:
			interact_col.disabled = not collectible


func interact(caller: Node = null) -> void:
	if Engine.is_editor_hint() or not collectible or _collected:
		return
	_collected = true
	visible = false
	if interact_area:
		interact_area.monitorable = false
	if interact_col:
		interact_col.disabled = true
	_register_card_with_player(caller)
	queue_free()


func get_card_entry() -> Dictionary:
	var stem := ""
	if card_texture != null and not card_texture.resource_path.is_empty():
		stem = card_texture.resource_path.get_file().get_basename()
	var catalog_info: Dictionary = CARD_CATALOG.get(stem, {}) as Dictionary
	var resolved_id := card_id.strip_edges()
	if resolved_id.is_empty():
		resolved_id = str(catalog_info.get("id", stem if not stem.is_empty() else String(name)))
	var resolved_name := card_name.strip_edges()
	if resolved_name.is_empty():
		resolved_name = str(catalog_info.get("name", "Karta (%s)" % resolved_id))
	var resolved_desc := card_description.strip_edges()
	if resolved_desc.is_empty():
		resolved_desc = str(catalog_info.get("description", "%s — zebrana karta." % resolved_name))
	return {
		"id": resolved_id,
		"name": resolved_name,
		"description": resolved_desc,
		"texture": card_texture,
	}


func _register_card_with_player(caller: Node) -> void:
	var target_player: Node = caller
	if target_player == null or not target_player.has_method("collect_card"):
		var tree := get_tree()
		if tree and tree.current_scene:
			target_player = tree.current_scene.find_child("Player", true, false)
	if target_player and target_player.has_method("collect_card"):
		target_player.call("collect_card", get_card_entry())
	if target_player and target_player.has_method("show_pickup_toast"):
		target_player.call("show_pickup_toast", collect_message, toast_hold_seconds, toast_fade_seconds, pickup_sound, pickup_volume_db)


func _refresh_card_visuals() -> void:
	if not is_inside_tree():
		return
	if front_mesh == null:
		front_mesh = get_node_or_null("FrontMesh") as MeshInstance3D
	if back_mesh == null:
		back_mesh = get_node_or_null("BackMesh") as MeshInstance3D
	if front_mesh == null or back_mesh == null:
		return

	var shared_quad := front_mesh.mesh as QuadMesh
	if shared_quad == null:
		shared_quad = QuadMesh.new()
	shared_quad.size = Vector2(card_width, card_height)
	front_mesh.mesh = shared_quad
	back_mesh.mesh = shared_quad

	front_mesh.position = Vector3.ZERO
	front_mesh.rotation = Vector3(-PI / 2.0, 0.0, 0.0)
	back_mesh.position = Vector3.ZERO
	back_mesh.rotation = Vector3(PI / 2.0, 0.0, 0.0)

	front_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	back_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	front_mesh.material_override = _build_face_material(card_texture, Color.WHITE)
	back_mesh.material_override = _build_face_material(back_texture, back_fallback_color)


func _build_face_material(tex: Texture2D, fallback_col: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.roughness = 0.65
	if tex != null:
		mat.albedo_texture = tex
		mat.albedo_color = Color.WHITE
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mat.alpha_scissor_threshold = 0.5
		mat.alpha_antialiasing_mode = BaseMaterial3D.ALPHA_ANTIALIASING_OFF
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		var uv_crop := _compute_uv_crop(tex)
		mat.uv1_offset = Vector3(uv_crop.position.x, uv_crop.position.y, 0.0)
		mat.uv1_scale = Vector3(uv_crop.size.x, uv_crop.size.y, 1.0)
	else:
		mat.albedo_texture = null
		mat.albedo_color = fallback_col
		mat.transparency = BaseMaterial3D.TRANSPARENCY_DISABLED
	return mat


func _compute_uv_crop(tex: Texture2D) -> Rect2:
	if not crop_transparent_margins or tex == null:
		return Rect2(0.0, 0.0, 1.0, 1.0)
	var img := tex.get_image()
	if img == null or img.is_empty() or img.is_compressed():
		return Rect2(0.0, 0.0, 1.0, 1.0)
	var tex_size := img.get_size()
	if tex_size.x <= 0 or tex_size.y <= 0:
		return Rect2(0.0, 0.0, 1.0, 1.0)
	var used := img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0 or used.size == tex_size:
		return Rect2(0.0, 0.0, 1.0, 1.0)
	return Rect2(
		float(used.position.x) / float(tex_size.x),
		float(used.position.y) / float(tex_size.y),
		float(used.size.x) / float(tex_size.x),
		float(used.size.y) / float(tex_size.y)
	)
