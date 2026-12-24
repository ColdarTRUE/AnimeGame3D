extends Area3D

@export var prompt_text: String = "Włącz prysznic"

var _magician: Node


func _resolve_magician() -> Node:
	if _magician == null or not is_instance_valid(_magician):
		var sr := get_tree().current_scene if get_tree() else null
		if sr != null:
			_magician = sr.find_child("Magician", true, false)
	return _magician


func get_interact_prompt() -> String:
	var mag := _resolve_magician()
	if mag != null:
		prompt_text = "Wyłącz prysznic" if bool(mag.get("player_shower_on")) else "Włącz prysznic"
	return prompt_text


func interact(_player: Node = null) -> void:
	var mag := _resolve_magician()
	if mag == null or not mag.has_method("set_player_shower_on"):
		return
	var next_on := not bool(mag.get("player_shower_on"))
	prompt_text = "Wyłącz prysznic" if next_on else "Włącz prysznic"
	mag.call("set_player_shower_on", next_on)
