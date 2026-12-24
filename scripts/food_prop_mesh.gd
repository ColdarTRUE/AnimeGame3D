@tool
extends MeshInstance3D
class_name FoodPropMesh

## Lekki loader pojedynczego dania (opcjonalny talerz/miska + potrawa) z paczki NewLuaStudios_FoodPack_FBX.
## Działa również w edytorze (@tool), wyciąga wskazane siatki bez kolizji, wyrównuje spód do Y = 0.0,
## skaluje do naturalnych wymiarów i nakłada standardowo oświetlany materiał (ciemnieje w nocy).

const _CACHE_VERSION: String = "v2"

static var _extracted_scene_cache: Dictionary = {}
static var _combined_mesh_cache: Dictionary = {}

@export var source_fbx: PackedScene:
	set(value):
		source_fbx = value
		_request_rebuild()

@export var food_node_name: String = "SM_Food_Chicken_01":
	set(value):
		food_node_name = value
		_request_rebuild()

@export var dish_node_name: String = "SM_Dish_A":
	set(value):
		dish_node_name = value
		_request_rebuild()

@export var raw_food_y_offset: float = 0.018:
	set(value):
		raw_food_y_offset = value
		_request_rebuild()

@export var target_scale: float = 0.34:
	set(value):
		target_scale = value
		_request_rebuild()

@export var prop_material: Material:
	set(value):
		prop_material = value
		_request_rebuild()

@export var prompt_text: String = "Zjedz"
@export var item_id: String = ""
@export var eat_sound: AudioStream
@export var eat_volume_db: float = -10.0

var _rebuild_queued: bool = false
var _is_eaten: bool = false
var _interact_body: StaticBody3D
var _interact_shape: CollisionShape3D
var _eat_audio: AudioStreamPlayer3D
var _eat_fallback_stream: AudioStreamWAV


func _init() -> void:
	if Engine.is_editor_hint():
		_request_rebuild()


func _ready() -> void:
	_rebuild_queued = false
	if Engine.is_editor_hint():
		_build_meal_mesh(true)
		return
	add_to_group(&"food_props")
	_build_meal_mesh(true)
	_setup_interact_collider()
	_setup_eat_audio()
	apply_eaten_state()


func get_item_id() -> String:
	return item_id.strip_edges() if not item_id.strip_edges().is_empty() else String(name)


func interact(_caller: Node = null) -> void:
	if _is_eaten or Engine.is_editor_hint():
		return
	_is_eaten = true
	_play_eat_sound()
	if SaveManager:
		SaveManager.mark_item_collected(get_item_id())
	apply_eaten_state()


func _setup_eat_audio() -> void:
	if _eat_audio != null:
		return
	_eat_audio = AudioStreamPlayer3D.new()
	_eat_audio.name = "EatAudio"
	_eat_audio.bus = &"SFX"
	_eat_audio.volume_db = eat_volume_db
	add_child(_eat_audio)
	if eat_sound == null:
		_eat_fallback_stream = _create_eat_sfx_stream()


func _play_eat_sound() -> void:
	if _eat_audio == null:
		return
	var st: AudioStream = eat_sound if eat_sound != null else _eat_fallback_stream
	if st == null:
		return
	_eat_audio.stream = st
	_eat_audio.volume_db = eat_volume_db
	_eat_audio.pitch_scale = randf_range(0.95, 1.06)
	_eat_audio.play()


func _create_eat_sfx_stream() -> AudioStreamWAV:
	# Krótki placeholder: delikatny chrup/odłożenie na talerz ceramiczny.
	var sample_rate := 44100
	var duration := 0.22
	var count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9103
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(count)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.25)
		var crunch := lp * exp(-t * 28.0) * 0.45
		var clink_t := maxf(t - 0.11, 0.0)
		var clink := (sin(TAU * 1850.0 * clink_t) * 0.35 + sin(TAU * 2760.0 * clink_t) * 0.18) * exp(-clink_t * 52.0) if t >= 0.11 else 0.0
		var fade := minf(norm_t * 40.0, 1.0) * minf((1.0 - norm_t) * 20.0, 1.0)
		var s := clampf((crunch + clink) * fade * 0.85, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(s * 32767.0)), -32768, 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav


func apply_eaten_state() -> void:
	var eaten := SaveManager != null and SaveManager.is_item_collected(get_item_id())
	_is_eaten = eaten
	if eaten:
		var has_dish := not dish_node_name.strip_edges().is_empty()
		if has_dish:
			_build_meal_mesh(false)
			visible = true
		else:
			visible = false
	else:
		_build_meal_mesh(true)
		visible = true
	if _interact_body != null:
		_interact_body.collision_layer = 0 if eaten else 1
	if _interact_shape != null:
		_interact_shape.disabled = eaten


func _setup_interact_collider() -> void:
	if _interact_body != null:
		return
	_interact_body = StaticBody3D.new()
	_interact_body.name = "InteractBody"
	_interact_body.collision_layer = 1
	_interact_body.collision_mask = 0
	_interact_shape = CollisionShape3D.new()
	var box := BoxShape3D.new()
	var bounds := mesh.get_aabb() if mesh != null else AABB(Vector3(-0.14, 0.0, -0.14), Vector3(0.28, 0.12, 0.28))
	box.size = Vector3(maxf(bounds.size.x, 0.22), maxf(bounds.size.y, 0.12), maxf(bounds.size.z, 0.22))
	_interact_shape.shape = box
	_interact_shape.position = bounds.position + box.size * 0.5
	_interact_body.add_child(_interact_shape)
	add_child(_interact_body)


func _request_rebuild() -> void:
	if _rebuild_queued:
		return
	if not is_node_ready() and not Engine.is_editor_hint():
		return
	_rebuild_queued = true
	call_deferred("_deferred_rebuild")


func _deferred_rebuild() -> void:
	_rebuild_queued = false
	_build_meal_mesh(not _is_eaten)


func _build_meal_mesh(include_food: bool = true) -> void:
	if source_fbx == null:
		return
	var safe_scale: float = target_scale if absf(target_scale) > 0.001 else 0.34
	var fbx_path: String = source_fbx.resource_path
	var cache_fbx_key: String = "%s|%s" % [_CACHE_VERSION, fbx_path]
	var mat_key: String = prop_material.resource_path if prop_material != null else ""
	var food_key: String = food_node_name.strip_edges() if include_food else ""
	var combo_key: String = "%s|%s|%s|%.4f|%.4f|%s" % [
		cache_fbx_key, dish_node_name.strip_edges(), food_key,
		raw_food_y_offset, safe_scale, mat_key
	]
	if _combined_mesh_cache.has(combo_key):
		mesh = _combined_mesh_cache[combo_key] as ArrayMesh
		cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		return

	_ensure_scene_extracted(source_fbx, cache_fbx_key)
	var scene_map: Dictionary = _extracted_scene_cache.get(cache_fbx_key, {}) as Dictionary
	if scene_map.is_empty():
		push_warning("FoodPropMesh [%s]: nie udało się wyciągnąć żadnych siatek z '%s'." % [name, fbx_path])
		return

	var out_mesh := ArrayMesh.new()
	out_mesh.resource_name = "%s_%s" % [dish_node_name.strip_edges(), food_key]

	var clean_dish: String = dish_node_name.strip_edges()
	if not clean_dish.is_empty():
		var dish_surfaces: Array = _find_surfaces_in_map(scene_map, clean_dish)
		if dish_surfaces.is_empty():
			push_warning("FoodPropMesh [%s]: nie znaleziono węzła naczynia '%s' w '%s'." % [name, clean_dish, fbx_path])
		else:
			_append_scaled_surfaces(out_mesh, dish_surfaces, 0.0, safe_scale)

	if include_food and not food_key.is_empty():
		var food_surfaces: Array = _find_surfaces_in_map(scene_map, food_key)
		if food_surfaces.is_empty():
			push_warning("FoodPropMesh [%s]: nie znaleziono węzła jedzenia '%s' w '%s'." % [name, food_key, fbx_path])
		else:
			var y_off: float = raw_food_y_offset if not clean_dish.is_empty() else 0.0
			_append_scaled_surfaces(out_mesh, food_surfaces, y_off, safe_scale)

	if out_mesh.get_surface_count() <= 0:
		push_warning("FoodPropMesh [%s]: wygenerowana siatka ma 0 powierzchni (dish='%s', food='%s')." % [name, clean_dish, food_key])
		return

	_combined_mesh_cache[combo_key] = out_mesh
	mesh = out_mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


static func _find_surfaces_in_map(scene_map: Dictionary, target_name: String) -> Array:
	if scene_map.has(target_name):
		return scene_map[target_name] as Array

	var target_lower: String = target_name.to_lower()
	var target_norm: String = target_lower.replace(".", "_").replace("-", "_").replace(" ", "_")

	for k_var in scene_map.keys():
		var key_str: String = String(k_var)
		if key_str.to_lower() == target_lower:
			return scene_map[k_var] as Array

	for k_var in scene_map.keys():
		var key_str: String = String(k_var)
		var key_norm: String = key_str.to_lower().replace(".", "_").replace("-", "_").replace(" ", "_")
		if key_norm == target_norm or key_norm.begins_with(target_norm):
			return scene_map[k_var] as Array

	return []


static func _ensure_scene_extracted(packed: PackedScene, cache_key: String) -> void:
	if _extracted_scene_cache.has(cache_key):
		return

	var node_map: Dictionary = {}
	var inst: Node = packed.instantiate()
	if inst == null:
		_extracted_scene_cache[cache_key] = node_map
		return

	_collect_meshes_recursive(inst, inst, Transform3D.IDENTITY, node_map)
	inst.free()
	_extracted_scene_cache[cache_key] = node_map


static func _collect_meshes_recursive(root: Node, cur: Node, parent_xform: Transform3D, out_map: Dictionary) -> void:
	var cur_xform: Transform3D = parent_xform
	if cur is Node3D:
		cur_xform = parent_xform * (cur as Node3D).transform

	if cur is MeshInstance3D:
		var mi := cur as MeshInstance3D
		if mi.mesh != null and mi.mesh.get_surface_count() > 0:
			var normalized: Array = _extract_upright_bottom_centered_surfaces(mi.mesh, cur_xform.basis)
			if not normalized.is_empty():
				var own_name: String = String(mi.name)
				out_map[own_name] = normalized
				var parent_node: Node = mi.get_parent()
				if parent_node != null and parent_node != root:
					var p_name: String = String(parent_node.name)
					if not p_name.is_empty() and not out_map.has(p_name):
						out_map[p_name] = normalized
				var res_name: String = String(mi.mesh.resource_name)
				if not res_name.is_empty() and not out_map.has(res_name):
					out_map[res_name] = normalized

	for child in cur.get_children():
		_collect_meshes_recursive(root, child, cur_xform, out_map)


static func _extract_upright_bottom_centered_surfaces(src_mesh: Mesh, node_basis: Basis) -> Array:
	var rot_only: Basis = node_basis.orthonormalized()
	var bake_basis: Basis = node_basis
	if bake_basis.determinant() < 0.0:
		var scale_vec: Vector3 = node_basis.get_scale()
		bake_basis = Basis(
			rot_only.x * absf(scale_vec.x),
			rot_only.y * absf(scale_vec.y),
			rot_only.z * absf(scale_vec.z)
		)

	var raw_surfaces: Array = []
	var min_v := Vector3(INF, INF, INF)
	var max_v := Vector3(-INF, -INF, -INF)

	for s_idx in range(src_mesh.get_surface_count()):
		var arrays: Array = src_mesh.surface_get_arrays(s_idx)
		if arrays.is_empty():
			continue
		var verts_var: Variant = arrays[Mesh.ARRAY_VERTEX]
		if not (verts_var is PackedVector3Array):
			continue
		var src_verts := verts_var as PackedVector3Array
		if src_verts.is_empty():
			continue

		var dst_verts := PackedVector3Array()
		dst_verts.resize(src_verts.size())
		for i in range(src_verts.size()):
			var tv: Vector3 = bake_basis * src_verts[i]
			dst_verts[i] = tv
			min_v.x = minf(min_v.x, tv.x)
			min_v.y = minf(min_v.y, tv.y)
			min_v.z = minf(min_v.z, tv.z)
			max_v.x = maxf(max_v.x, tv.x)
			max_v.y = maxf(max_v.y, tv.y)
			max_v.z = maxf(max_v.z, tv.z)
		arrays[Mesh.ARRAY_VERTEX] = dst_verts

		var norms_var: Variant = arrays[Mesh.ARRAY_NORMAL]
		if norms_var is PackedVector3Array:
			var src_norms := norms_var as PackedVector3Array
			var dst_norms := PackedVector3Array()
			dst_norms.resize(src_norms.size())
			for i in range(src_norms.size()):
				var tn: Vector3 = rot_only * src_norms[i]
				dst_norms[i] = tn.normalized() if tn.length_squared() > 0.0001 else Vector3.UP
			arrays[Mesh.ARRAY_NORMAL] = dst_norms

		var tangs_var: Variant = arrays[Mesh.ARRAY_TANGENT]
		if tangs_var is PackedFloat32Array:
			var src_tangs := tangs_var as PackedFloat32Array
			if src_tangs.size() == src_verts.size() * 4:
				var dst_tangs := PackedFloat32Array()
				dst_tangs.resize(src_tangs.size())
				for i in range(src_verts.size()):
					var base: int = i * 4
					var tt: Vector3 = rot_only * Vector3(src_tangs[base], src_tangs[base + 1], src_tangs[base + 2])
					if tt.length_squared() > 0.0001:
						tt = tt.normalized()
					dst_tangs[base] = tt.x
					dst_tangs[base + 1] = tt.y
					dst_tangs[base + 2] = tt.z
					dst_tangs[base + 3] = src_tangs[base + 3]
				arrays[Mesh.ARRAY_TANGENT] = dst_tangs

		raw_surfaces.append({
			"arrays": arrays,
			"material": src_mesh.surface_get_material(s_idx),
		})

	if raw_surfaces.is_empty():
		return []

	# Zabezpieczenie tylko wtedy, gdyby rzeczywisty rozmiar po transformacji był w cm (>10 m) lub mm (<2 cm)
	var span_xz: float = maxf(max_v.x - min_v.x, max_v.z - min_v.z)
	var unit_fix: float = 1.0
	if span_xz > 10.0:
		unit_fix = 0.01
	elif span_xz > 0.00001 and span_xz < 0.02:
		unit_fix = 100.0

	var pivot_shift := Vector3((min_v.x + max_v.x) * 0.5, min_v.y, (min_v.z + max_v.z) * 0.5)
	for surf_entry in raw_surfaces:
		var s_dict := surf_entry as Dictionary
		var arr: Array = s_dict["arrays"] as Array
		var v_arr := arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
		for i in range(v_arr.size()):
			v_arr[i] = (v_arr[i] - pivot_shift) * unit_fix
		arr[Mesh.ARRAY_VERTEX] = v_arr

	return raw_surfaces


func _append_scaled_surfaces(out_mesh: ArrayMesh, surfaces: Array, raw_y_offset: float, scale_factor: float) -> void:
	var y_shift := Vector3(0.0, raw_y_offset, 0.0)
	for surf_entry in surfaces:
		var s_dict := surf_entry as Dictionary
		var base_arr: Array = s_dict["arrays"] as Array
		var dup_arr: Array = base_arr.duplicate()
		var src_v := base_arr[Mesh.ARRAY_VERTEX] as PackedVector3Array
		var scaled_v := PackedVector3Array()
		scaled_v.resize(src_v.size())
		for i in range(src_v.size()):
			scaled_v[i] = (src_v[i] + y_shift) * scale_factor
		dup_arr[Mesh.ARRAY_VERTEX] = scaled_v

		var surf_idx: int = out_mesh.get_surface_count()
		out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, dup_arr)
		var fallback_mat: Material = s_dict.get("material") as Material
		if prop_material != null:
			out_mesh.surface_set_material(surf_idx, prop_material)
		elif fallback_mat != null:
			out_mesh.surface_set_material(surf_idx, fallback_mat)
