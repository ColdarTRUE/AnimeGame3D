extends Node

## Tekst podpowiedzi wyświetlany pod celownikiem jako "[E] <prompt_text>"
@export var prompt_text: String = "Prześpij się"
@export var sleep_fade_out_duration: float = 0.65
@export var sleep_black_hold_duration: float = 0.30
@export var sleep_fade_in_duration: float = 0.75


func interact(caller: Node = null) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var player_node := caller if caller is Node3D else scene_root.find_child("Player", true, false)
	if player_node == null or not player_node.has_method("play_sleep_transition"):
		return
	var lighting := scene_root.find_child("LightingController", true, false)
	player_node.call(
		"play_sleep_transition",
		func() -> void:
			if lighting and is_instance_valid(lighting) and lighting.has_method("toggle_time_of_day"):
				lighting.call("toggle_time_of_day"),
		sleep_fade_out_duration,
		sleep_black_hold_duration,
		sleep_fade_in_duration
	)
