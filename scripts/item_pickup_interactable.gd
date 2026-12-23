extends Area3D

@export var prompt_text: String = "Podnieś papierosa"
@export var collect_message: String = "Zebrano papierosa"
@export var item_id: String = "cigarette"
@export var item_name: String = "Papieros"
@export_multiline var item_description: String = "Znaleziony na biurku."
@export var item_icon: Texture2D
@export var pickup_target: NodePath = NodePath("..")
@export var toast_hold_seconds: float = 2.6
@export var toast_fade_seconds: float = 0.45
@export var pickup_sound: AudioStream
@export var pickup_volume_db: float = -10.0

var _collected: bool = false


func interact(caller: Node = null) -> void:
	if _collected:
		return
	_collected = true
	monitorable = false
	for child in get_children():
		if child is CollisionShape3D:
			(child as CollisionShape3D).disabled = true

	var target := get_node_or_null(pickup_target)
	if target and target is Node3D:
		(target as Node3D).visible = false

	var player_node := caller
	if player_node == null or not player_node.has_method("collect_card"):
		var tree := get_tree()
		if tree and tree.current_scene:
			player_node = tree.current_scene.find_child("Player", true, false)

	var icon_tex := item_icon
	if icon_tex == null and item_id == "cigarette":
		icon_tex = _create_cigarette_icon()

	if player_node:
		if player_node.has_method("collect_card"):
			player_node.call("collect_card", {
				"id": item_id,
				"name": item_name,
				"description": item_description,
				"texture": icon_tex,
			})
		if player_node.has_method("show_pickup_toast"):
			player_node.call("show_pickup_toast", collect_message, toast_hold_seconds, toast_fade_seconds, pickup_sound, pickup_volume_db)

	if target and is_instance_valid(target):
		target.queue_free()
	else:
		queue_free()


func _create_cigarette_icon() -> ImageTexture:
	var res := 64
	var img := Image.create(res, res, false, Image.FORMAT_RGBA8)
	var dir := Vector2(1.0, -1.0).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var center := Vector2(31.5, 31.5)
	var half_len := 23.0
	var half_thick := 4.4

	for y in range(res):
		for x in range(res):
			var p := Vector2(float(x), float(y)) - center
			var along := p.dot(dir)
			var across := absf(p.dot(perp))
			var edge_x := half_len - absf(along)
			var edge_y := half_thick - across
			if edge_x < -1.2 or edge_y < -1.2:
				continue
			var border_a := clampf(minf(edge_x + 1.0, edge_y + 1.0), 0.0, 1.0)
			if border_a <= 0.01:
				continue

			var is_outline := (edge_x < 0.8 or edge_y < 0.8)
			var col := Color(0.14, 0.14, 0.18, border_a)
			if not is_outline:
				var shade := 1.0 - clampf((p.dot(perp) / half_thick) * 0.16, -0.15, 0.22)
				if along < -8.0:
					# Filtr korkowy
					col = Color(0.84 * shade, 0.58 * shade, 0.28 * shade, border_a)
				elif along < -6.2:
					# Złoty pasek
					col = Color(0.88 * shade, 0.72 * shade, 0.26 * shade, border_a)
				elif along > 20.5:
					# Tytoń na końcu
					col = Color(0.45 * shade, 0.28 * shade, 0.16 * shade, border_a)
				else:
					# Biała bibułka
					col = Color(0.95 * shade, 0.94 * shade, 0.91 * shade, border_a)
			img.set_pixel(x, y, col)

	return ImageTexture.create_from_image(img)
