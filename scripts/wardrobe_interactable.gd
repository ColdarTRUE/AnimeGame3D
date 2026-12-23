extends Node

## Tekst podpowiedzi wyświetlany pod celownikiem jako "[E] <prompt_text>"
@export var prompt_text: String = "Zmień strój"


func interact(caller: Node = null) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var wardrobe_hud := scene_root.get_node_or_null("WardrobeHUD")
	if wardrobe_hud and wardrobe_hud.has_method("open_menu"):
		wardrobe_hud.call("open_menu", caller as Node3D)
