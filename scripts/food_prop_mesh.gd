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

var _rebuild_queued: bool = false


func _init() -> void:
	if Engine.is_editor_hint():
		_request_rebuild()


func _ready() -> void:
	_rebuild_queued = false
	_build_meal_mesh()


func _request_rebuild() -> void:
	if _rebuild_queued:
		return
	if not is_node_ready() and not Engine.is_editor_hint():
		return
	_rebuild_queued = true
	call_deferred("_deferred_rebuild")


func _deferred_rebuild() -> void:
	_rebuild_queued = false
	_build_meal_mesh()


func _build_meal_mesh() -> void:
	if source_fbx == null:
		return
	var safe_scale: float = target_scale if absf(target_scale) > 0.001 else 0.34
	var fbx_path: String = source_fbx.resource_path
	var cache_fbx_key: String = "%s|%s" % [_CACHE_VERSION, fbx_path]
	var mat_key: String = prop_material.resource_path if prop_material != null else ""
	var combo_key: String = "%s|%s|%s|%.4f|%.4f|%s" % [
		cache_fbx_key, dish_node_name.strip_edges(), food_node_name.strip_edges(),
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
	out_mesh.resource_name = "%s_%s" % [dish_node_name.strip_edges(), food_node_name.strip_edges()]

	var clean_dish: String = dish_node_name.strip_edges()
	if not clean_dish.is_empty():
		var dish_surfaces: Array = _find_surfaces_in_map(scene_map, clean_dish)
		if dish_surfaces.is_empty():
			push_warning("FoodPropMesh [%s]: nie znaleziono węzła naczynia '%s' w '%s'." % [name, clean_dish, fbx_path])
		else:
			_append_scaled_surfaces(out_mesh, dish_surfaces, 0.0, safe_scale)

	var clean_food: String = food_node_name.strip_edges()
	if not clean_food.is_empty():
		var food_surfaces: Array = _find_surfaces_in_map(scene_map, clean_food)
		if food_surfaces.is_empty():
			push_warning("FoodPropMesh [%s]: nie znaleziono węzła jedzenia '%s' w '%s'." % [name, clean_food, fbx_path])
		else:
			var y_off: float = raw_food_y_offset if not clean_dish.is_empty() else 0.0
			_append_scaled_surfaces(out_mesh, food_surfaces, y_off, safe_scale)

	if out_mesh.get_surface_count() <= 0:
		push_warning("FoodPropMesh [%s]: wygenerowana siatka ma 0 powierzchni (dish='%s', food='%s')." % [name, clean_dish, clean_food])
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
