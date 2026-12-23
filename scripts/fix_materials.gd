@tool
extends EditorScript

func _run() -> void:
	var dir_path := "res://materials/"
	var dir := DirAccess.open(dir_path)
	if not dir:
		push_error("Nie znaleziono folderu: " + dir_path)
		return

	var count := 0
	for file_name in dir.get_files():
		if not file_name.ends_with(".tres"):
			continue
		var full_path := dir_path + file_name
		var mat := load(full_path)
		if mat is BaseMaterial3D:
			mat.shading_mode = BaseMaterial3D.SHADING_MODE_PER_PIXEL
			mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
			mat.specular_mode = BaseMaterial3D.SPECULAR_TOON
			ResourceSaver.save(mat, full_path)
			count += 1

	print("Zaktualizowano materiałów: ", count)
