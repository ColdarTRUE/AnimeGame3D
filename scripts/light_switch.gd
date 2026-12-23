extends StaticBody3D
class_name LightSwitch

## Reużywalny włącznik światła ścienny pod [E] — steruje światłami pokoju oraz emisją kloszy lamp.

@export var prompt_text: String = "Wyłącz światło"
@export var on_prompt_text: String = "Wyłącz światło"
@export var off_prompt_text: String = "Włącz światło"
@export var start_on: bool = true
@export var default_light_energy: float = 0.55
@export var shade_emission_color: Color = Color(1.0, 0.86, 0.65, 1.0)
@export var shade_emission_energy: float = 0.8
@export var target_lights: Array[NodePath] = []
@export var target_shades: Array[NodePath] = []

@onready var rocker_pivot: Node3D = get_node_or_null("RockerPivot") as Node3D
@onready var audio_player: AudioStreamPlayer3D = get_node_or_null("SwitchAudio") as AudioStreamPlayer3D
@onready var indicator_led: MeshInstance3D = get_node_or_null("IndicatorLED") as MeshInstance3D

var _lights: Array[Light3D] = []
var _base_energies: Array[float] = []
var _shade_mats: Array[StandardMaterial3D] = []
var _is_on: bool = true
var _click_stream: AudioStreamWAV


func _ready() -> void:
	_setup_audio()
	_resolve_targets()

	# Zsynchronizuj początkowy stan na podstawie aktywnych świateł, jeśli istnieją
	if not _lights.is_empty():
		_is_on = _lights[0].visible and _lights[0].light_energy > 0.001
	else:
		_is_on = start_on

	_apply_state(_is_on, false)


func _process(_delta: float) -> void:
	if _lights.is_empty():
		return
	var external_on := _lights[0].visible and _lights[0].light_energy > 0.001
	if external_on != _is_on:
		_is_on = external_on
		_apply_shades(_is_on)
		_sync_visuals()


func interact(_caller: Node = null) -> void:
	_is_on = not _is_on
	_apply_state(_is_on, true)


func _resolve_targets() -> void:
	_lights.clear()
	_base_energies.clear()
	for path in target_lights:
		var light_node := get_node_or_null(path) as Light3D
		if light_node != null:
			_lights.append(light_node)
			var base_e := light_node.light_energy
			if base_e <= 0.001:
				base_e = default_light_energy
			_base_energies.append(base_e)

	_shade_mats.clear()
	for path in target_shades:
		var mesh_inst := get_node_or_null(path) as MeshInstance3D
		if mesh_inst == null:
			continue
		var mat := _ensure_unique_shade_material(mesh_inst)
		if mat != null:
			_shade_mats.append(mat)


func _ensure_unique_shade_material(mesh_inst: MeshInstance3D) -> StandardMaterial3D:
	var src_mat: Material = mesh_inst.material_override
	if src_mat == null and mesh_inst.mesh != null and mesh_inst.mesh.get_surface_count() > 0:
		src_mat = mesh_inst.mesh.surface_get_material(0)
	var unique_mat: StandardMaterial3D
	if src_mat is StandardMaterial3D:
		unique_mat = (src_mat as StandardMaterial3D).duplicate() as StandardMaterial3D
	else:
		unique_mat = StandardMaterial3D.new()
		unique_mat.albedo_color = Color(0.95, 0.88, 0.75, 1.0)
	if unique_mat.emission == Color(0.0, 0.0, 0.0, 1.0):
		unique_mat.emission = shade_emission_color
	mesh_inst.material_override = unique_mat
	return unique_mat


func _apply_state(turn_on: bool, play_click: bool) -> void:
	for i in range(_lights.size()):
		var light_node := _lights[i]
		if not is_instance_valid(light_node):
			continue
		light_node.visible = turn_on
		if turn_on and light_node.light_energy <= 0.001:
			light_node.light_energy = _base_energies[i]

	_apply_shades(turn_on)
	_sync_visuals()

	if play_click and audio_player and _click_stream:
		audio_player.stream = _click_stream
		audio_player.pitch_scale = randf_range(0.96, 1.04)
		audio_player.play()


func _apply_shades(turn_on: bool) -> void:
	for mat in _shade_mats:
		if not is_instance_valid(mat):
			continue
		mat.emission_enabled = turn_on
		mat.emission_energy_multiplier = shade_emission_energy if turn_on else 0.0


func _sync_visuals() -> void:
	prompt_text = on_prompt_text if _is_on else off_prompt_text
	if rocker_pivot:
		rocker_pivot.rotation_degrees.x = -14.0 if _is_on else 14.0
	if indicator_led:
		# Delikatna dioda lokalizacyjna widoczna tylko wtedy, gdy światło jest wyłączone
		indicator_led.visible = not _is_on


func _setup_audio() -> void:
	_click_stream = _create_click_stream(0.022, 1300.0)


func _create_click_stream(duration: float, freq: float) -> AudioStreamWAV:
	var sample_rate := 44100
	var count := maxi(int(sample_rate * duration), 64)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var env := exp(-t * 170.0)
		var val := (sin(TAU * freq * t) * 0.65 + sin(TAU * (freq * 2.1) * t) * 0.35) * env
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))

	var data := PackedByteArray()
	data.resize(count * 2)
	var gain := 0.85 / max_abs
	for i in range(count):
		var s := clampf(samples[i] * gain, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(s * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav
