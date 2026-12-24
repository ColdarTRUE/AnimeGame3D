extends Area3D

@export var prompt_label: Label
@export var dialog_panel: Control
@export var speaker_label: Label
@export var dialog_text: RichTextLabel
@export var continue_indicator: Control
@export var choices_container: Container

@export var speaker_name: String = "Magician"
@export var prompt_text: String = "Porozmawiaj"
@export var start_node_id: String = "start"
@export_multiline var lines: Array[String] = [
	"Hej... w końcu tu trafiłeś.",
	"Trochę tu cicho wieczorem, prawda?",
	"Rozgość się. Zostaniesz na dłużej?"
]
@export var dialogue_tree: Dictionary = {
	"start": {
		"text": "Hej... w końcu się obudziłeś. Trochę tu cicho wieczorem, prawda?",
		"emotion": "happy",
		"next": "menu_glowne"
	},
	"menu_glowne": {
		"text": "O czym chciałbyś porozmawiać?",
		"emotion": "neutral",
		"choices": [
			{"text": "Co to właściwie za pokój?", "next": "about_room_1"},
			{"text": "Świetnie wyglądasz w tym stroju.", "next": "about_outfit_1"},
			{"text": "Wracam jeszcze się rozejrzeć.", "action": "end"}
		]
	},
	"about_room_1": {
		"text": "Słucham? Myślałam, że sam wiesz najlepiej, skoro tu zasnąłeś...",
		"emotion": "surprised",
		"next": "about_room_2"
	},
	"about_room_2": {
		"text": "Ale tak szczerze — czasem robi się tu strasznie pusto, kiedy zostaję sama na cały wieczór.",
		"emotion": "sad",
		"next": "about_room_3"
	},
	"about_room_3": {
		"text": "Teraz od razu jest przyjemniej! Możesz obejrzeć biurko, książki i przełączyć lampkę.",
		"emotion": "happy",
		"next": "menu_glowne"
	},
	"about_outfit_1": {
		"text": "Serio tak uważasz? Dzięki! Lubię ten kapelusz, choć w niskim pokoju potrafi trochę zawadzać.",
		"emotion": "happy",
		"next": "about_outfit_2"
	},
	"about_outfit_2": {
		"text": "Jeśli chcesz, klawiszem [T] sprawdzisz inne moje stroje, a pod [R] własne!",
		"emotion": "fun",
		"next": "menu_glowne"
	},
	"blood_start": {
		"text": "Chwila... co to jest?! Cały jesteś pochlapany krwią! Czy wszystko w porządku?!",
		"emotion": "surprised",
		"choices": [
			{"text": "Nic mi nie jest, tylko coś sprawdzałem.", "next": "blood_reply_ok"},
			{"text": "Nie pytaj... sam nie wiem, skąd się wzięła.", "next": "blood_reply_weird"},
			{"text": "Zaraz to ogarnę, wracam później.", "action": "end"}
		]
	},
	"blood_reply_ok": {
		"text": "Uff, ale mnie wystraszyłeś! Naprawdę myślałam, że stało się coś złego... Możemy jednak normalnie porozmawiać.",
		"emotion": "sad",
		"next": "menu_glowne"
	},
	"blood_reply_weird": {
		"text": "To brzmi trochę niepokojąco... W każdym razie trzymaj się blisko, dobrze?",
		"emotion": "surprised",
		"next": "menu_glowne"
	},
	"queen_card_1": {
		"text": "O! To przecież moja Królowa Pik! Szukałam jej od dłuższego czasu!",
		"emotion": "surprised",
		"next": "queen_card_2"
	},
	"queen_card_2": {
		"text": "Dzięki, że ją znalazłeś. Zatrzymaj ją na razie — może jeszcze do czegoś nam się przyda!",
		"emotion": "happy",
		"next": "menu_glowne"
	},
	"follow_start_reply": {
		"text": "Jasne, idę za Tobą! Prowadź.",
		"emotion": "happy",
		"action": "end"
	},
	"follow_stop_reply": {
		"text": "Dobrze, poczekam tutaj na Ciebie.",
		"emotion": "neutral",
		"action": "end"
	}
}
@export var chars_per_second: float = 42.0
@export var npc_turn_speed: float = 5.0
@export var npc_turn_threshold_deg: float = 20.0

@export_group("Contextual Dialogues")
@export var bathroom_lines: Array[String] = [
	"Hej! Zapukałbyś chociaż... właśnie wyszłam spod prysznica.",
	"Trochę krępująco, kiedy tak stoisz tu w łazience.",
	"Zaraz się przebiorę, tylko skończę tutaj."
]
@export var sitting_lines: Array[String] = [
	"Miło tak na chwilę usiąść razem, prawda?",
	"Dobrze czasem odpocząć zamiast ciągle chodzić po mieszkaniu.",
	"Zawsze przyjemniej posiedzieć w towarzystwie."
]
@export var kitchen_lines: Array[String] = [
	"Zastanawiałam się, czy nie zrobić czegoś do jedzenia.",
	"W kuchni jest dziś całkiem spokojnie. Zgłodniałeś?",
	"Lubię tu czasem zajrzeć — pachnie jak w domu."
]
@export var salon_lines: Array[String] = [
	"Salon jest całkiem przytulny, zwłaszcza kiedy usiądzie się na kanapie.",
	"Chcesz chwilę posiedzieć albo porozmawiać w salonie?",
	"Czasem zaglądam tu, żeby po prostu odetchnąć."
]
@export var day_lines: Array[String] = [
	"Hej! Ładnie dziś za oknem, prawda?",
	"W dzień mieszkanie wydaje się od razu bardziej żywe.",
	"Dobrze Cię widzieć. Co robimy dalej?"
]
@export var night_lines: Array[String] = [
	"Hej... późno już, trochę tu cicho nocą.",
	"Dobrze, że nie jestem tu sama o tej porze.",
	"Nocą wszystko wydaje się jakieś spokojniejsze."
]

@export_group("Dźwięk pisania")
@export var typewriter_player: AudioStreamPlayer
@export var typewriter_sound: AudioStream
@export var typewriter_volume_db: float = -16.0
@export var typewriter_char_interval: int = 2
@export var typewriter_pitch_min: float = 0.92
@export var typewriter_pitch_max: float = 1.08

@export_group("Mimika twarzy")
@export var face_mesh: MeshInstance3D
@export var blink_interval_min: float = 3.0
@export var blink_interval_max: float = 5.0
@export var blink_duration: float = 0.14
@export var lip_sync_speed: float = 20.0
@export var vowel_step_interval: float = 0.085
@export var mouth_open_weight: float = 0.72
@export_range(0.0, 1.5, 0.05) var emotion_intensity: float = 1.0
@export var emotion_lerp_speed: float = 6.0
@export_range(0.0, 1.0, 0.05) var rest_mouth_close_weight: float = 0.85
@export var hide_teeth_when_closed: bool = true

var player_in_range: bool = false
var is_talking: bool = false
var line_index: int = 0

var _player: Node3D
var _anim_player: AnimationPlayer
var _salute_anim: StringName = &"salute/mixamo_com"
var _idle_anim: StringName = &"idle_anim"
var _is_typing: bool = false
var _typing_progress: float = 0.0
var _current_line: String = ""
var _current_emotion: String = "neutral"
var _current_next_id: String = ""
var _current_action: String = ""
var _current_choices: Array = []
var _using_tree: bool = false
var _active_node_id: String = ""
var _choice_template_btn: Button
var _last_visible_chars: int = 0
var _spoken_char_count: int = 0
var _npc_turning: bool = false
var _is_object_dialogue: bool = false
var _active_lines: Array[String] = []
var _prompt_bar: Control
var _follow_sep_label: Control
var _follow_icon_rect: Control
var _follow_prompt_label: Label
var _last_context_line: Dictionary = {}

const _VOWEL_SHAPES: PackedStringArray = ["Fcl_MTH_A", "Fcl_MTH_I", "Fcl_MTH_O", "Fcl_MTH_E", "Fcl_MTH_U"]
const _TYPING_MOUTH_SHAPES: PackedStringArray = [
	"Fcl_MTH_Fun", "Fcl_MTH_Surprised", "Fcl_MTH_Sorrow", "Fcl_MTH_Angry"
]
const _EXTRA_MOUTH_SHAPES: PackedStringArray = [
	"Fcl_MTH_Up", "Fcl_MTH_Down",
	"Fcl_MTH_Small", "Fcl_MTH_Large", "Fcl_MTH_Neutral", "Fcl_MTH_Joy",
	"Fcl_MTH_SkinFung", "Fcl_MTH_SkinFung_R", "Fcl_MTH_SkinFung_L"
]
const _ALL_EMOTION_SHAPES: PackedStringArray = [
	"Fcl_ALL_Neutral", "Fcl_ALL_Joy", "Fcl_ALL_Fun", "Fcl_ALL_Surprised", "Fcl_ALL_Sorrow", "Fcl_ALL_Angry"
]
const _FACE_EXPR_SHAPES: PackedStringArray = [
	"Fcl_BRW_Joy", "Fcl_BRW_Fun", "Fcl_BRW_Surprised", "Fcl_BRW_Sorrow", "Fcl_BRW_Angry",
	"Fcl_EYE_Joy", "Fcl_EYE_Fun", "Fcl_EYE_Surprised", "Fcl_EYE_Spread", "Fcl_EYE_Sorrow", "Fcl_EYE_Angry"
]
const _EMOTION_PERSISTENT_PRESETS: Dictionary = {
	"neutral": {},
	"happy": {"Fcl_BRW_Joy": 0.65, "Fcl_EYE_Joy": 0.18},
	"joy": {"Fcl_BRW_Joy": 0.65, "Fcl_EYE_Joy": 0.18},
	"fun": {"Fcl_BRW_Fun": 0.60, "Fcl_EYE_Fun": 0.22},
	"surprised": {"Fcl_BRW_Surprised": 0.70, "Fcl_EYE_Surprised": 0.55, "Fcl_EYE_Spread": 0.20},
	"sad": {"Fcl_BRW_Sorrow": 0.65, "Fcl_EYE_Sorrow": 0.28},
	"sorrow": {"Fcl_BRW_Sorrow": 0.65, "Fcl_EYE_Sorrow": 0.28},
	"angry": {"Fcl_BRW_Angry": 0.65, "Fcl_EYE_Angry": 0.28}
}
const _EMOTION_TYPING_MOUTH_PRESETS: Dictionary = {
	"happy": {"Fcl_MTH_Fun": 0.35},
	"joy": {"Fcl_MTH_Fun": 0.35},
	"fun": {"Fcl_MTH_Fun": 0.42},
	"surprised": {"Fcl_MTH_Surprised": 0.26},
	"sad": {"Fcl_MTH_Sorrow": 0.24},
	"sorrow": {"Fcl_MTH_Sorrow": 0.24},
	"angry": {"Fcl_MTH_Angry": 0.25}
}
const _LIP_CYCLE_ORDER: PackedInt32Array = [0, 1, 2, 0, 3, 2]
var _blend_indices: Dictionary = {}
var _vowel_weights: PackedFloat32Array = PackedFloat32Array([0.0, 0.0, 0.0, 0.0, 0.0])
var _typing_mouth_weights: Dictionary = {}
var _face_expr_weights: Dictionary = {}
var _active_vowel_idx: int = 0
var _vowel_step_timer: float = 0.0
var _lip_cycle_pos: int = 0
var _blink_timer: float = 3.5
var _blink_elapsed: float = -1.0


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	_prompt_bar = get_node_or_null("../../UI/PromptBar") as Control
	if _prompt_bar != null:
		if prompt_label == null:
			prompt_label = _prompt_bar.get_node_or_null("PromptLabel") as Label
		_follow_sep_label = _prompt_bar.get_node_or_null("PromptSepLabel") as Control
		_follow_icon_rect = _prompt_bar.get_node_or_null("FollowKeyIcon") as Control
		_follow_prompt_label = _prompt_bar.get_node_or_null("FollowPromptLabel") as Label
		_prompt_bar.visible = false
		_prompt_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	elif prompt_label == null:
		prompt_label = get_node_or_null("../../UI/PromptLabel") as Label
	if dialog_panel == null:
		dialog_panel = get_node_or_null("../../UI/DialogPanel") as Control
	if speaker_label == null and dialog_panel:
		speaker_label = dialog_panel.get_node_or_null("SpeakerNameLabel") as Label
	if dialog_text == null and dialog_panel:
		dialog_text = dialog_panel.get_node_or_null("DialogText") as RichTextLabel
	if dialog_text:
		dialog_text.bbcode_enabled = true
	if continue_indicator == null and dialog_panel:
		continue_indicator = dialog_panel.get_node_or_null("ContinueIndicator") as Control
	if choices_container == null and dialog_panel:
		choices_container = dialog_panel.get_node_or_null("ChoicesContainer") as Container
	if choices_container:
		choices_container.visible = false
		_choice_template_btn = choices_container.get_node_or_null("ChoiceTemplateButton") as Button
		if _choice_template_btn:
			_choice_template_btn.visible = false

	if prompt_label:
		if _prompt_bar == null:
			prompt_label.visible = false
		prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if dialog_panel:
		dialog_panel.visible = false
	if continue_indicator:
		continue_indicator.visible = false
		_ensure_continue_indicator_icon()

	_setup_typewriter_audio()
	_setup_face_blend_shapes()
	_ensure_follow_dialogue_nodes()

	_anim_player = get_parent().get_node_or_null("AnimationPlayer") as AnimationPlayer
	if _anim_player:
		if _anim_player.has_animation_library(&"salute"):
			var salute_lib := _anim_player.get_animation_library(&"salute")
			var anim_list := salute_lib.get_animation_list()
			if not anim_list.is_empty():
				for anim_name in anim_list:
					var anim := salute_lib.get_animation(anim_name)
					if anim != null:
						anim.loop_mode = Animation.LOOP_NONE
				_salute_anim = StringName("salute/%s" % anim_list[0])
		if not _anim_player.has_animation(_idle_anim) and _anim_player.autoplay != &"":
			_idle_anim = _anim_player.autoplay
		_anim_player.animation_finished.connect(_on_animation_finished)


func _can_show_prompt() -> bool:
	if is_talking:
		return false
	if _player == null or not is_instance_valid(_player):
		var scene_root := get_tree().current_scene if get_tree() else null
		if scene_root:
			_player = scene_root.find_child("Player", true, false) as Node3D
	if _player == null or not is_instance_valid(_player):
		return false
	if bool(_player.get("is_dead")) or bool(_player.get("_is_waking_intro")) or bool(_player.get("dialogue_locked")) or bool(_player.get("ui_locked")):
		return false
	return _player.get("_current_interactable") == self


func get_interact_prompt() -> String:
	return prompt_text


func interact(player: Node = null) -> void:
	if player is Node3D:
		_player = player as Node3D
	if is_talking:
		return
	start_dialogue()


func _process(delta: float) -> void:
	_update_face_animation(delta)
	var can_show := _can_show_prompt()
	if can_show:
		_refresh_prompt_label_text()
	_set_prompt_visible(can_show)

	if not is_talking:
		return

	if _is_typing and dialog_text:
		_typing_progress += chars_per_second * delta
		var count := mini(int(_typing_progress), _current_line.length())
		dialog_text.visible_characters = count
		if count >= _current_line.length():
			_finish_typing()
		elif count > _last_visible_chars:
			var should_play_blip := false
			for idx in range(_last_visible_chars, count):
				var ch := _current_line.substr(idx, 1)
				if _is_speakable_char(ch):
					_spoken_char_count += 1
					if not _is_object_dialogue:
						_select_vowel_for_char(ch)
					if (_spoken_char_count - 1) % maxi(typewriter_char_interval, 1) == 0:
						should_play_blip = true
			_last_visible_chars = count
			if should_play_blip:
				_play_typewriter_blip()

	if _npc_turning and _player and is_instance_valid(_player):
		var npc := get_parent() as Node3D
		if npc and (bool(npc.get("is_sitting")) or bool(npc.get("is_walking_to_seat"))):
			_npc_turning = false
		elif npc:
			var to_player := _player.global_position - npc.global_position
			to_player.y = 0.0
			if to_player.length_squared() > 0.0001:
				var desired_yaw := atan2(to_player.x, to_player.z)
				npc.rotation.y = lerp_angle(npc.rotation.y, desired_yaw, clampf(npc_turn_speed * delta, 0.0, 1.0))
				if absf(wrapf(desired_yaw - npc.rotation.y, -PI, PI)) < deg_to_rad(2.0):
					_npc_turning = false


func _on_body_entered(body: Node3D) -> void:
	if body.name == "Player":
		_player = body
		player_in_range = true
		var can_show := _can_show_prompt()
		if can_show:
			_refresh_prompt_label_text()
		_set_prompt_visible(can_show)


func _on_body_exited(body: Node3D) -> void:
	if body.name == "Player":
		player_in_range = false
		if is_talking and not _is_object_dialogue:
			_end_dialogue()
		elif not is_talking:
			_set_prompt_visible(false)
			if dialog_panel:
				dialog_panel.visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not is_talking:
		# Rozpoczęcie rozmowy obsługuje wyłącznie InteractRayCast w player.gd przez interact().
		return

	if event.is_action_pressed("ui_cancel") or (InputMap.has_action(&"ui_cancel_menu") and event.is_action_pressed(&"ui_cancel_menu")):
		_end_dialogue()
		get_viewport().set_input_as_handled()
		return

	var has_choices := not _current_choices.is_empty()
	if has_choices and not _is_typing:
		if event is InputEventKey and event.pressed and not event.echo:
			var picked_idx := _keycode_to_choice_index(event.physical_keycode)
			if picked_idx >= 0 and picked_idx < _current_choices.size():
				_select_choice(picked_idx)
				get_viewport().set_input_as_handled()
		return

	var advance_pressed := false
	if InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo():
		advance_pressed = true
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_E or event.physical_keycode == KEY_SPACE:
			advance_pressed = true
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		advance_pressed = true

	if advance_pressed:
		if _is_typing:
			_finish_typing()
		elif not has_choices:
			next_line()
		get_viewport().set_input_as_handled()


func _keycode_to_choice_index(keycode: int) -> int:
	if keycode >= KEY_1 and keycode <= KEY_9:
		return keycode - KEY_1
	if keycode >= KEY_KP_1 and keycode <= KEY_KP_9:
		return keycode - KEY_KP_1
	return -1


func is_prompt_active() -> bool:
	return _can_show_prompt()


func _ensure_follow_dialogue_nodes() -> void:
	if not dialogue_tree.has("follow_start_reply"):
		dialogue_tree["follow_start_reply"] = {
			"text": "Jasne, idę za Tobą! Prowadź.",
			"emotion": "happy",
			"action": "end"
		}
	if not dialogue_tree.has("follow_stop_reply"):
		dialogue_tree["follow_stop_reply"] = {
			"text": "Dobrze, poczekam tutaj na Ciebie.",
			"emotion": "neutral",
			"action": "end"
		}


func _set_prompt_visible(vis: bool) -> void:
	if _prompt_bar != null:
		_prompt_bar.visible = vis
	elif prompt_label != null:
		prompt_label.visible = vis


func _refresh_prompt_label_text() -> void:
	var npc := get_parent()
	var has_follow := (npc != null and bool(npc.get("enable_npc_follow")))
	var following_now := has_follow and bool(npc.get("is_following"))

	if _prompt_bar != null:
		if prompt_label != null and prompt_label.text != "Porozmawiaj":
			prompt_label.text = "Porozmawiaj"
		if _follow_sep_label != null:
			_follow_sep_label.visible = has_follow
		if _follow_icon_rect != null:
			_follow_icon_rect.visible = has_follow
		if _follow_prompt_label != null:
			_follow_prompt_label.visible = has_follow
			var follow_txt := "Zostań tutaj" if following_now else "Chodź za mną"
			if _follow_prompt_label.text != follow_txt:
				_follow_prompt_label.text = follow_txt
		return

	if prompt_label == null:
		return
	var desired := "[E] Porozmawiaj"
	if has_follow:
		var follow_hint := "[H] Zostań tutaj" if following_now else "[H] Chodź za mną"
		desired = "[E] Porozmawiaj  •  %s" % follow_hint
	if prompt_label.text != desired:
		prompt_label.text = desired


func _player_has_blood() -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if _player.has_method("get_blood_amount"):
		return float(_player.call("get_blood_amount")) > 0.001
	var p_model := _player.get_node_or_null("PlayerModel")
	if p_model != null:
		return float(p_model.get("blood_amount")) > 0.001
	return false


func _player_has_card(card_id: String) -> bool:
	if _player == null or not is_instance_valid(_player):
		return false
	if _player.has_method("has_collected_card"):
		return bool(_player.call("has_collected_card", card_id))
	return false


func start_dialogue() -> void:
	var has_tree := not dialogue_tree.is_empty() and dialogue_tree.has(start_node_id)
	if is_talking or (not has_tree and lines.is_empty()):
		return

	is_talking = true
	_is_object_dialogue = false
	_using_tree = has_tree
	_active_node_id = start_node_id if has_tree else ""
	_active_lines = lines
	line_index = 0
	_clear_choices_ui()

	_set_prompt_visible(false)
	if speaker_label:
		speaker_label.text = speaker_name
		speaker_label.visible = true
	if dialog_panel:
		dialog_panel.visible = true

	if _player == null:
		_player = get_tree().current_scene.find_child("Player", true, false) as Node3D

	if _using_tree and _player_has_blood() and dialogue_tree.has("blood_start"):
		_active_node_id = "blood_start"

	if _player and _player.has_method("set_dialogue_locked"):
		_player.call("set_dialogue_locked", true, _get_npc_face_position())

	# Jeśli tułów NPC stoi bokiem/tyłem do gracza, delikatnie obróć Magician w jego kierunku
	var npc := get_parent() as Node3D
	var npc_busy_sitting := npc != null and (bool(npc.get("is_sitting")) or bool(npc.get("is_walking_to_seat")))
	if npc_busy_sitting:
		_npc_turning = false
	elif npc and _player:
		var to_player := _player.global_position - npc.global_position
		to_player.y = 0.0
		if to_player.length_squared() > 0.0001:
			var desired_yaw := atan2(to_player.x, to_player.z)
			var angle_diff := absf(wrapf(desired_yaw - npc.rotation.y, -PI, PI))
			_npc_turning = rad_to_deg(angle_diff) > npc_turn_threshold_deg

	if _using_tree:
		if _active_node_id == start_node_id:
			var opening := _pick_contextual_opening(npc)
			if not opening.is_empty():
				if dialogue_tree.has("menu_glowne"):
					opening["next"] = "menu_glowne"
				_show_line_entry(opening)
			else:
				_show_tree_node(_active_node_id)
		else:
			_show_tree_node(_active_node_id)
	else:
		var fallback_opening := _pick_contextual_opening(npc)
		_show_line_entry(fallback_opening if not fallback_opening.is_empty() else {"text": _active_lines[line_index], "emotion": "neutral"})

	if not npc_busy_sitting and _anim_player and _anim_player.has_animation(_salute_anim):
		_anim_player.play(_salute_anim, 0.2)


func start_object_dialogue(custom_speaker: String, custom_lines: Array[String], caller_player: Node3D = null) -> bool:
	if is_talking or custom_lines.is_empty():
		return false

	is_talking = true
	_is_object_dialogue = true
	_using_tree = false
	_npc_turning = false
	_active_lines = custom_lines
	line_index = 0
	_clear_choices_ui()

	_set_prompt_visible(false)
	if speaker_label:
		speaker_label.text = custom_speaker
		speaker_label.visible = (custom_speaker != "")
	if dialog_panel:
		dialog_panel.visible = true

	if caller_player != null:
		_player = caller_player
	elif _player == null:
		_player = get_tree().current_scene.find_child("Player", true, false) as Node3D

	if _player and _player.has_method("set_dialogue_locked"):
		_player.call("set_dialogue_locked", true)

	_show_line_entry({"text": _active_lines[line_index], "emotion": "neutral"})
	return true


func _pick_contextual_opening(npc: Node3D) -> Dictionary:
	var cat := ""
	var pool: Array[String] = []
	var emotion := "neutral"

	var pos := npc.global_position if npc != null else global_position
	var on_ground := pos.y < 2.8
	var in_bathroom := npc != null and bool(npc.get("_in_bathroom_towel_mode"))
	if not in_bathroom:
		in_bathroom = on_ground and pos.x >= 3.20 and pos.x <= 8.45 and pos.z >= -9.55 and pos.z <= -3.65

	if in_bathroom and not bathroom_lines.is_empty():
		cat = "bathroom"
		pool = bathroom_lines
		emotion = "surprised"
	elif npc != null and bool(npc.get("is_sitting")) and not sitting_lines.is_empty():
		cat = "sitting"
		pool = sitting_lines
		emotion = "happy"
	elif on_ground and pos.x <= -1.70 and pos.z <= -6.20 and not kitchen_lines.is_empty():
		cat = "kitchen"
		pool = kitchen_lines
		emotion = "happy"
	elif on_ground and pos.x <= -3.20 and pos.z >= -3.60 and pos.z <= 5.50 and not salon_lines.is_empty():
		cat = "salon"
		pool = salon_lines
		emotion = "neutral"
	else:
		var scene_root := get_tree().current_scene if get_tree() else null
		var lighting := scene_root.find_child("LightingController", true, false) if scene_root else null
		var is_day := bool(lighting.call("is_daytime")) if (lighting != null and lighting.has_method("is_daytime")) else false
		if is_day and not day_lines.is_empty():
			cat = "day"
			pool = day_lines
			emotion = "happy"
		elif not is_day and not night_lines.is_empty():
			cat = "night"
			pool = night_lines
			emotion = "neutral"

	if pool.is_empty():
		return {}

	var last_line := str(_last_context_line.get(cat, ""))
	var candidates: Array[String] = []
	for line in pool:
		if line != last_line or pool.size() == 1:
			candidates.append(line)
	if candidates.is_empty():
		candidates = pool
	var picked := candidates[randi() % candidates.size()]
	_last_context_line[cat] = picked
	return {"text": picked, "emotion": emotion}


func _show_tree_node(node_id: String) -> void:
	if not dialogue_tree.has(node_id):
		_end_dialogue()
		return
	_active_node_id = node_id
	var entry: Dictionary = dialogue_tree[node_id] as Dictionary
	_show_line_entry(entry)


func _show_line_entry(entry: Dictionary) -> void:
	_clear_choices_ui()
	var raw_line: String = str(entry.get("text", ""))
	_current_line = _plain_text_with_icon_placeholders(raw_line)
	_current_emotion = str(entry.get("emotion", "neutral")).strip_edges().to_lower()
	_current_next_id = str(entry.get("next", ""))
	_current_action = str(entry.get("action", "")).strip_edges().to_lower()
	var raw_choices: Variant = entry.get("choices", [])
	_current_choices = (raw_choices as Array).duplicate() if raw_choices is Array else []
	if _using_tree and not _is_object_dialogue and _active_node_id == "menu_glowne":
		if _player_has_card("queen_of_spades"):
			var card_choice := {"text": "Znalazłem tę kartę na biurku.", "next": "queen_card_1"}
			var insert_idx := maxi(_current_choices.size() - 1, 0)
			_current_choices.insert(insert_idx, card_choice)
		var npc_follow := get_parent()
		if npc_follow != null and bool(npc_follow.get("enable_npc_follow")):
			var following_now := bool(npc_follow.get("is_following"))
			var follow_choice: Dictionary = (
				{"text": "Zostań tutaj na chwilę.", "action": "stop_follow", "next": "follow_stop_reply"}
				if following_now
				else {"text": "Chodź za mną.", "action": "start_follow", "next": "follow_start_reply"}
			)
			var follow_insert_idx := maxi(_current_choices.size() - 1, 0)
			_current_choices.insert(follow_insert_idx, follow_choice)

	_typing_progress = 0.0
	_last_visible_chars = 0
	_spoken_char_count = 0
	_is_typing = true
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	if dialog_text:
		_render_dialog_text(raw_line)
		dialog_text.visible_characters = 0
	if continue_indicator:
		continue_indicator.visible = false
	if _current_line.is_empty():
		_finish_typing()


func _finish_typing() -> void:
	_is_typing = false
	_last_visible_chars = _current_line.length()
	if typewriter_player and typewriter_player.playing:
		typewriter_player.stop()
	if dialog_text:
		dialog_text.visible_characters = -1
	if not _current_choices.is_empty():
		if continue_indicator:
			continue_indicator.visible = false
		_populate_choices_ui()
	elif continue_indicator:
		continue_indicator.visible = true


func _ensure_continue_indicator_icon() -> void:
	if continue_indicator == null:
		return
	var icon_rect := continue_indicator.get_node_or_null("ContinueKeyIcon") as TextureRect
	if icon_rect != null and icon_rect.texture == null:
		var interact_tex := ControllerIconTexture.new()
		interact_tex.path = "interact"
		icon_rect.texture = interact_tex


func _populate_choices_ui() -> void:
	if choices_container == null:
		return
	_free_choice_buttons()

	for i in range(_current_choices.size()):
		var choice_item: Variant = _current_choices[i]
		var label_text: String = str(choice_item.get("text", "...")) if choice_item is Dictionary else str(choice_item)
		var btn: Button = _create_choice_button()
		var choice_icon: Texture2D = _make_choice_key_icon(i + 1)
		if choice_icon != null:
			btn.text = label_text
			btn.icon = choice_icon
			btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			btn.expand_icon = false
			btn.add_theme_constant_override("icon_max_width", 26)
			btn.add_theme_constant_override("h_separation", 10)
		else:
			btn.icon = null
			btn.text = "[%d] %s" % [i + 1, label_text]
		btn.visible = true
		btn.pressed.connect(_select_choice.bind(i))
		choices_container.add_child(btn)

	choices_container.visible = true
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)


func _make_choice_key_icon(choice_number: int) -> Texture2D:
	if choice_number < 1 or choice_number > 9:
		return null
	var icon_tex := ControllerIconTexture.new()
	icon_tex.path = "key/%d" % choice_number
	return icon_tex


func _create_choice_button() -> Button:
	if _choice_template_btn != null:
		return _choice_template_btn.duplicate() as Button
	var btn := Button.new()
	btn.focus_mode = Control.FOCUS_NONE
	btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	btn.add_theme_font_size_override("font_size", 17)
	btn.add_theme_constant_override("icon_max_width", 26)
	btn.add_theme_constant_override("h_separation", 10)
	return btn


func _free_choice_buttons() -> void:
	if choices_container == null:
		return
	for child in choices_container.get_children():
		if child != _choice_template_btn:
			choices_container.remove_child(child)
			child.queue_free()


func _clear_choices_ui() -> void:
	_current_choices.clear()
	if choices_container == null:
		return
	choices_container.visible = false
	_free_choice_buttons()


func _select_choice(idx: int) -> void:
	if not is_talking or idx < 0 or idx >= _current_choices.size():
		return
	var choice_item: Variant = _current_choices[idx]
	var next_id := ""
	var action := ""
	if choice_item is Dictionary:
		next_id = str(choice_item.get("next", ""))
		action = str(choice_item.get("action", "")).strip_edges().to_lower()
	_clear_choices_ui()
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

	if action == "start_follow" or action == "stop_follow":
		var npc_node := get_parent()
		if npc_node != null and npc_node.has_method("set_following"):
			npc_node.call("set_following", action == "start_follow", false)
		if _using_tree and next_id != "" and dialogue_tree.has(next_id):
			_show_tree_node(next_id)
		else:
			_end_dialogue()
		return

	if action == "end":
		_end_dialogue()
	elif _using_tree and next_id != "":
		_show_tree_node(next_id)
	else:
		_end_dialogue()


func next_line() -> void:
	if _using_tree:
		if _current_action == "end" or _current_next_id == "":
			_end_dialogue()
		else:
			_show_tree_node(_current_next_id)
		return

	line_index += 1
	if line_index >= _active_lines.size():
		_end_dialogue()
	else:
		_show_line_entry({"text": _active_lines[line_index], "emotion": "neutral"})


func _end_dialogue() -> void:
	is_talking = false
	_is_object_dialogue = false
	_using_tree = false
	_is_typing = false
	_npc_turning = false
	_current_emotion = "neutral"
	_current_next_id = ""
	_current_action = ""
	_active_node_id = ""
	_active_lines = lines
	line_index = 0
	_clear_choices_ui()
	if typewriter_player and typewriter_player.playing:
		typewriter_player.stop()
	if dialog_panel:
		dialog_panel.visible = false
	if speaker_label:
		speaker_label.visible = true
	if continue_indicator:
		continue_indicator.visible = false
	_set_prompt_visible(false)
	if _player and is_instance_valid(_player) and _player.has_method("set_dialogue_locked"):
		_player.call("set_dialogue_locked", false)
	_reset_mouth_to_closed_rest()
	var npc := get_parent()
	if npc != null and bool(npc.get("is_sitting")) and not bool(npc.get("_is_sit_transitioning")):
		if _anim_player and _anim_player.has_animation(&"sit/sitting_idle") and _anim_player.current_animation != &"sit/sitting_idle":
			_anim_player.speed_scale = 1.0
			_anim_player.play(&"sit/sitting_idle", 0.2)
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	var can_show_after := _can_show_prompt()
	if can_show_after:
		_refresh_prompt_label_text()
	_set_prompt_visible(can_show_after)


func _get_npc_face_position() -> Vector3:
	var npc := get_parent() as Node3D
	if npc == null:
		return Vector3(0.0, 1.53, 0.0)
	var skel := npc.get_node_or_null("GeneralSkeleton") as Skeleton3D
	if skel:
		var head_idx := skel.find_bone("Head")
		if head_idx >= 0:
			return skel.to_global(skel.get_bone_global_pose(head_idx).origin) + Vector3(0.0, 0.04, 0.0)
	return npc.global_position + Vector3(0.0, 1.53, 0.0)


func _on_animation_finished(anim_name: StringName) -> void:
	var npc := get_parent()
	if npc != null and (bool(npc.get("is_sitting")) or bool(npc.get("is_walking_to_seat"))):
		return
	if anim_name == _salute_anim and _anim_player and _idle_anim != &"" and _anim_player.has_animation(_idle_anim):
		_anim_player.play(_idle_anim, 0.2)


func _setup_typewriter_audio() -> void:
	if typewriter_player == null:
		typewriter_player = get_node_or_null("../../UI/TypewriterAudio") as AudioStreamPlayer
	if typewriter_player == null:
		typewriter_player = get_node_or_null("TypewriterAudio") as AudioStreamPlayer
	if typewriter_player == null:
		typewriter_player = AudioStreamPlayer.new()
		typewriter_player.name = "TypewriterAudio"
		add_child(typewriter_player)
	if typewriter_sound == null:
		typewriter_sound = _create_typewriter_blip_stream()
	typewriter_player.bus = &"SFX"
	typewriter_player.stream = typewriter_sound
	typewriter_player.volume_db = typewriter_volume_db


## Znaczniki klawiszy w tekście dialogu zamieniane na ikonki z pluginu Controller Icons.
const _INLINE_KEY_ICONS: Dictionary = {
	"[T]": "key/t",
	"[R]": "key/r",
}
const _ICON_PLACEHOLDER_CHAR: String = "#"
const _INLINE_ICON_SIZE: int = 22


## Dzieli linię na segmenty: {"text": ...} albo {"icon": "key/t"}.
func _split_inline_icon_segments(raw: String) -> Array:
	var segments: Array = []
	var buf: String = ""
	var i: int = 0
	while i < raw.length():
		var matched: String = ""
		if raw[i] == "[":
			for token in _INLINE_KEY_ICONS.keys():
				var tok: String = String(token)
				if raw.substr(i, tok.length()).to_upper() == tok:
					matched = tok
					break
		if matched != "":
			if buf != "":
				segments.append({"text": buf})
				buf = ""
			segments.append({"icon": String(_INLINE_KEY_ICONS[matched])})
			i += matched.length()
		else:
			buf += raw[i]
			i += 1
	if buf != "":
		segments.append({"text": buf})
	return segments


## Tekst do liczenia znaków maszyny do pisania: każda ikonka liczy się jako 1 znak (jak obraz w RichTextLabel).
func _plain_text_with_icon_placeholders(raw: String) -> String:
	var out: String = ""
	for seg in _split_inline_icon_segments(raw):
		var d := seg as Dictionary
		if d.has("icon"):
			out += _ICON_PLACEHOLDER_CHAR
		else:
			out += String(d["text"])
	return out


func _render_dialog_text(raw: String) -> void:
	if dialog_text == null:
		return
	dialog_text.clear()
	for seg in _split_inline_icon_segments(raw):
		var d := seg as Dictionary
		if d.has("icon"):
			var icon_tex := ControllerIconTexture.new()
			icon_tex.path = String(d["icon"])
			dialog_text.add_image(icon_tex, _INLINE_ICON_SIZE, _INLINE_ICON_SIZE)
		else:
			# add_text wstawia tekst dosłownie (bez parsowania BBCode), więc nawiasy w kwestiach są bezpieczne
			dialog_text.add_text(String(d["text"]))


func _is_speakable_char(ch: String) -> bool:
	return not (ch in " \t\n\r.,!?;:…-–—\"'()[]{}«»„”/\\*#@")


func _play_typewriter_blip() -> void:
	if typewriter_player == null or typewriter_sound == null or not _is_typing:
		return
	typewriter_player.volume_db = typewriter_volume_db
	typewriter_player.pitch_scale = randf_range(typewriter_pitch_min, typewriter_pitch_max)
	typewriter_player.play()


func _create_typewriter_blip_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.030
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)

	var attack_samples := maxi(int(sample_rate * 0.002), 1)
	var release_samples := maxi(int(sample_rate * 0.004), 1)
	var freq := 560.0

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(sample_count)
		var env := exp(-norm_t * 6.5)
		if i < attack_samples:
			env *= float(i) / float(attack_samples)
		elif i > sample_count - release_samples:
			env *= float(sample_count - i) / float(release_samples)
		var wave := sin(TAU * freq * t)
		var sample := clampf(wave * env * 0.85, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(sample * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav


func _setup_face_blend_shapes() -> void:
	if face_mesh == null:
		face_mesh = get_parent().get_node_or_null("GeneralSkeleton/Face") as MeshInstance3D
	_blend_indices.clear()
	_typing_mouth_weights.clear()
	_face_expr_weights.clear()
	_blink_timer = randf_range(blink_interval_min, blink_interval_max)
	if face_mesh == null:
		return
	var shape_names: Array[String] = [
		"Fcl_EYE_Close", "Fcl_MTH_Close", "Fcl_HA_Hide"
	]
	for v in _VOWEL_SHAPES:
		shape_names.append(v)
	for tm in _TYPING_MOUTH_SHAPES:
		shape_names.append(tm)
		_typing_mouth_weights[tm] = 0.0
	for extra_m in _EXTRA_MOUTH_SHAPES:
		shape_names.append(extra_m)
	for all_e in _ALL_EMOTION_SHAPES:
		shape_names.append(all_e)
	for expr in _FACE_EXPR_SHAPES:
		shape_names.append(expr)
		_face_expr_weights[expr] = 0.0
	for sname in shape_names:
		var idx := face_mesh.find_blend_shape_by_name(sname)
		if idx >= 0:
			_blend_indices[sname] = idx
			face_mesh.set_blend_shape_value(idx, 0.0)
	_reset_mouth_to_closed_rest()


func _reset_mouth_to_closed_rest() -> void:
	for i in range(_vowel_weights.size()):
		_vowel_weights[i] = 0.0
	for tm in _TYPING_MOUTH_SHAPES:
		_typing_mouth_weights[tm] = 0.0
	if face_mesh == null or _blend_indices.is_empty():
		return
	for vname in _VOWEL_SHAPES:
		if _blend_indices.has(vname):
			face_mesh.set_blend_shape_value(_blend_indices[vname], 0.0)
	for tm in _TYPING_MOUTH_SHAPES:
		if _blend_indices.has(tm):
			face_mesh.set_blend_shape_value(_blend_indices[tm], 0.0)
	for extra_m in _EXTRA_MOUTH_SHAPES:
		if _blend_indices.has(extra_m):
			face_mesh.set_blend_shape_value(_blend_indices[extra_m], 0.0)
	for all_e in _ALL_EMOTION_SHAPES:
		if _blend_indices.has(all_e):
			face_mesh.set_blend_shape_value(_blend_indices[all_e], 0.0)
	if _blend_indices.has("Fcl_MTH_Close"):
		face_mesh.set_blend_shape_value(_blend_indices["Fcl_MTH_Close"], rest_mouth_close_weight)
	if _blend_indices.has("Fcl_HA_Hide"):
		face_mesh.set_blend_shape_value(_blend_indices["Fcl_HA_Hide"], 1.0 if hide_teeth_when_closed else 0.0)


func _select_vowel_for_char(ch: String) -> void:
	var lower := ch.to_lower()
	if lower in ["a", "ą"]:
		_active_vowel_idx = 0
	elif lower in ["i", "y"]:
		_active_vowel_idx = 1
	elif lower in ["o", "ó"]:
		_active_vowel_idx = 2
	elif lower in ["e", "ę"]:
		_active_vowel_idx = 3
	elif lower == "u":
		_active_vowel_idx = 4


func _update_face_animation(delta: float) -> void:
	if face_mesh == null or _blend_indices.is_empty():
		return

	var npc_talking := is_talking and not _is_object_dialogue
	var npc_typing := npc_talking and _is_typing
	var expr_preset: Dictionary = _EMOTION_PERSISTENT_PRESETS.get(_current_emotion, {}) if npc_talking else {}
	var typing_mouth_preset: Dictionary = _EMOTION_TYPING_MOUTH_PRESETS.get(_current_emotion, {}) if npc_typing else {}
	var expr_t := clampf(emotion_lerp_speed * delta, 0.0, 1.0)
	var mouth_t := clampf(lip_sync_speed * delta, 0.0, 1.0)
	var intensity := clampf(emotion_intensity, 0.0, 1.5)

	# Najpierw aktualizuj mrugnięcie, żeby nie kolidowało z Fcl_EYE_Surprised / Fcl_EYE_Joy
	var blink_w := 0.0
	if _blink_elapsed >= 0.0:
		_blink_elapsed += delta
		var half := maxf(blink_duration * 0.5, 0.02)
		if _blink_elapsed < half:
			blink_w = _blink_elapsed / half
		elif _blink_elapsed < blink_duration:
			blink_w = 1.0 - (_blink_elapsed - half) / half
		else:
			_blink_elapsed = -1.0
			_blink_timer = randf_range(blink_interval_min, maxf(blink_interval_max, blink_interval_min + 0.1))
	else:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_elapsed = 0.0

	# Brwi i delikatne oczy emocji utrzymują się płynnie przez całą kwestię (bez Fcl_ALL_Joy i bez otwierania ust)
	for expr in _FACE_EXPR_SHAPES:
		if not _blend_indices.has(expr):
			continue
		var target_expr := float(expr_preset.get(expr, 0.0)) * intensity
		var cur_expr := lerpf(float(_face_expr_weights.get(expr, 0.0)), target_expr, expr_t)
		if target_expr == 0.0 and cur_expr < 0.01:
			cur_expr = 0.0
		_face_expr_weights[expr] = cur_expr
		var applied := cur_expr
		if expr == "Fcl_EYE_Surprised" or expr == "Fcl_EYE_Spread":
			applied *= (1.0 - blink_w)
		face_mesh.set_blend_shape_value(_blend_indices[expr], applied)

	# Wyzeruj złożone Fcl_ALL_*, żeby nie dokładały dodatkowego mrużenia powiek ani odsłaniania zębów
	for all_e in _ALL_EMOTION_SHAPES:
		if _blend_indices.has(all_e):
			face_mesh.set_blend_shape_value(_blend_indices[all_e], 0.0)

	# Uśmiech / emocja samych ust (np. Fcl_MTH_Fun) wyłącznie podczas pisania liter; w spoczynku twarde 0.0
	var any_mouth_open := false
	for tm in _TYPING_MOUTH_SHAPES:
		if not _blend_indices.has(tm):
			continue
		var cur_tm := 0.0
		if npc_talking:
			var target_tm := float(typing_mouth_preset.get(tm, 0.0)) * intensity
			cur_tm = lerpf(float(_typing_mouth_weights.get(tm, 0.0)), target_tm, mouth_t)
			if not npc_typing and cur_tm < 0.01:
				cur_tm = 0.0
		_typing_mouth_weights[tm] = cur_tm
		if cur_tm >= 0.01:
			any_mouth_open = true
		face_mesh.set_blend_shape_value(_blend_indices[tm], cur_tm)

	# Lip-sync wyłącznie podczas aktywnego wpisywania tekstu (_is_typing)
	if npc_typing:
		_vowel_step_timer += delta
		if _vowel_step_timer >= vowel_step_interval:
			_vowel_step_timer = 0.0
			_lip_cycle_pos = (_lip_cycle_pos + 1) % _LIP_CYCLE_ORDER.size()
			var current_ch := ""
			if _last_visible_chars > 0 and _last_visible_chars <= _current_line.length():
				current_ch = _current_line.substr(_last_visible_chars - 1, 1).to_lower()
			if current_ch not in ["a", "ą", "e", "ę", "i", "y", "o", "ó", "u"]:
				_active_vowel_idx = _LIP_CYCLE_ORDER[_lip_cycle_pos]
	else:
		_vowel_step_timer = 0.0

	for i in range(_VOWEL_SHAPES.size()):
		var vname := _VOWEL_SHAPES[i]
		if not _blend_indices.has(vname):
			continue
		if not npc_talking:
			_vowel_weights[i] = 0.0
		else:
			var target_w := 0.0
			if npc_typing and i == _active_vowel_idx:
				var pulse := 0.72 + 0.28 * sin(_typing_progress * 1.15)
				target_w = mouth_open_weight * pulse
			_vowel_weights[i] = lerpf(_vowel_weights[i], target_w, mouth_t)
			if not npc_typing and _vowel_weights[i] < 0.01:
				_vowel_weights[i] = 0.0
		if _vowel_weights[i] >= 0.01:
			any_mouth_open = true
		face_mesh.set_blend_shape_value(_blend_indices[vname], _vowel_weights[i])

	# Poza wpisywaniem liter i w spoczynku pozostałe Fcl_MTH_* są twardo ustawiane na 0.0,
	# a po domknięciu ust włączane są delikatne Fcl_MTH_Close + Fcl_HA_Hide (ukrycie szczeliny zębów).
	for extra_m in _EXTRA_MOUTH_SHAPES:
		if _blend_indices.has(extra_m):
			face_mesh.set_blend_shape_value(_blend_indices[extra_m], 0.0)

	var mouth_closed := (not npc_typing) and (not any_mouth_open)
	if _blend_indices.has("Fcl_MTH_Close"):
		face_mesh.set_blend_shape_value(_blend_indices["Fcl_MTH_Close"], rest_mouth_close_weight if mouth_closed else 0.0)
	if _blend_indices.has("Fcl_HA_Hide"):
		face_mesh.set_blend_shape_value(_blend_indices["Fcl_HA_Hide"], 1.0 if (hide_teeth_when_closed and mouth_closed) else 0.0)

	if _blend_indices.has("Fcl_EYE_Close"):
		var eye_closure := maxf(float(_face_expr_weights.get("Fcl_EYE_Joy", 0.0)), float(_face_expr_weights.get("Fcl_EYE_Fun", 0.0)))
		var total_close := clampf(blink_w * (1.0 - eye_closure * 0.45), 0.0, 1.0)
		face_mesh.set_blend_shape_value(_blend_indices["Fcl_EYE_Close"], total_close)
