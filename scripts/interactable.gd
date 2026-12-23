extends Node
class_name Interactable

## Tekst wyświetlany w podpowiedzi jako "[E] <prompt_text>"
@export var prompt_text: String = "Zbadaj"

@export_group("Przełączanie lampki")
@export var is_toggle_lamp: bool = false
@export var target_light: Light3D
@export var click_sound: AudioStream
@export var click_volume_db: float = -10.0

@export_group("Inspekcja w DialogueUI")
@export var speaker_name: String = ""
@export_multiline var inspect_lines: Array[String] = []

var _click_player: AudioStreamPlayer


func _ready() -> void:
	if is_toggle_lamp:
		if target_light == null:
			target_light = _find_fallback_light()
		_sync_lamp_prompt()
		_setup_click_audio()


func interact(caller: Node = null) -> void:
	if is_toggle_lamp:
		if target_light == null:
			target_light = _find_fallback_light()
		if target_light:
			target_light.visible = not target_light.visible
			_sync_lamp_prompt()
		_play_click_sound()
		return

	if inspect_lines.is_empty():
		return

	var dialogue_host := _find_dialogue_host()
	if dialogue_host and dialogue_host.has_method("start_object_dialogue"):
		var player_node := caller if caller is Node3D else _find_player_node()
		dialogue_host.call("start_object_dialogue", speaker_name, inspect_lines, player_node)


func _sync_lamp_prompt() -> void:
	if target_light:
		prompt_text = "Zgaś lampkę" if target_light.visible else "Zapal lampkę"


func _find_fallback_light() -> Light3D:
	for child in get_children():
		if child is Light3D:
			return child as Light3D
	var parent := get_parent()
	if parent:
		for sibling in parent.get_children():
			if sibling is Light3D:
				return sibling as Light3D
	return null


func _find_dialogue_host() -> Node:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return null
	var talk_area := scene_root.find_child("TalkArea", true, false)
	if talk_area and talk_area.has_method("start_object_dialogue"):
		return talk_area
	return null


func _find_player_node() -> Node3D:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return null
	return scene_root.find_child("Player", true, false) as Node3D


func _setup_click_audio() -> void:
	if _click_player == null:
		_click_player = get_node_or_null("ClickAudio") as AudioStreamPlayer
	if _click_player == null:
		_click_player = AudioStreamPlayer.new()
		_click_player.name = "ClickAudio"
		add_child(_click_player)
	if click_sound == null:
		click_sound = _create_switch_click_stream()
	_click_player.bus = &"SFX"
	_click_player.stream = click_sound
	_click_player.volume_db = click_volume_db


func _play_click_sound() -> void:
	if _click_player == null:
		_setup_click_audio()
	if _click_player and click_sound:
		_click_player.volume_db = click_volume_db
		_click_player.pitch_scale = randf_range(0.95, 1.05)
		_click_player.play()


func _create_switch_click_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.022
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)

	var rng := RandomNumberGenerator.new()
	rng.seed = 4096

	var lp := 0.0
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var snap := sin(TAU * 1850.0 * t) * exp(-t * 320.0) * 0.55
		var body := sin(TAU * 420.0 * t) * exp(-t * 190.0) * 0.35
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.45)
		var noise := lp * exp(-t * 280.0) * 0.35
		var env := 1.0 if i > 20 else float(i) / 20.0
		var sample := clampf((snap + body + noise) * env, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(sample * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav
