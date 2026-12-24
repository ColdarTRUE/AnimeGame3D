extends CanvasLayer

## Czas wyciemnienia przed zmianą stroju oraz rozjaśnienia po zmianie.
@export var fade_out_duration: float = 0.20
@export var fade_in_duration: float = 0.26
@export var clothes_change_sound: AudioStream
@export var clothes_change_volume_db: float = -10.0

@onready var panel: Panel = get_node_or_null("WardrobePanel") as Panel
@onready var target_player_btn: Button = get_node_or_null("WardrobePanel/MarginContainer/VBox/TargetRow/PlayerTargetBtn") as Button
@onready var target_magician_btn: Button = get_node_or_null("WardrobePanel/MarginContainer/VBox/TargetRow/MagicianTargetBtn") as Button
@onready var outfit_list: VBoxContainer = get_node_or_null("WardrobePanel/MarginContainer/VBox/OutfitList") as VBoxContainer
@onready var choice_template_btn: Button = get_node_or_null("WardrobePanel/MarginContainer/VBox/OutfitList/OutfitTemplateBtn") as Button
@onready var close_btn: Button = get_node_or_null("WardrobePanel/MarginContainer/VBox/CloseButton") as Button

var is_open: bool = false
var _selected_target: String = "player"
var _is_transitioning: bool = false
var _player: Node3D
var _player_switcher: Node
var _magician_switcher: Node
var _fade_overlay: ColorRect
var _fade_tween: Tween
var _clothes_audio: AudioStreamPlayer3D


func _ready() -> void:
	visible = false
	if panel:
		panel.visible = false
	if choice_template_btn:
		choice_template_btn.visible = false
	if target_player_btn:
		target_player_btn.pressed.connect(_on_select_target.bind("player"))
	if target_magician_btn:
		target_magician_btn.pressed.connect(_on_select_target.bind("magician"))
	if close_btn:
		close_btn.pressed.connect(close_menu)


func open_menu(caller_player: Node3D = null) -> void:
	if is_open or _is_transitioning:
		return
	_resolve_references(caller_player)
	if _player != null and (bool(_player.get("is_dead")) or bool(_player.get("_is_waking_intro"))):
		return

	is_open = true
	visible = true
	if panel:
		panel.visible = true
	if _player and _player.has_method("set_ui_locked"):
		_player.call("set_ui_locked", true)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
	_refresh_ui()


func close_menu() -> void:
	if not is_open or _is_transitioning:
		return
	is_open = false
	visible = false
	if panel:
		panel.visible = false
	_clear_outfit_buttons()
	if _player and is_instance_valid(_player) and _player.has_method("set_ui_locked"):
		_player.call("set_ui_locked", false)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _unhandled_input(event: InputEvent) -> void:
	if not is_open:
		return
	if event.is_action_pressed("ui_cancel") or (InputMap.has_action(&"ui_cancel_menu") and event.is_action_pressed(&"ui_cancel_menu")):
		close_menu()
		get_viewport().set_input_as_handled()
		return
	if InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo():
		close_menu()
		get_viewport().set_input_as_handled()
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E:
			close_menu()
			get_viewport().set_input_as_handled()


func _resolve_references(caller_player: Node3D) -> void:
	var root := get_tree().current_scene
	if caller_player != null:
		_player = caller_player
	elif root:
		_player = root.find_child("Player", true, false) as Node3D

	if _player != null:
		_player_switcher = _player.get_node_or_null("PlayerModel")
		_fade_overlay = _player.get_node_or_null("DeathHUD/FadeOverlay") as ColorRect
	if root != null:
		_magician_switcher = root.find_child("Magician", true, false)


func _on_select_target(target_id: String) -> void:
	if _is_transitioning:
		_sync_target_buttons()
		return
	if _selected_target == target_id:
		_sync_target_buttons()
		return
	_selected_target = target_id
	_refresh_ui()


func _sync_target_buttons() -> void:
	if target_player_btn:
		target_player_btn.set_pressed_no_signal(_selected_target == "player")
		target_player_btn.disabled = (_player_switcher == null)
	if target_magician_btn:
		target_magician_btn.set_pressed_no_signal(_selected_target == "magician")
		target_magician_btn.disabled = (_magician_switcher == null)


func _get_active_switcher() -> Node:
	if _selected_target == "magician" and _magician_switcher != null:
		return _magician_switcher
	return _player_switcher


func _refresh_ui() -> void:
	_sync_target_buttons()

	_clear_outfit_buttons()
	if outfit_list == null:
		return

	var switcher := _get_active_switcher()
	if switcher == null or not switcher.has_method("get_outfit_display_names"):
		return

	var names: Array = switcher.call("get_outfit_display_names")
	var cur_idx: int = int(switcher.get("current_index"))
	for i in range(names.size()):
		var btn := _create_outfit_button()
		var prefix := "✓ " if i == cur_idx else "   "
		btn.text = "%s%s" % [prefix, str(names[i])]
		btn.visible = true
		btn.disabled = (i == cur_idx)
		btn.pressed.connect(_on_outfit_picked.bind(i))
		outfit_list.add_child(btn)


func _create_outfit_button() -> Button:
	if choice_template_btn != null:
		return choice_template_btn.duplicate() as Button
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return btn


func _clear_outfit_buttons() -> void:
	if outfit_list == null:
		return
	for child in outfit_list.get_children():
		if child != choice_template_btn:
			outfit_list.remove_child(child)
			child.queue_free()


func _on_outfit_picked(idx: int) -> void:
	var switcher := _get_active_switcher()
	if _is_transitioning or switcher == null:
		return
	_is_transitioning = true
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()

	if _fade_overlay != null:
		_fade_tween = create_tween()
		_fade_tween.tween_property(_fade_overlay, "modulate:a", 1.0, maxf(fade_out_duration, 0.05))
		_fade_tween.tween_callback(_apply_picked_outfit.bind(switcher, idx))
		_fade_tween.tween_property(_fade_overlay, "modulate:a", 0.0, maxf(fade_in_duration, 0.05))
		_fade_tween.tween_callback(_on_fade_finished)
	else:
		_apply_picked_outfit(switcher, idx)
		_on_fade_finished()


func _apply_picked_outfit(switcher: Node, idx: int) -> void:
	if switcher != null and switcher.has_method("select_outfit"):
		switcher.call("select_outfit", idx)
		_play_clothes_change_sound(switcher)
	_refresh_ui()


func _play_clothes_change_sound(switcher: Node) -> void:
	if clothes_change_sound == null:
		return
	if _clothes_audio == null or not is_instance_valid(_clothes_audio):
		_clothes_audio = AudioStreamPlayer3D.new()
		_clothes_audio.name = "ClothesChangeAudio"
		_clothes_audio.bus = &"SFX"
		_clothes_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		var host: Node = get_tree().current_scene if (get_tree() and get_tree().current_scene != null) else self
		host.add_child(_clothes_audio)
	if switcher is Node3D:
		_clothes_audio.global_position = (switcher as Node3D).global_position
	_clothes_audio.stream = clothes_change_sound
	_clothes_audio.volume_db = clothes_change_volume_db
	_clothes_audio.pitch_scale = randf_range(0.95, 1.05)
	_clothes_audio.play()


func _on_fade_finished() -> void:
	_is_transitioning = false
