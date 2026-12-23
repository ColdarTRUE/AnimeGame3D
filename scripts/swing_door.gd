extends Node3D
class_name SwingDoor

## Drzwi na zawiasie otwierane fizycznym naporem ciała, z miękkim samozamykaczem i blokadą na klucz pod [E].

signal lock_state_changed(locked: bool)

@export var prompt_text: String = "Zamknij na klucz"

@export_group("Fizyka pchania i zawias")
@export_range(30.0, 120.0, 1.0) var max_open_angle_deg: float = 85.0
## Siła naporu przekładana na przyspieszenie kątowe przy pchaniu skrzydła ciałem.
@export var push_force_multiplier: float = 7.5
@export var max_angular_speed: float = 3.8
@export var hinge_damping: float = 5.5
@export var lock_angle_tolerance_deg: float = 4.0

@export_group("Samozamykacz")
@export var closer_delay: float = 0.45
## Prędkość powolnego, miękkiego domykania do 0° po odejściu z progu.
@export var closer_speed: float = 1.05
@export var closer_damping: float = 3.2
@export var latch_snap_angle_deg: float = 1.5
@export var latch_max_angular_speed: float = 1.25

@export_group("Blokada na klucz")
@export var is_locked: bool = false
@export var permanently_locked: bool = false
@export var lock_prompt_text: String = "Zamknij na klucz"
@export var unlock_prompt_text: String = "Odblokuj drzwi"
@export var permanent_lock_prompt_text: String = "Zamknięte na stałe"
@export var not_closed_message: String = "Najpierw domknij drzwi"
@export var permanent_lock_message: String = "Drzwi są zamknięte na stałe"

@export_group("Dźwięki")
@export var lock_sound: AudioStream
@export var rattle_sound: AudioStream
@export var swing_sound: AudioStream
@export var sound_volume_db: float = -10.0

@onready var hinge_pivot: Node3D = get_node_or_null("HingePivot") as Node3D
@onready var trigger_front: Area3D = get_node_or_null("TriggerAreaFront") as Area3D
@onready var trigger_back: Area3D = get_node_or_null("TriggerAreaBack") as Area3D
@onready var audio_player: AudioStreamPlayer3D = get_node_or_null("DoorAudio") as AudioStreamPlayer3D

var _current_angle_rad: float = 0.0
var _angular_velocity: float = 0.0
var _push_grace_timer: float = 0.0
var _leave_threshold_timer: float = 0.0
var _rattle_cooldown: float = 0.0
var _swing_sound_cooldown: float = 0.0
var _bodies_in_threshold: Array[Node3D] = []


func _ready() -> void:
	_setup_audio()
	_connect_threshold_sensors()
	if hinge_pivot:
		_current_angle_rad = hinge_pivot.rotation.y
	if permanently_locked:
		is_locked = true
	if is_locked:
		_current_angle_rad = 0.0
		_angular_velocity = 0.0
		if hinge_pivot:
			hinge_pivot.rotation.y = 0.0
	_sync_prompt()


func _physics_process(delta: float) -> void:
	_prune_invalid_bodies()
	_rattle_cooldown = maxf(_rattle_cooldown - delta, 0.0)
	_swing_sound_cooldown = maxf(_swing_sound_cooldown - delta, 0.0)
	_push_grace_timer = maxf(_push_grace_timer - delta, 0.0)

	if is_locked:
		_current_angle_rad = 0.0
		_angular_velocity = 0.0
		if hinge_pivot:
			hinge_pivot.rotation.y = 0.0
		return

	var occupied := not _bodies_in_threshold.is_empty()
	if occupied or _push_grace_timer > 0.0:
		_leave_threshold_timer = 0.0
	else:
		_leave_threshold_timer += delta

	var is_closing := false
	if _push_grace_timer > 0.0:
		# Pchane ciałem — tłumienie daje wrażenie ciężaru i pozwala uchylić np. na 30-45°
		_angular_velocity *= exp(-hinge_damping * delta)
	elif occupied and absf(_current_angle_rad) > deg_to_rad(3.0):
		# Gracz/NPC stoi w półotwartym progu — wyhamuj skrzydło bez domykania na niego
		_angular_velocity *= exp(-hinge_damping * delta)
	elif _leave_threshold_timer >= maxf(closer_delay, 0.0):
		is_closing = true
		# Nikogo nie ma w progu — bardzo miękki i powolny powrót samozamykacza do 0°
		if absf(_current_angle_rad) > 0.002 or absf(_angular_velocity) > 0.005:
			var target_vel := clampf(-_current_angle_rad * closer_speed * 2.2, -closer_speed, closer_speed)
			_angular_velocity = lerpf(_angular_velocity, target_vel, clampf(closer_damping * delta, 0.0, 1.0))
		else:
			_current_angle_rad = 0.0
			_angular_velocity = 0.0

	var max_rad := deg_to_rad(clampf(max_open_angle_deg, 30.0, 120.0))
	var prev_angle_rad := _current_angle_rad
	_angular_velocity = clampf(_angular_velocity, -max_angular_speed, max_angular_speed)
	_current_angle_rad += _angular_velocity * delta

	if _current_angle_rad > max_rad:
		_current_angle_rad = max_rad
		if _angular_velocity > 0.0:
			_angular_velocity = 0.0
	elif _current_angle_rad < -max_rad:
		_current_angle_rad = -max_rad
		if _angular_velocity < 0.0:
			_angular_velocity = 0.0

	if _push_grace_timer <= 0.0:
		var crossed_zero := (prev_angle_rad > 0.0005 and _current_angle_rad <= 0.0) or (prev_angle_rad < -0.0005 and _current_angle_rad >= 0.0)
		var near_zero := absf(_current_angle_rad) < deg_to_rad(latch_snap_angle_deg)
		var slow_enough := absf(_angular_velocity) <= latch_max_angular_speed
		if crossed_zero or ((is_closing or not occupied) and near_zero and slow_enough):
			_current_angle_rad = 0.0
			_angular_velocity = 0.0

	if hinge_pivot:
		hinge_pivot.rotation.y = _current_angle_rad


## Wywoływane z CharacterBody3D podczas kolizji ze skrzydłem drzwi.
func apply_body_push(pusher: Node3D, contact_world: Vector3, contact_normal: Vector3, push_speed: float, delta: float) -> void:
	if hinge_pivot == null or pusher == null:
		return
	if push_speed <= 0.04:
		return

	if is_locked:
		if _rattle_cooldown <= 0.0 and push_speed > 0.65:
			_play_door_sound(rattle_sound, 0.96)
			_rattle_cooldown = 0.65
		return

	var r_vec := contact_world - hinge_pivot.global_position
	r_vec.y = 0.0
	var r_len := r_vec.length()
	if r_len < 0.05:
		return
	if r_len < 0.30:
		r_vec = r_vec.normalized() * 0.30

	var force_dir := -contact_normal
	force_dir.y = 0.0
	if force_dir.length_squared() < 0.0001:
		return
	force_dir = force_dir.normalized()

	# Moment obrotowy wokół osi Y: r × F (w układzie Godota +ry obraca skrzydło +X w stronę -Z)
	var torque_y := r_vec.cross(force_dir).y
	var effective_push := clampf(push_speed, 0.0, 4.5)
	var was_nearly_closed := absf(_current_angle_rad) < deg_to_rad(5.0)

	_angular_velocity += torque_y * effective_push * push_force_multiplier * delta * 12.0
	_angular_velocity = clampf(_angular_velocity, -max_angular_speed, max_angular_speed)
	_push_grace_timer = 0.14
	_leave_threshold_timer = 0.0

	if was_nearly_closed and absf(_angular_velocity) > 0.45 and _swing_sound_cooldown <= 0.0:
		_play_door_sound(swing_sound, randf_range(0.95, 1.05))
		_swing_sound_cooldown = 0.6


func interact(caller: Node = null) -> void:
	if permanently_locked:
		is_locked = true
		_play_door_sound(rattle_sound, 0.94)
		_show_message_to_player(caller, permanent_lock_message)
		_sync_prompt()
		return

	var cur_deg := absf(rad_to_deg(_current_angle_rad))
	if is_locked:
		is_locked = false
		_play_door_sound(lock_sound, 1.08)
		_sync_prompt()
		lock_state_changed.emit(false)
		return

	if cur_deg >= lock_angle_tolerance_deg:
		_play_door_sound(rattle_sound, 1.0)
		_show_message_to_player(caller, not_closed_message)
		return

	is_locked = true
	_current_angle_rad = 0.0
	_angular_velocity = 0.0
	_push_grace_timer = 0.0
	if hinge_pivot:
		hinge_pivot.rotation.y = 0.0
	_play_door_sound(lock_sound, 0.90)
	_sync_prompt()
	lock_state_changed.emit(true)


func _connect_threshold_sensors() -> void:
	# Czujniki służą wyłącznie do wykrywania, czy gracz stoi w progu (nie otwierają drzwi automatycznie).
	for area in [trigger_front, trigger_back]:
		if area == null:
			continue
		area.monitoring = true
		area.monitorable = false
		if not area.body_entered.is_connected(_on_threshold_body_entered):
			area.body_entered.connect(_on_threshold_body_entered)
		if not area.body_exited.is_connected(_on_threshold_body_exited):
			area.body_exited.connect(_on_threshold_body_exited)


func _on_threshold_body_entered(body: Node) -> void:
	if not _is_valid_occupant(body):
		return
	var b3d := body as Node3D
	if b3d and not _bodies_in_threshold.has(b3d):
		_bodies_in_threshold.append(b3d)
	_leave_threshold_timer = 0.0


func _on_threshold_body_exited(body: Node) -> void:
	if not (body is Node3D):
		return
	var b3d := body as Node3D
	if not _is_body_in_either_sensor(b3d):
		_bodies_in_threshold.erase(b3d)


func _is_body_in_either_sensor(b3d: Node3D) -> bool:
	for area in [trigger_front, trigger_back]:
		if area and area.overlaps_body(b3d):
			return true
	return false


func _is_valid_occupant(body: Node) -> bool:
	if body == null:
		return false
	return body.is_in_group(&"player") or body.is_in_group(&"npc") or body is CharacterBody3D


func _prune_invalid_bodies() -> void:
	for i in range(_bodies_in_threshold.size() - 1, -1, -1):
		var b := _bodies_in_threshold[i]
		if b == null or not is_instance_valid(b) or not _is_body_in_either_sensor(b):
			_bodies_in_threshold.remove_at(i)


func _sync_prompt() -> void:
	if permanently_locked:
		prompt_text = permanent_lock_prompt_text
	elif is_locked:
		prompt_text = unlock_prompt_text
	else:
		prompt_text = lock_prompt_text


func _show_message_to_player(caller: Node, message: String) -> void:
	if message.strip_edges().is_empty():
		return
	var target: Node = caller
	if target == null or not target.has_method("show_pickup_toast"):
		var scene_root := get_tree().current_scene
		if scene_root:
			target = scene_root.find_child("Player", true, false)
	if target and target.has_method("show_pickup_toast"):
		target.call("show_pickup_toast", message, 1.8, 0.35)


func _setup_audio() -> void:
	if audio_player == null:
		audio_player = AudioStreamPlayer3D.new()
		audio_player.name = "DoorAudio"
		audio_player.position = Vector3(0.35, 1.05, 0.0)
		audio_player.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		add_child(audio_player)
	audio_player.bus = &"SFX"
	if lock_sound == null:
		lock_sound = _create_lock_click_stream()
	if rattle_sound == null:
		rattle_sound = _create_rattle_stream()
	if swing_sound == null:
		swing_sound = _create_swing_whoosh_stream()


func _play_door_sound(stream: AudioStream, pitch: float = 1.0) -> void:
	if audio_player == null or stream == null:
		return
	audio_player.stream = stream
	audio_player.volume_db = sound_volume_db
	audio_player.pitch_scale = pitch
	audio_player.play()


func _create_lock_click_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.055
	var count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9001
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var pulse1 := sin(TAU * 1180.0 * t) * exp(-t * 140.0) * 0.65
		var t2 := maxf(t - 0.018, 0.0)
		var pulse2 := (sin(TAU * 760.0 * t2) * exp(-t2 * 160.0) * 0.55) if t >= 0.018 else 0.0
		var click_n := rng.randf_range(-1.0, 1.0) * exp(-t * 210.0) * 0.25
		var val := pulse1 + pulse2 + click_n
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_wav(samples, sample_rate, 0.85 / max_abs)


func _create_rattle_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.11
	var count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9002
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var s1 := sin(TAU * 420.0 * t) * exp(-t * 95.0) * 0.5
		var t2 := maxf(t - 0.045, 0.0)
		var s2 := (sin(TAU * 510.0 * t2) * exp(-t2 * 110.0) * 0.45) if t >= 0.045 else 0.0
		var n := rng.randf_range(-1.0, 1.0) * exp(-t * 80.0) * 0.18
		var val := s1 + s2 + n
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_wav(samples, sample_rate, 0.75 / max_abs)


func _create_swing_whoosh_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.14
	var count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9003
	var lp := 0.0
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(count)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.12)
		var env := pow(sin(PI * norm_t), 1.1) * exp(-t * 9.0)
		var val := lp * env
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_wav(samples, sample_rate, 0.45 / max_abs)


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
