@tool
extends MeshInstance3D

static var _mesh_cache: Dictionary = {}

@export var source_glb: PackedScene
@export var target_mesh_node: String = "Object_6"
@export var fallback_mesh_name: String = "Object_1"
@export var target_scale: float = 0.056
@export var prop_material: Material


func _ready() -> void:
	_build_centered_mesh()


func _build_centered_mesh() -> void:
	if source_glb == null:
		return
	var glb_path := source_glb.resource_path
	var cache_key := "%s|%s|%s|%.5f" % [glb_path, target_mesh_node, fallback_mesh_name, target_scale]
	if _mesh_cache.has(cache_key):
		mesh = _mesh_cache[cache_key] as ArrayMesh
		position = Vector3.ZERO
		rotation = Vector3.ZERO
		scale = Vector3.ONE
		return

	var inst := source_glb.instantiate()
	if inst == null:
		return

	var src_node := inst.find_child(target_mesh_node, true, false) as MeshInstance3D
	if src_node == null and not fallback_mesh_name.is_empty():
		src_node = _find_by_mesh_name(inst, fallback_mesh_name)
	if src_node == null or src_node.mesh == null:
		inst.free()
		return

	var src_mesh := src_node.mesh
	if src_mesh.get_surface_count() <= 0:
		inst.free()
		return

	var aabb := src_mesh.get_aabb()
	var center := aabb.get_center()
	var out_mesh := ArrayMesh.new()
	out_mesh.resource_name = target_mesh_node

	for s_idx in range(src_mesh.get_surface_count()):
		var arrays := src_mesh.surface_get_arrays(s_idx)
		if arrays.is_empty():
			continue
		var verts: Variant = arrays[Mesh.ARRAY_VERTEX]
		if verts is PackedVector3Array:
			var v_arr := verts as PackedVector3Array
			var centered := PackedVector3Array()
			centered.resize(v_arr.size())
			for i in range(v_arr.size()):
				centered[i] = (v_arr[i] - center) * target_scale
			arrays[Mesh.ARRAY_VERTEX] = centered
		out_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		if prop_material != null:
			out_mesh.surface_set_material(s_idx, prop_material)
		elif src_mesh.surface_get_material(s_idx) != null:
			out_mesh.surface_set_material(s_idx, src_mesh.surface_get_material(s_idx))

	inst.free()
	_mesh_cache[cache_key] = out_mesh
	mesh = out_mesh
	position = Vector3.ZERO
	rotation = Vector3.ZERO
	scale = Vector3.ONE


func _find_by_mesh_name(root: Node, m_name: String) -> MeshInstance3D:
	if root is MeshInstance3D:
		var mi := root as MeshInstance3D
		if mi.mesh != null and String(mi.mesh.resource_name) == m_name:
			return mi
	for child in root.get_children():
		var found := _find_by_mesh_name(child, m_name)
		if found != null:
			return found
	return null
