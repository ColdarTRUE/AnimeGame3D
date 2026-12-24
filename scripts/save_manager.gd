extends Node

const SAVE_PATH: String = "user://save.cfg"

var seen_cutscenes: Array[String] = []
var collected_items: Array[String] = []
var _cfg: ConfigFile = ConfigFile.new()


func _ready() -> void:
	_load_file()


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func mark_cutscene_seen(id: String) -> void:
	var cid := id.strip_edges()
	if cid.is_empty():
		return
	if not seen_cutscenes.has(cid):
		seen_cutscenes.append(cid)
	_cfg.set_value("progress", "seen_cutscenes", seen_cutscenes)
	_write_file()


func has_seen_cutscene(id: String) -> bool:
	return seen_cutscenes.has(id.strip_edges())


func mark_item_collected(id: String) -> void:
	var item_id := id.strip_edges()
	if item_id.is_empty():
		return
	if not collected_items.has(item_id):
		collected_items.append(item_id)
	_cfg.set_value("progress", "collected_items", collected_items)
	_write_file()


func is_item_collected(id: String) -> bool:
	return collected_items.has(id.strip_edges())


func can_save_game() -> bool:
	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root == null:
		return false
	var player := scene_root.find_child("Player", true, false)
	if player != null:
		if bool(player.get("is_sitting")) or bool(player.get("is_sit_transitioning")):
			return false
		if bool(player.get("dialogue_locked")) or bool(player.get("ui_locked")):
			return false
		if bool(player.get("is_dead")) or bool(player.get("_is_respawning")) or bool(player.get("_is_waking_intro")):
			return false
		if player.has_method("_is_dialogue_open") and bool(player.call("_is_dialogue_open")):
			return false
	var npc := scene_root.find_child("Magician", true, false)
	if npc != null:
		if bool(npc.get("is_sitting")) or bool(npc.get("_is_sit_transitioning")) or bool(npc.get("is_walking_to_seat")):
			return false
		var ta := npc.get_node_or_null("TalkArea")
		if ta != null and bool(ta.get("is_talking")):
			return false
	return true


func save_game() -> bool:
	if not can_save_game():
		return false
	_cfg.set_value("progress", "seen_cutscenes", seen_cutscenes)
	_cfg.set_value("progress", "collected_items", collected_items)

	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root != null:
		var player := scene_root.find_child("Player", true, false) as Node3D
		if player != null:
			_cfg.set_value("player", "position", player.global_position)
			_cfg.set_value("player", "rotation_y", player.rotation.y)
			var head := player.get_node_or_null("Head") as Node3D
			if head != null:
				_cfg.set_value("player", "head_pitch", head.rotation.x)
				_cfg.set_value("player", "head_yaw", head.rotation.y)
			var p_model := player.get_node_or_null("PlayerModel")
			if p_model != null:
				_cfg.set_value("player", "outfit_index", int(p_model.get("current_index")))

		var npc := scene_root.find_child("Magician", true, false) as Node3D
		if npc != null:
			_cfg.set_value("npc", "position", npc.global_position)
			_cfg.set_value("npc", "rotation_y", npc.rotation.y)
			_cfg.set_value("npc", "is_following", bool(npc.get("is_following")))
			_cfg.set_value("world", "player_shower_on", bool(npc.get("player_shower_on")))

		var lighting := scene_root.find_child("LightingController", true, false)
		if lighting != null and lighting.has_method("is_daytime"):
			_cfg.set_value("world", "is_day", bool(lighting.call("is_daytime")))

		var switches_root := scene_root.find_child("LightSwitches", true, false)
		if switches_root != null:
			for child in switches_root.get_children():
				if child.get("_is_on") != null:
					_cfg.set_value("lights", String(child.name), bool(child.get("_is_on")))

	return _write_file()


func load_game() -> bool:
	if not _load_file():
		return false

	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root == null:
		return true

	var player := scene_root.find_child("Player", true, false) as Node3D
	if player != null and _cfg.has_section("player"):
		var pos: Vector3 = _cfg.get_value("player", "position", player.global_position)
		var body_yaw: float = float(_cfg.get_value("player", "rotation_y", player.rotation.y))
		var head_pitch: float = float(_cfg.get_value("player", "head_pitch", 0.0))
		var head_yaw: float = float(_cfg.get_value("player", "head_yaw", 0.0))
		if player.has_method("apply_saved_state"):
			player.call("apply_saved_state", pos, body_yaw, head_pitch, head_yaw)
		else:
			player.global_position = pos
			player.rotation.y = body_yaw
			var head := player.get_node_or_null("Head") as Node3D
			if head != null:
				head.rotation = Vector3(head_pitch, head_yaw, 0.0)
		var p_model := player.get_node_or_null("PlayerModel")
		if p_model != null and _cfg.has_section_key("player", "outfit_index") and p_model.has_method("_apply_outfit"):
			p_model.call("_apply_outfit", int(_cfg.get_value("player", "outfit_index", 0)), false)

	var saved_shower_on: bool = bool(_cfg.get_value("world", "player_shower_on", false))
	var npc := scene_root.find_child("Magician", true, false) as Node3D
	if npc != null:
		var npc_pos: Vector3 = _cfg.get_value("npc", "position", npc.global_position) if _cfg.has_section("npc") else npc.global_position
		var npc_yaw: float = float(_cfg.get_value("npc", "rotation_y", npc.rotation.y)) if _cfg.has_section("npc") else npc.rotation.y
		var npc_follow: bool = bool(_cfg.get_value("npc", "is_following", false)) if _cfg.has_section("npc") else bool(npc.get("is_following"))
		if npc.has_method("apply_saved_state"):
			npc.call("apply_saved_state", npc_pos, npc_yaw, npc_follow, saved_shower_on)
		else:
			if _cfg.has_section("npc"):
				npc.global_position = npc_pos
				npc.rotation.y = npc_yaw
				npc.set("is_following", npc_follow)
			if npc.has_method("set_player_shower_on"):
				npc.call("set_player_shower_on", saved_shower_on)

	var lighting := scene_root.find_child("LightingController", true, false)
	if lighting != null and _cfg.has_section_key("world", "is_day") and lighting.has_method("set_time_of_day"):
		lighting.call("set_time_of_day", bool(_cfg.get_value("world", "is_day", false)))

	var switches_root := scene_root.find_child("LightSwitches", true, false)
	if switches_root != null and _cfg.has_section("lights"):
		for child in switches_root.get_children():
			var key := String(child.name)
			if _cfg.has_section_key("lights", key) and child.has_method("_apply_state"):
				var is_on := bool(_cfg.get_value("lights", key, true))
				child.set("_is_on", is_on)
				child.call("_apply_state", is_on, false)

	for food in get_tree().get_nodes_in_group(&"food_props"):
		if food.has_method("apply_eaten_state"):
			food.call("apply_eaten_state")

	return true


func reset_save() -> void:
	seen_cutscenes.clear()
	collected_items.clear()
	_cfg = ConfigFile.new()
	if has_save():
		var err := DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
		if err != OK:
			push_warning("SaveManager: nie udało się usunąć %s (błąd %d)" % [SAVE_PATH, err])


func _load_file() -> bool:
	_cfg = ConfigFile.new()
	seen_cutscenes.clear()
	collected_items.clear()
	if not has_save():
		return false
	if _cfg.load(SAVE_PATH) != OK:
		return false
	var raw_cutscenes: Variant = _cfg.get_value("progress", "seen_cutscenes", [])
	if raw_cutscenes is Array:
		for c in raw_cutscenes:
			seen_cutscenes.append(str(c))
	var raw_items: Variant = _cfg.get_value("progress", "collected_items", [])
	if raw_items is Array:
		for item in raw_items:
			collected_items.append(str(item))
	return true


func _write_file() -> bool:
	var err := _cfg.save(SAVE_PATH)
	if err != OK:
		push_warning("SaveManager: nie udało się zapisać %s (błąd %d)" % [SAVE_PATH, err])
		return false
	return true
