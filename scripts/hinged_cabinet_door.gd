extends Node3D
class_name HingedCabinetDoor

## Reużywalne drzwiczki na zawiasie (lodówka, szafki, piekarnik) otwierane pod [E].
## Skrypt podpina się do węzła zawiasu (pivot) ustawionego dokładnie przy krawędzi drzwiczek;
## drzwiczki (CSG z kolizją) i uchwyty są jego dziećmi, więc obracają się razem z nim.

## Tekst podpowiedzi wyświetlany pod celownikiem jako "[E] <prompt_text>" (aktualizowany automatycznie).
@export var prompt_text: String = "Otwórz"
@export var open_prompt_text: String = "Otwórz"
@export var close_prompt_text: String = "Zamknij"

@export_group("Zawias")
## Kąt otwarcia w stopniach (dodatni = obrót zgodny z regułą prawej dłoni wokół open_axis).
@export var open_angle_deg: float = 95.0
## Lokalna oś zawiasu. Pionowe drzwiczki: Vector3.UP / Vector3.DOWN, piekarnik uchylany w dół: oś pozioma.
@export var open_axis: Vector3 = Vector3.UP
@export var tween_duration: float = 0.35
@export var start_open: bool = false

@export_group("Dźwięk")
@export var play_sounds: bool = true
@export var open_sound: AudioStream
@export var close_sound: AudioStream
@export var sound_volume_db: float = -13.0

var is_open: bool = false
var _closed_basis: Basis = Basis.IDENTITY
var _angle_rad: float = 0.0
var _tween: Tween
var _audio: AudioStreamPlayer3D


func _ready() -> void:
	_closed_basis = transform.basis
	_setup_audio()
	is_open = start_open
	_set_angle(deg_to_rad(open_angle_deg) if start_open else 0.0)
	_sync_prompt()


func interact(_caller: Node = null) -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	is_open = not is_open
	_sync_prompt()

	var target := deg_to_rad(open_angle_deg) if is_open else 0.0
	var full := maxf(absf(deg_to_rad(open_angle_deg)), 0.001)
	var duration := maxf(tween_duration * absf(target - _angle_rad) / full, 0.08)
	_tween = create_tween()
	_tween.tween_method(_set_angle, _angle_rad, target, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if not is_open:
		# Krótki "klik" domknięcia dopiero w chwili, gdy drzwiczki dotkną korpusu
		_tween.tween_callback(_play_sound.bind(close_sound, randf_range(0.95, 1.05)))
	else:
		_play_sound(open_sound, randf_range(0.95, 1.06))


func set_open(open_state: bool) -> void:
	if open_state != is_open:
		interact(null)


func _set_angle(angle_rad: float) -> void:
	_angle_rad = angle_rad
	var axis := open_axis.normalized() if open_axis.length_squared() > 0.0001 else Vector3.UP
	var t := transform
	t.basis = _closed_basis * Basis(axis, angle_rad)
	transform = t


func _sync_prompt() -> void:
	prompt_text = close_prompt_text if is_open else open_prompt_text


func _setup_audio() -> void:
	if not play_sounds:
		return
	_audio = AudioStreamPlayer3D.new()
	_audio.name = "HingeAudio"
	_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
	_audio.unit_size = 3.0
	_audio.max_distance = 14.0
	_audio.bus = &"SFX"
	add_child(_audio)
	if open_sound == null:
		open_sound = _create_open_stream()
	if close_sound == null:
		close_sound = _create_close_stream()


func _play_sound(stream: AudioStream, pitch: float) -> void:
	if not play_sounds or _audio == null or stream == null:
		return
	_audio.stream = stream
	_audio.volume_db = sound_volume_db
	_audio.pitch_scale = pitch
	_audio.play()


## Miękkie odklejenie uszczelki / zatrzasku + krótkie, ciche skrzypnięcie zawiasu.
func _create_open_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var count := int(sample_rate * 0.16)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7411
	var lp := 0.0
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var pop := sin(TAU * 310.0 * t) * exp(-t * 85.0) * 0.6
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.09)
		var creak_env := clampf((t - 0.03) * 14.0, 0.0, 1.0) * exp(-maxf(t - 0.03, 0.0) * 22.0)
		var creak := sin(TAU * (640.0 + 90.0 * sin(TAU * 23.0 * t)) * t) * creak_env * 0.16
		var val := pop + lp * exp(-t * 40.0) * 0.25 + creak
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_wav(samples, sample_rate, 0.7 / max_abs)


## Głuche stuknięcie domykanych drzwiczek.
func _create_close_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var count := int(sample_rate * 0.09)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7412
	var lp := 0.0
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var thud := sin(TAU * 140.0 * t) * exp(-t * 60.0) * 0.8 + sin(TAU * 420.0 * t) * exp(-t * 110.0) * 0.3
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.2)
		var val := thud + lp * exp(-t * 120.0) * 0.22
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_wav(samples, sample_rate, 0.8 / max_abs)


func _encode_wav(samples: PackedFloat32Array, sample_rate: int, gain: float) -> AudioStreamWAV:
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in range(samples.size()):
		var s := clampf(samples[i] * gain, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(s * 32767.0)), -32768, 32767))
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav
