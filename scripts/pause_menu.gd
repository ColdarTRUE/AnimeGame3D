extends CanvasLayer

const STATUS_DURATION: float = 2.5
const NOT_READY_MSG: String = "System zapisu nie jest jeszcze gotowy"
const SETTINGS_PATH: String = "user://settings.cfg"

@export_node_path("Node") var player_path: NodePath
@export_node_path("CanvasLayer") var wardrobe_hud_path: NodePath
@export_node_path("Area3D") var talk_area_path: NodePath
@export_node_path("CanvasLayer") var ui_layer_path: NodePath
@export var ui_click_volume_db: float = -14.0

@onready var main_panel: Panel = $MainPanel
@onready var settings_panel: Panel = $SettingsPanel
@onready var confirm_quit_panel: Panel = $ConfirmQuitPanel

@onready var resume_btn: Button = $MainPanel/Margin/VBox/ResumeBtn
@onready var save_btn: Button = $MainPanel/Margin/VBox/SaveBtn
@onready var load_btn: Button = $MainPanel/Margin/VBox/LoadBtn
@onready var new_game_btn: Button = $MainPanel/Margin/VBox/NewGameBtn
@onready var settings_btn: Button = $MainPanel/Margin/VBox/SettingsBtn
@onready var quit_btn: Button = $MainPanel/Margin/VBox/QuitBtn
@onready var status_label: Label = $MainPanel/Margin/VBox/StatusLabel

@onready var tabs: TabContainer = $SettingsPanel/Margin/VBox/Tabs
@onready var master_slider: HSlider = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/MasterRow/MasterSlider
@onready var master_value: Label = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/MasterRow/MasterValue
@onready var music_slider: HSlider = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/MusicRow/MusicSlider
@onready var music_value: Label = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/MusicRow/MusicValue
@onready var sfx_slider: HSlider = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/SfxRow/SfxSlider
@onready var sfx_value: Label = $SettingsPanel/Margin/VBox/Tabs/Dźwięk/VBox/SfxRow/SfxValue
@onready var sensitivity_slider: HSlider = $SettingsPanel/Margin/VBox/Tabs/Rozgrywka/VBox/SensRow/SensitivitySlider
@onready var sensitivity_value: Label = $SettingsPanel/Margin/VBox/Tabs/Rozgrywka/VBox/SensRow/SensitivityValue
@onready var show_debug_info_checkbox: CheckBox = $SettingsPanel/Margin/VBox/Tabs/Debug/VBox/ShowDebugInfoCheckBox
@onready var show_camera_angle_checkbox: CheckBox = $SettingsPanel/Margin/VBox/Tabs/Debug/VBox/ShowCameraAngleCheckBox
@onready var credits_author_label: Label = $SettingsPanel/Margin/VBox/Tabs/Credits/VBox/AuthorLabel
@onready var credits_list_label: Label = $SettingsPanel/Margin/VBox/Tabs/Credits/VBox/Scroll/CreditsListLabel
@onready var back_btn: Button = $SettingsPanel/Margin/VBox/BackBtn

@onready var confirm_yes_btn: Button = $ConfirmQuitPanel/Margin/VBox/ButtonRow/YesBtn
@onready var confirm_no_btn: Button = $ConfirmQuitPanel/Margin/VBox/ButtonRow/NoBtn
@onready var ui_click_audio: AudioStreamPlayer = $UiClickAudio

var is_paused: bool = false
var _status_timer: float = 0.0
var _syncing_ui: bool = false

var _player: Node
var _wardrobe_hud: Node
var _talk_area: Node
var _ui_layer: Node
var _interact_hud: CanvasLayer
var _anim_test_hud: CanvasLayer
var _debug_angle_hud: CanvasLayer
var _time_of_day_row: Control
var _npc_prompt_label: Control


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	is_paused = false
	_resolve_scene_refs()
	_setup_ui_click_audio()
	load_settings()

	resume_btn.pressed.connect(_on_resume_pressed)
	save_btn.pressed.connect(_on_save_pressed)
	load_btn.pressed.connect(_on_load_pressed)
	new_game_btn.pressed.connect(_on_new_game_pressed)
	settings_btn.pressed.connect(_on_settings_pressed)
	quit_btn.pressed.connect(_on_quit_pressed)
	back_btn.pressed.connect(_on_back_pressed)
	confirm_yes_btn.pressed.connect(_on_confirm_yes_pressed)
	confirm_no_btn.pressed.connect(_on_confirm_no_pressed)

	master_slider.value_changed.connect(_on_bus_slider_changed.bind(&"Master", master_value))
	music_slider.value_changed.connect(_on_bus_slider_changed.bind(&"Music", music_value))
	sfx_slider.value_changed.connect(_on_bus_slider_changed.bind(&"SFX", sfx_value))
	sensitivity_slider.value_changed.connect(_on_sensitivity_changed)
	show_debug_info_checkbox.toggled.connect(_on_show_debug_info_toggled)
	show_camera_angle_checkbox.toggled.connect(_on_show_camera_angle_toggled)

	_sync_controls_from_state()
	_load_credits()


func _process(delta: float) -> void:
	if _status_timer > 0.0:
		_status_timer -= delta
		if _status_timer <= 0.0 and status_label:
			status_label.text = ""
			status_label.visible = false


func _input(event: InputEvent) -> void:
	if not is_paused:
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		_play_click()
		if settings_panel.visible or confirm_quit_panel.visible:
			_show_main_page()
		else:
			close_pause()
		get_viewport().set_input_as_handled()


func _unhandled_input(event: InputEvent) -> void:
	if is_paused:
		return
	if event.is_action_pressed("ui_cancel") and not event.is_echo():
		if _can_open_pause():
			_play_click()
			open_pause()
			get_viewport().set_input_as_handled()


func _exit_tree() -> void:
	if is_paused and get_tree():
		get_tree().paused = false


func open_pause() -> void:
	_resolve_scene_refs()
	is_paused = true
	visible = true
	_status_timer = 0.0
	if status_label:
		status_label.text = ""
		status_label.visible = false
	_show_main_page()
	_sync_controls_from_state()
	_load_credits()
	_refresh_save_button_state()
	_set_gameplay_hud_visible(false)
	get_tree().paused = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func close_pause() -> void:
	is_paused = false
	visible = false
	_status_timer = 0.0
	get_tree().paused = false
	_set_gameplay_hud_visible(true)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)


func _can_open_pause() -> bool:
	_resolve_scene_refs()
	if _player and is_instance_valid(_player):
		if bool(_player.get("is_dead")) or bool(_player.get("_is_respawning")) or bool(_player.get("_is_waking_intro")):
			return false
		if bool(_player.get("ui_locked")) or bool(_player.get("dialogue_locked")):
			return false
	if _wardrobe_hud and is_instance_valid(_wardrobe_hud) and bool(_wardrobe_hud.get("is_open")):
		return false
	if _talk_area and is_instance_valid(_talk_area) and bool(_talk_area.get("is_talking")):
		return false
	return true


func _resolve_scene_refs() -> void:
	var scene_root := get_tree().current_scene if get_tree() else null
	if (_player == null or not is_instance_valid(_player)):
		if player_path != NodePath():
			_player = get_node_or_null(player_path)
		elif scene_root:
			_player = scene_root.find_child("Player", true, false)
	if _player and is_instance_valid(_player) and (_interact_hud == null or not is_instance_valid(_interact_hud)):
		_interact_hud = _player.get_node_or_null("InteractHUD") as CanvasLayer
	if _player and is_instance_valid(_player):
		if _anim_test_hud == null or not is_instance_valid(_anim_test_hud):
			_anim_test_hud = _player.get_node_or_null("AnimTestHUD") as CanvasLayer
		if _debug_angle_hud == null or not is_instance_valid(_debug_angle_hud):
			_debug_angle_hud = _player.get_node_or_null("DebugHUD") as CanvasLayer

	if (_wardrobe_hud == null or not is_instance_valid(_wardrobe_hud)):
		if wardrobe_hud_path != NodePath():
			_wardrobe_hud = get_node_or_null(wardrobe_hud_path)
		elif scene_root:
			_wardrobe_hud = scene_root.find_child("WardrobeHUD", true, false)

	if (_talk_area == null or not is_instance_valid(_talk_area)):
		if talk_area_path != NodePath():
			_talk_area = get_node_or_null(talk_area_path)
		elif scene_root:
			_talk_area = scene_root.find_child("TalkArea", true, false)

	if (_ui_layer == null or not is_instance_valid(_ui_layer)):
		if ui_layer_path != NodePath():
			_ui_layer = get_node_or_null(ui_layer_path)
		elif scene_root:
			_ui_layer = scene_root.find_child("UI", true, false)
	if _ui_layer and is_instance_valid(_ui_layer) and (_npc_prompt_label == null or not is_instance_valid(_npc_prompt_label)):
		_npc_prompt_label = _ui_layer.get_node_or_null("PromptBar") as Control
		if _npc_prompt_label == null:
			_npc_prompt_label = _ui_layer.get_node_or_null("PromptLabel") as Control
	if _ui_layer and is_instance_valid(_ui_layer) and (_time_of_day_row == null or not is_instance_valid(_time_of_day_row)):
		_time_of_day_row = _ui_layer.get_node_or_null("TimeOfDayRow") as Control


func _set_gameplay_hud_visible(show_hud: bool) -> void:
	if _interact_hud and is_instance_valid(_interact_hud):
		_interact_hud.visible = show_hud
	if not show_hud and _npc_prompt_label and is_instance_valid(_npc_prompt_label):
		_npc_prompt_label.visible = false


func _show_main_page() -> void:
	main_panel.visible = true
	settings_panel.visible = false
	confirm_quit_panel.visible = false


func _show_settings_page() -> void:
	_sync_controls_from_state()
	_load_credits()
	main_panel.visible = false
	settings_panel.visible = true
	confirm_quit_panel.visible = false


func _show_confirm_quit_page() -> void:
	main_panel.visible = false
	settings_panel.visible = false
	confirm_quit_panel.visible = true


func _load_credits() -> void:
	var raw := FileAccess.get_file_as_string("res://credits.txt").strip_edges() if FileAccess.file_exists("res://credits.txt") else ""
	if raw.is_empty():
		credits_author_label.text = "Autor: —"
		credits_list_label.text = "Brak pliku credits.txt"
		return
	var author_line := ""
	var body_lines: Array[String] = []
	for line in raw.split("\n"):
		var trimmed := line.strip_edges()
		if author_line.is_empty() and trimmed.to_lower().begins_with("autor:"):
			author_line = trimmed
		else:
			body_lines.append(line.strip_edges())
	credits_author_label.text = author_line if not author_line.is_empty() else "Autor: —"
	credits_list_label.text = "\n".join(body_lines).strip_edges()


func _sync_controls_from_state() -> void:
	_syncing_ui = true
	_sync_bus_slider(&"Master", master_slider, master_value)
	_sync_bus_slider(&"Music", music_slider, music_value)
	_sync_bus_slider(&"SFX", sfx_slider, sfx_value)

	if _player and is_instance_valid(_player):
		var sens := float(_player.get("mouse_sensitivity"))
		sensitivity_slider.value = clampf(sens, sensitivity_slider.min_value, sensitivity_slider.max_value)
	_update_sensitivity_label(sensitivity_slider.value)
	if _anim_test_hud and is_instance_valid(_anim_test_hud):
		show_debug_info_checkbox.button_pressed = _anim_test_hud.visible
	if _debug_angle_hud and is_instance_valid(_debug_angle_hud):
		show_camera_angle_checkbox.button_pressed = _debug_angle_hud.visible
	_syncing_ui = false


func _sync_bus_slider(bus_name: StringName, slider: HSlider, value_label: Label) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	var linear_val := 1.0
	if bus_idx != -1:
		if AudioServer.is_bus_mute(bus_idx):
			linear_val = 0.0
		else:
			linear_val = clampf(db_to_linear(AudioServer.get_bus_volume_db(bus_idx)), 0.0, 1.0)
	slider.value = linear_val
	_update_percent_label(value_label, linear_val)


func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	_resolve_scene_refs()
	_apply_bus_volume(&"Master", clampf(float(cfg.get_value("audio", "master", 1.0)), 0.0, 1.0))
	_apply_bus_volume(&"Music", clampf(float(cfg.get_value("audio", "music", 1.0)), 0.0, 1.0))
	_apply_bus_volume(&"SFX", clampf(float(cfg.get_value("audio", "sfx", 1.0)), 0.0, 1.0))
	if _player and is_instance_valid(_player):
		var sens := float(cfg.get_value("gameplay", "mouse_sensitivity", _player.get("mouse_sensitivity")))
		_player.set("mouse_sensitivity", clampf(sens, sensitivity_slider.min_value, sensitivity_slider.max_value))
	var show_debug := bool(cfg.get_value("debug", "show_debug_info", true))
	var show_angle := bool(cfg.get_value("debug", "show_camera_angle", false))
	if _anim_test_hud and is_instance_valid(_anim_test_hud):
		_anim_test_hud.visible = show_debug
	if _time_of_day_row and is_instance_valid(_time_of_day_row):
		_time_of_day_row.visible = show_debug
	if _debug_angle_hud and is_instance_valid(_debug_angle_hud):
		_debug_angle_hud.visible = show_angle


func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("audio", "master", master_slider.value)
	cfg.set_value("audio", "music", music_slider.value)
	cfg.set_value("audio", "sfx", sfx_slider.value)
	cfg.set_value("gameplay", "mouse_sensitivity", sensitivity_slider.value)
	cfg.set_value("debug", "show_debug_info", show_debug_info_checkbox.button_pressed)
	cfg.set_value("debug", "show_camera_angle", show_camera_angle_checkbox.button_pressed)
	var err := cfg.save(SETTINGS_PATH)
	if err != OK:
		push_warning("Nie udało się zapisać ustawień (%s): %d" % [SETTINGS_PATH, err])


func _apply_bus_volume(bus_name: StringName, linear_val: float) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	if bus_idx == -1:
		return
	var muted := linear_val <= 0.001
	AudioServer.set_bus_mute(bus_idx, muted)
	if not muted:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(linear_val))


func _on_bus_slider_changed(linear_val: float, bus_name: StringName, value_label: Label) -> void:
	_update_percent_label(value_label, linear_val)
	if _syncing_ui:
		return
	_apply_bus_volume(bus_name, linear_val)
	save_settings()


func _on_sensitivity_changed(val: float) -> void:
	_update_sensitivity_label(val)
	if _syncing_ui:
		return
	_resolve_scene_refs()
	if _player and is_instance_valid(_player):
		_player.set("mouse_sensitivity", val)
	save_settings()


func _on_show_debug_info_toggled(enabled: bool) -> void:
	if _syncing_ui:
		return
	_play_click()
	_resolve_scene_refs()
	if _anim_test_hud and is_instance_valid(_anim_test_hud):
		_anim_test_hud.visible = enabled
	if _time_of_day_row and is_instance_valid(_time_of_day_row):
		_time_of_day_row.visible = enabled
	save_settings()


func _on_show_camera_angle_toggled(enabled: bool) -> void:
	if _syncing_ui:
		return
	_play_click()
	_resolve_scene_refs()
	if _debug_angle_hud and is_instance_valid(_debug_angle_hud):
		_debug_angle_hud.visible = enabled
	save_settings()


func _update_percent_label(lbl: Label, linear_val: float) -> void:
	if lbl:
		lbl.text = "%d%%" % int(round(linear_val * 100.0))


func _update_sensitivity_label(val: float) -> void:
	if sensitivity_value:
		sensitivity_value.text = "%.4f" % val


func _on_resume_pressed() -> void:
	_play_click()
	close_pause()


func _show_status(msg: String) -> void:
	if status_label:
		status_label.text = msg
		status_label.visible = true
		_status_timer = STATUS_DURATION


func _refresh_save_button_state() -> void:
	if save_btn == null:
		return
	var allowed := SaveManager.can_save_game()
	save_btn.disabled = not allowed
	save_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	save_btn.tooltip_text = "" if allowed else "nie można zapisać stanu gry podczas interakcji"


func _on_save_pressed() -> void:
	_play_click()
	if not SaveManager.can_save_game():
		_refresh_save_button_state()
		_show_status("Nie można zapisać stanu gry podczas interakcji")
		return
	_show_status("Gra zapisana!" if SaveManager.save_game() else "Błąd zapisu gry")


func _on_load_pressed() -> void:
	_play_click()
	if not SaveManager.has_save():
		_show_status("Brak zapisu do wczytania")
		return
	var ok := SaveManager.load_game()
	_refresh_save_button_state()
	_show_status("Gra wczytana!" if ok else "Błąd wczytywania zapisu")


func _on_new_game_pressed() -> void:
	_play_click()
	SaveManager.reset_save()
	is_paused = false
	visible = false
	get_tree().paused = false
	get_tree().reload_current_scene()


func _on_settings_pressed() -> void:
	_play_click()
	if tabs:
		tabs.current_tab = 0
	_show_settings_page()


func _on_back_pressed() -> void:
	_play_click()
	_show_main_page()


func _on_quit_pressed() -> void:
	_play_click()
	_show_confirm_quit_page()


func _on_confirm_yes_pressed() -> void:
	_play_click()
	get_tree().paused = false
	get_tree().quit()


func _on_confirm_no_pressed() -> void:
	_play_click()
	_show_main_page()


func _setup_ui_click_audio() -> void:
	if ui_click_audio == null:
		return
	ui_click_audio.bus = &"SFX"
	ui_click_audio.volume_db = ui_click_volume_db
	if ui_click_audio.stream == null:
		ui_click_audio.stream = _create_ui_click_stream()


func _play_click() -> void:
	if ui_click_audio and ui_click_audio.stream:
		ui_click_audio.volume_db = ui_click_volume_db
		ui_click_audio.pitch_scale = randf_range(0.96, 1.04)
		ui_click_audio.play()


func _create_ui_click_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.025
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)

	for i in range(sample_count):
		var norm_t := float(i) / float(sample_count)
		var env := exp(-norm_t * 9.0)
		var t := float(i) / float(sample_rate)
		var wave := sin(TAU * 720.0 * t) * 0.65 + sin(TAU * 1080.0 * t) * 0.35
		var sample := clampf(wave * env * 0.75, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(sample * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav
