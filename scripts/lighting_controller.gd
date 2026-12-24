extends Node
class_name LightingController

## Kontroler przełączający gotowe presety oświetlenia pokoju (Dzień / Noc).

signal time_of_day_changed(is_day: bool)

@export var start_in_day: bool = false
@export var toggle_key: Key = KEY_L

@export_group("Ambience pory dnia")
@export var day_ambience_stream: AudioStream
@export var night_ambience_stream: AudioStream
@export var ambience_volume_db: float = -24.0
@export var ambience_crossfade_duration: float = 1.8

@export_group("Referencje sceny")
@export_node_path("WorldEnvironment") var world_environment_path: NodePath = NodePath("../WorldEnvironment")
@export_node_path("DirectionalLight3D") var sun_light_path: NodePath = NodePath("../Room/Window/SunLight")
@export_node_path("OmniLight3D") var ceiling_light_path: NodePath = NodePath("../Room/CeilingLamp/CeilingLight")
@export_node_path("OmniLight3D") var desk_lamp_light_path: NodePath = NodePath("../Room/Furniture/Desk/DeskLamp/DeskLampLight")
@export_node_path("Node") var desk_lamp_interactable_path: NodePath = NodePath("../Room/Furniture/Desk/DeskLamp")
@export_node_path("Node3D") var sky_panel_path: NodePath = NodePath("../Room/Window/NightSkyPanel")
@export_node_path("OmniLight3D") var street_lamp_light_path: NodePath = NodePath("../Room/Exterior/StreetLamp/StreetLampLight")
@export_node_path("Node3D") var street_lamp_bulb_path: NodePath = NodePath("../Room/Exterior/StreetLamp/LampBulb")
@export_node_path("Node3D") var exterior_lit_window_sample_path: NodePath = NodePath("../Room/Exterior/Buildings/ApartmentBlock_Center/Win_F1_2")
@export_node_path("Label") var status_label_path: NodePath = NodePath("../UI/TimeOfDayRow/TimeOfDayLabel")

@export_group("Ustawienia Dnia")
@export var day_sun_color: Color = Color(1.0, 0.95, 0.86, 1.0)
@export var day_sun_energy: float = 1.15
@export var day_sun_shadows: bool = true
@export var night_sun_shadows: bool = true
@export var day_ambient_color: Color = Color(0.82, 0.88, 0.98, 1.0)
@export var day_ambient_energy: float = 0.38
@export var day_sky_top_color: Color = Color(0.32, 0.62, 0.96, 1.0)
@export var day_sky_horizon_color: Color = Color(0.74, 0.89, 1.0, 1.0)
@export var day_ground_bottom_color: Color = Color(0.38, 0.44, 0.50, 1.0)
@export var day_window_sky_albedo: Color = Color(0.62, 0.83, 1.0, 1.0)
@export var day_window_sky_emission: Color = Color(0.66, 0.86, 1.0, 1.0)
@export var day_window_sky_emission_energy: float = 1.35
@export var day_ceiling_light_energy: float = 0.0
@export var day_ceiling_light_color: Color = Color(0.96, 0.97, 1.0, 1.0)
@export var day_desk_lamp_on: bool = false
@export var day_desk_lamp_energy: float = 0.25
@export var day_fog_enabled: bool = false
@export var day_glow_enabled: bool = false
@export var day_glow_intensity: float = 0.12
@export var day_glow_bloom: float = 0.0
@export var day_glow_hdr_threshold: float = 1.45

var _is_day: bool = false
var _nodes_resolved: bool = false
var _night_captured: bool = false

var _world_env: WorldEnvironment
var _sun_light: DirectionalLight3D
var _ceiling_light: OmniLight3D
var _desk_lamp_light: OmniLight3D
var _desk_lamp_interactable: Node
var _sky_panel: Node3D
var _street_lamp_light: OmniLight3D
var _street_lamp_bulb: Node3D
var _exterior_lit_window_sample: Node3D
var _status_label: Label

# Zapamiętany oryginalny preset nocy z main.tscn / room.tscn
var _night_bg_mode: Environment.BGMode = Environment.BG_COLOR
var _night_bg_color: Color = Color(0.018, 0.026, 0.058, 1.0)
var _night_sky: Sky
var _night_ambient_source: Environment.AmbientSource = Environment.AMBIENT_SOURCE_COLOR
var _night_ambient_color: Color = Color(0.42, 0.52, 0.78, 1.0)
var _night_ambient_energy: float = 0.085
var _night_fog_enabled: bool = true
var _night_fog_color: Color = Color(0.035, 0.048, 0.095, 1.0)
var _night_fog_density: float = 0.012
var _night_glow_enabled: bool = true
var _night_glow_intensity: float = 0.22
var _night_glow_bloom: float = 0.05
var _night_glow_hdr_threshold: float = 1.35

var _night_sun_visible: bool = true
var _night_sun_color: Color = Color(0.76, 0.84, 1.0, 1.0)
var _night_sun_energy: float = 0.045

var _night_ceiling_visible: bool = true
var _night_ceiling_color: Color = Color(1.0, 0.945098, 0.878431, 1.0)
var _night_ceiling_energy: float = 0.55

var _night_desk_visible: bool = true
var _night_desk_color: Color = Color(1.0, 0.766366, 0.580737, 1.0)
var _night_desk_energy: float = 0.9

var _night_sky_panel_mat: Material
var _day_sky: Sky
var _day_sky_panel_mat: StandardMaterial3D
var _day_ambience_player: AudioStreamPlayer
var _night_ambience_player: AudioStreamPlayer
var _ambience_tween: Tween
var _ambience_initialized: bool = false


func _ready() -> void:
	_resolve_nodes()
	_capture_night_state()
	_setup_ambience_players()
	set_time_of_day(start_in_day)


func _exit_tree() -> void:
	if _ambience_tween and _ambience_tween.is_valid():
		_ambience_tween.kill()
	_ambience_tween = null


func _unhandled_input(event: InputEvent) -> void:
	if InputMap.has_action(&"toggle_day_night") and event.is_action_pressed(&"toggle_day_night") and not event.is_echo():
		var focus_owner_act := get_viewport().gui_get_focus_owner()
		if focus_owner_act is LineEdit or focus_owner_act is TextEdit:
			return
		toggle_time_of_day()
		get_viewport().set_input_as_handled()
		return
	if toggle_key == KEY_NONE:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == toggle_key:
			var focus_owner := get_viewport().gui_get_focus_owner()
			if focus_owner is LineEdit or focus_owner is TextEdit:
				return
			toggle_time_of_day()
			get_viewport().set_input_as_handled()


## Przełącza porę dnia między Dniem a Nocą.
func toggle_time_of_day() -> void:
	set_time_of_day(not _is_day)


## Zwraca true, gdy aktywny jest tryb Dzień.
func is_daytime() -> bool:
	return _is_day


## Ustawia stan oświetlenia na Dzień (is_day = true) lub Noc (is_day = false).
func set_time_of_day(is_day: bool) -> void:
	_resolve_nodes()
	_capture_night_state()
	_ensure_day_resources()

	_is_day = is_day
	if is_day:
		_apply_day()
	else:
		_apply_night()

	_sync_desk_lamp_prompt()
	_update_status_label()
	_update_ambience(is_day, not _ambience_initialized)
	_ambience_initialized = true
	time_of_day_changed.emit(_is_day)


func _setup_ambience_players() -> void:
	if _day_ambience_player == null:
		_day_ambience_player = AudioStreamPlayer.new()
		_day_ambience_player.name = "DayAmbiencePlayer"
		_day_ambience_player.bus = &"SFX"
		add_child(_day_ambience_player)
	if _night_ambience_player == null:
		_night_ambience_player = AudioStreamPlayer.new()
		_night_ambience_player.name = "NightAmbiencePlayer"
		_night_ambience_player.bus = &"SFX"
		add_child(_night_ambience_player)
	var day_st := day_ambience_stream if day_ambience_stream != null else _create_room_tone_stream(true)
	var night_st := night_ambience_stream if night_ambience_stream != null else _create_room_tone_stream(false)
	if day_st != null and "loop" in day_st:
		day_st.set("loop", true)
	if night_st != null and "loop" in night_st:
		night_st.set("loop", true)
	_day_ambience_player.stream = day_st
	_night_ambience_player.stream = night_st
	_day_ambience_player.volume_db = -80.0
	_night_ambience_player.volume_db = -80.0
	_day_ambience_player.play()
	_night_ambience_player.play()


func _update_ambience(is_day: bool, immediate: bool) -> void:
	if _day_ambience_player == null or _night_ambience_player == null:
		return
	if _ambience_tween and _ambience_tween.is_valid():
		_ambience_tween.kill()
	var day_target := ambience_volume_db if is_day else -80.0
	var night_target := -80.0 if is_day else ambience_volume_db
	if immediate:
		_day_ambience_player.volume_db = day_target
		_night_ambience_player.volume_db = night_target
		return
	var dur := maxf(ambience_crossfade_duration, 0.1)
	_ambience_tween = create_tween()
	_ambience_tween.parallel().tween_property(_day_ambience_player, "volume_db", day_target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_ambience_tween.parallel().tween_property(_night_ambience_player, "volume_db", night_target, dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _create_room_tone_stream(is_day: bool) -> AudioStreamWAV:
	# Cichy zapętlony room tone placeholder: cieplejszy szum powietrza w dzień, niższy pomruk w nocy.
	var sample_rate := 22050
	var duration := 2.0
	var count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(count * 2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6101 if is_day else 6202
	var lp := 0.0
	var lp_rate := 0.06 if is_day else 0.025
	for i in range(count):
		var t := float(i) / float(sample_rate)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), lp_rate)
		var hum := sin(TAU * (95.0 if is_day else 62.0) * t) * (0.04 if is_day else 0.08)
		var s := clampf((lp * 0.65 + hum) * 0.45, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(s * 32767.0)), -32768, 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = count
	wav.data = data
	return wav


func _resolve_nodes() -> void:
	if _nodes_resolved:
		return
	_world_env = get_node_or_null(world_environment_path) as WorldEnvironment
	_sun_light = get_node_or_null(sun_light_path) as DirectionalLight3D
	_ceiling_light = get_node_or_null(ceiling_light_path) as OmniLight3D
	_desk_lamp_light = get_node_or_null(desk_lamp_light_path) as OmniLight3D
	_desk_lamp_interactable = get_node_or_null(desk_lamp_interactable_path)
	_sky_panel = get_node_or_null(sky_panel_path) as Node3D
	_street_lamp_light = get_node_or_null(street_lamp_light_path) as OmniLight3D
	_street_lamp_bulb = get_node_or_null(street_lamp_bulb_path) as Node3D
	_exterior_lit_window_sample = get_node_or_null(exterior_lit_window_sample_path) as Node3D
	_status_label = get_node_or_null(status_label_path) as Label
	if _status_label == null:
		_status_label = get_node_or_null("../UI/TimeOfDayRow/TimeOfDayLabel") as Label
	if _status_label == null:
		_status_label = get_node_or_null("../UI/TimeOfDayLabel") as Label
	_nodes_resolved = true


func _capture_night_state() -> void:
	if _night_captured:
		return
	if _world_env and _world_env.environment:
		# Kopiujemy Environment, aby zmiany dnia/nocy nigdy nie nadpisywały współdzielonego SubResource przy reload_current_scene().
		_world_env.environment = _world_env.environment.duplicate() as Environment
		var env := _world_env.environment
		_night_bg_mode = env.background_mode
		_night_bg_color = env.background_color
		_night_sky = env.sky
		_night_ambient_source = env.ambient_light_source
		_night_ambient_color = env.ambient_light_color
		_night_ambient_energy = env.ambient_light_energy
		_night_fog_enabled = env.fog_enabled
		_night_fog_color = env.fog_light_color
		_night_fog_density = env.fog_density
		_night_glow_enabled = env.glow_enabled
		_night_glow_intensity = env.glow_intensity
		_night_glow_bloom = env.glow_bloom
		_night_glow_hdr_threshold = env.glow_hdr_threshold
	if _sun_light:
		_night_sun_visible = _sun_light.visible
		_night_sun_color = _sun_light.light_color
		_night_sun_energy = _sun_light.light_energy
	if _ceiling_light:
		_night_ceiling_visible = _ceiling_light.visible
		_night_ceiling_color = _ceiling_light.light_color
		_night_ceiling_energy = _ceiling_light.light_energy
	if _desk_lamp_light:
		_night_desk_visible = _desk_lamp_light.visible
		_night_desk_color = _desk_lamp_light.light_color
		_night_desk_energy = _desk_lamp_light.light_energy
	if _sky_panel and _sky_panel is CSGPrimitive3D:
		_night_sky_panel_mat = (_sky_panel as CSGPrimitive3D).material
	_night_captured = true


func _ensure_day_resources() -> void:
	if _day_sky == null:
		_day_sky = Sky.new()
		_day_sky.sky_material = ProceduralSkyMaterial.new()
	var sky_mat := _day_sky.sky_material as ProceduralSkyMaterial
	if sky_mat:
		sky_mat.sky_top_color = day_sky_top_color
		sky_mat.sky_horizon_color = day_sky_horizon_color
		sky_mat.ground_bottom_color = day_ground_bottom_color
		sky_mat.ground_horizon_color = day_sky_horizon_color
		sky_mat.sun_angle_max = 28.0

	if _day_sky_panel_mat == null:
		_day_sky_panel_mat = StandardMaterial3D.new()
	_day_sky_panel_mat.albedo_color = day_window_sky_albedo
	_day_sky_panel_mat.emission_enabled = true
	_day_sky_panel_mat.emission = day_window_sky_emission
	_day_sky_panel_mat.emission_energy_multiplier = day_window_sky_emission_energy
	_day_sky_panel_mat.roughness = 1.0


func _apply_day() -> void:
	if _world_env and _world_env.environment:
		var env := _world_env.environment
		env.background_mode = Environment.BG_SKY
		env.sky = _day_sky
		env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color = day_ambient_color
		env.ambient_light_energy = day_ambient_energy
		env.fog_enabled = day_fog_enabled
		env.glow_enabled = day_glow_enabled
		env.glow_intensity = day_glow_intensity
		env.glow_bloom = day_glow_bloom
		env.glow_hdr_threshold = day_glow_hdr_threshold

	if _sun_light:
		_sun_light.visible = true
		_sun_light.light_color = day_sun_color
		_sun_light.light_energy = day_sun_energy
		_sun_light.shadow_enabled = day_sun_shadows

	if _ceiling_light:
		_ceiling_light.visible = day_ceiling_light_energy > 0.001
		_ceiling_light.light_color = day_ceiling_light_color
		_ceiling_light.light_energy = day_ceiling_light_energy

	if _desk_lamp_light:
		_desk_lamp_light.visible = day_desk_lamp_on
		_desk_lamp_light.light_color = _night_desk_color
		_desk_lamp_light.light_energy = day_desk_lamp_energy if day_desk_lamp_on else _night_desk_energy

	if _sky_panel:
		_sky_panel.visible = false
	_set_exterior_night_active(false)


func _apply_night() -> void:
	if _world_env and _world_env.environment:
		var env := _world_env.environment
		env.background_mode = _night_bg_mode
		env.background_color = _night_bg_color
		env.sky = _night_sky
		env.ambient_light_source = _night_ambient_source
		env.ambient_light_color = _night_ambient_color
		env.ambient_light_energy = _night_ambient_energy
		env.fog_enabled = _night_fog_enabled
		env.fog_light_color = _night_fog_color
		env.fog_density = _night_fog_density
		env.glow_enabled = _night_glow_enabled
		env.glow_intensity = _night_glow_intensity
		env.glow_bloom = _night_glow_bloom
		env.glow_hdr_threshold = _night_glow_hdr_threshold

	if _sun_light:
		_sun_light.visible = _night_sun_visible
		_sun_light.light_color = _night_sun_color
		_sun_light.light_energy = _night_sun_energy
		_sun_light.shadow_enabled = night_sun_shadows

	if _ceiling_light:
		_ceiling_light.visible = _night_ceiling_visible
		_ceiling_light.light_color = _night_ceiling_color
		_ceiling_light.light_energy = _night_ceiling_energy

	if _desk_lamp_light:
		_desk_lamp_light.visible = _night_desk_visible
		_desk_lamp_light.light_color = _night_desk_color
		_desk_lamp_light.light_energy = _night_desk_energy

	if _sky_panel:
		_sky_panel.visible = true
		if _sky_panel is CSGPrimitive3D and _night_sky_panel_mat != null:
			(_sky_panel as CSGPrimitive3D).material = _night_sky_panel_mat
	_set_exterior_night_active(true)


func _set_exterior_night_active(night_active: bool) -> void:
	if _street_lamp_light:
		_street_lamp_light.visible = night_active
	if _street_lamp_bulb and _street_lamp_bulb is CSGPrimitive3D:
		var bulb_mat := (_street_lamp_bulb as CSGPrimitive3D).material as StandardMaterial3D
		if bulb_mat:
			bulb_mat.emission_enabled = night_active
	if _exterior_lit_window_sample and _exterior_lit_window_sample is CSGPrimitive3D:
		var win_mat := (_exterior_lit_window_sample as CSGPrimitive3D).material as StandardMaterial3D
		if win_mat:
			win_mat.emission_enabled = night_active


func _sync_desk_lamp_prompt() -> void:
	if _desk_lamp_interactable and _desk_lamp_interactable.has_method("_sync_lamp_prompt"):
		_desk_lamp_interactable.call("_sync_lamp_prompt")


func _update_status_label() -> void:
	if _status_label == null:
		return
	var mode_text := "Dzień" if _is_day else "Noc"
	var parent_node := _status_label.get_parent()
	if parent_node != null and parent_node.name == "TimeOfDayRow":
		_status_label.text = ": %s" % mode_text
		return
	var key_text := OS.get_keycode_string(toggle_key)
	if key_text.is_empty():
		_status_label.text = "Pora dnia: %s" % mode_text
	else:
		_status_label.text = "Pora dnia [%s]: %s" % [key_text, mode_text]
