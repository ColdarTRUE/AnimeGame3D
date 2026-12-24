@tool
extends Node3D
class_name FurniturePart

## Wyciąga jedną grupę mebla (np. Bathtub, Couch, Washer, Dryer) z paczki GLB,
## centruje jej podstawę w (0, 0, 0) i skaluje do metrów. Działa też w edytorze.

@export var source_scene: PackedScene:
	set(value):
		source_scene = value
		_rebuild()

@export var part_name: String = "":
	set(value):
		part_name = value
		_rebuild()

@export var part_scale: float = 0.005:
	set(value):
		part_scale = value
		_rebuild()

var _container: Node3D


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if _container != null and is_instance_valid(_container):
		_container.queue_free()
		_container = null
	if not is_inside_tree() or source_scene == null or part_name.is_empty():
		return

	var inst := source_scene.instantiate()
	if inst == null:
		return
	var target := inst.find_child(part_name, true, false) as Node3D
	if target == null:
		inst.free()
		return

	# Oblicz pełny transform lokalny względem korzenia paczki, żeby zachować orientację osi.
	var rel_xform := Transform3D.IDENTITY
	var cur: Node = target
	while cur != null and cur != inst:
		if cur is Node3D:
			rel_xform = (cur as Node3D).transform * rel_xform
		cur = cur.get_parent()

	var meshes: Array[Dictionary] = []
	_collect_meshes(target, rel_xform, meshes)
	if meshes.is_empty():
		inst.free()
		return

	var bounds_init := false
	var aabb := AABB()
	for entry in meshes:
		var mi: MeshInstance3D = entry["node"]
		var xf: Transform3D = entry["xform"]
		var maabb := xf * mi.mesh.get_aabb()
		if not bounds_init:
			aabb = maabb
			bounds_init = true
		else:
			aabb = aabb.merge(maabb)

	var center_xz := Vector3(aabb.position.x + aabb.size.x * 0.5, aabb.position.y, aabb.position.z + aabb.size.z * 0.5)
	_container = Node3D.new()
	_container.name = "_PartMeshes"
	_container.scale = Vector3.ONE * part_scale
	add_child(_container)

	for entry in meshes:
		var src: MeshInstance3D = entry["node"]
		var xf: Transform3D = entry["xform"]
		var dst := MeshInstance3D.new()
		dst.mesh = src.mesh
		for s_idx in range(src.get_surface_override_material_count()):
			var ov := src.get_surface_override_material(s_idx)
			if ov != null:
				dst.set_surface_override_material(s_idx, ov)
		dst.transform = Transform3D(xf.basis, xf.origin - center_xz)
		_container.add_child(dst)

	inst.free()


func _collect_meshes(node: Node, xform: Transform3D, out: Array[Dictionary]) -> void:
	if node is MeshInstance3D and (node as MeshInstance3D).mesh != null:
		out.append({"node": node, "xform": xform})
	for child in node.get_children():
		var child_xf := xform * (child as Node3D).transform if child is Node3D else xform
		_collect_meshes(child, child_xf, out)
