extends CharacterBody3D

const _LighterScene: PackedScene = preload("res://models/props/a_lighter.glb")
const _LighterArmModifierScript = preload("res://scripts/lighter_arm_modifier_3d.gd")

@export_group("Ruch")
@export var speed: float = 2.2
@export var run_speed: float = 4.2
@export var walk_anim_base_speed: float = 2.0
@export var run_anim_base_speed: float = 4.2
@export var acceleration: float = 12.0

@onready var collision_shape: CollisionShape3D = $CollisionShape3D

@export_group("Kamera")
@export var mouse_sensitivity: float = 0.0025
@export var min_pitch_deg: float = -80.0
@export var max_pitch_deg: float = 85.0
@export var min_zoom: float = 1.2
@export var max_zoom: float = 5.0
@export var zoom_step: float = 0.3
@export var zoom_smooth: float = 12.0
@export var dialogue_camera_turn_speed: float = 7.0
@export var run_camera_forward_offset: float = 0.06
@export var zoom_fov: float = 38.0
@export var fov_zoom_smooth: float = 12.0
@export var zoom_mouse_sensitivity_scale: float = 0.5
## Warstwa widoczności dla Face/Hair ukryta wyłącznie przed kamerą FPP (widoczna w lustrze i TPP).
@export var head_layer_mask: int = 4

@export_group("Head Bobbing")
@export var run_bob_frequency: float = 11.0
@export var run_bob_amplitude_y: float = 0.045
@export var run_bob_amplitude_x: float = 0.02
@export var walk_bob_frequency: float = 6.5
@export var walk_bob_amplitude_y: float = 0.014
@export var walk_bob_amplitude_x: float = 0.007
@export var bob_return_smooth: float = 10.0

@export_group("Dźwięk kroków")
@export var wood_step_stream: AudioStream
@export var carpet_step_stream: AudioStream
@export var tile_step_stream: AudioStream
@export var metal_step_stream: AudioStream
@export var wood_volume_db: float = -12.0
@export var carpet_volume_db: float = -16.0
@export var tile_volume_db: float = -12.0
@export var metal_volume_db: float = -11.0
@export var step_pitch_min: float = 0.90
@export var step_pitch_max: float = 1.10
@export var sit_sound: AudioStream
@export var stand_sound: AudioStream
@export var seat_audio_volume_db: float = -12.0

@export_group("Animacje i test")
@export var default_idle_anim: String = "idle/mixamo_com"
@export var action_idle_anim: String = "idle_2/mixamo_com"
@export var action_to_idle_anim: String = "action_to_idle/mixamo_com"
@export var run_anim_name: String = "run/mixamo_com"
@export var death_anims: Array[String] = [
	"dying/mixamo_com",
	"falling_back_death/mixamo_com"
]
@export var idle_variants: Array[String] = [
	"breathing_idle/mixamo_com",
	"idle/mixamo_com",
	"idle_1/mixamo_com",
	"idle_2/mixamo_com"
]

@export_group("Śmierć i Respawn")
@export var death_camera_distance: float = 2.6
@export var death_camera_height: float = 1.25
@export var death_camera_margin: float = 0.3
@export var sync_death_anim_duration: bool = true
@export var max_death_anim_speed_scale: float = 1.7
@export var ragdoll_start_delay: float = 1.5
@export var death_fade_out_delay: float = 4.5
@export var long_death_ragdoll_hold_duration: float = 1.8
@export var death_anim_start_offset: float = 0.6
@export_range(0.0, 1.0, 0.05) var death_desaturation_strength: float = 1.0
@export var death_fade_out_duration: float = 1.0
@export var death_fade_in_duration: float = 0.8
@export var death_sound_stream: AudioStream
@export var death_audio_fade_db: float = -60.0
@export_node_path("AudioStreamPlayer") var room_ambient_player_path: NodePath
@export_range(0.0, 1.0, 0.05) var death_blood_amount: float = 0.68
@export var blood_test_key: Key = KEY_B
@export var shower_blood_wash_rate: float = 0.16

@export_group("Zapalniczka")
@export var lighter_key: Key = KEY_Q
@export var lighter_light_color: Color = Color(1.0, 0.62, 0.25, 1.0)
@export var lighter_energy: float = 2.2
@export var lighter_omni_range: float = 6.8
@export var lighter_flick_sound: AudioStream
@export var lighter_audio_volume_db: float = -12.0

@export_group("Lighter Setup")
@export var lighter_hand_target_offset: Vector3 = Vector3(0.18, 0.0, -0.32)
@export var lighter_crouch_target_offset: Vector3 = Vector3(0.0, 0.08, 0.08)
@export var lighter_elbow_pole_standing: Vector3 = Vector3(0.45, -0.85, 0.30)
@export var lighter_elbow_pole_crouch: Vector3 = Vector3(0.65, -0.55, 0.45)
@export var elbow_test_key: Key = KEY_P
@export var lighter_offset: Vector3 = Vector3(0.02, 0.07, 0.02)
@export var lighter_rotation: Vector3 = Vector3(90.0, 30.0, -60.0)
@export var lighter_scale: float = 0.012
@export var flame_offset: Vector3 = Vector3(0.0, 0.038, -0.01)
@export_range(0.0, 1.0, 0.05) var hand_lock_weight: float = 1.0
@export_range(0.0, 45.0, 1.0) var hand_max_tilt_deg: float = 10.0

@export_group("Kałuża krwi przy śmierci")
@export var blood_puddle_texture: Texture2D
@export var blood_puddle_start_size: float = 0.15
@export var blood_puddle_end_size: float = 1.1
@export var blood_puddle_grow_duration: float = 2.2
@export var blood_puddle_y: float = 0.01
@export var blood_puddle_depth: float = 0.25

@export_group("Intro budzenia")
@export var play_wake_intro: bool = true
@export var wake_sleep_anim_name: String = "sleeping_idle/mixamo_com"
@export var wake_intro_duration: float = 3.5
@export var wake_fade_out_duration: float = 0.65
@export var wake_fade_in_duration: float = 0.85
@export var wake_auto_align_to_bed: bool = true
@export var wake_bed_surface_pos: Vector3 = Vector3(-2.22, 0.48, 2.38)
@export var wake_bed_pillow_offset_z: float = 0.56
@export var wake_bed_yaw_deg: float = 0.0
@export var wake_camera_base_pos: Vector3 = Vector3(3.75, 1.56, -0.88)
@export var wake_camera_orbit_amp: Vector3 = Vector3(0.08, 0.035, 0.08)
@export var wake_camera_orbit_speed: float = 0.55
@export var wake_stand_beside_bed: bool = true
@export var wake_beside_bed_pos: Vector3 = Vector3(-1.05, 0.0, 2.25)
@export var wake_beside_bed_yaw_deg: float = -18.0

@export var crouch_speed_multiplier: float = 0.55
@export var standing_height: float = 1.75
@export var crouch_height: float = 1.15
@export var standing_head_y: float = 1.55
@export var crouch_head_y: float = 0.98
@export var sit_head_offset_y: float = 0.14
## Przesunięcie Z węzła Head względem kości Head podczas siedzenia (-Z = do stołu, +Z = do oparcia).
@export var sit_head_offset_z: float = -0.08
@export var sit_max_yaw_deg: float = 75.0
@export var sit_min_pitch_center_deg: float = -75.0
@export var sit_min_pitch_side_deg: float = -55.0

var is_crouching: bool = false
var is_sitting: bool = false
var is_sit_transitioning: bool = false
var _is_sit_exiting: bool = false
var _track_sit_head_bone: bool = false
var _sit_head_blend: float = 0.0
var _sit_head_start_pos: Vector3 = Vector3.ZERO
var _saved_pos_before_sit: Vector3 = Vector3.ZERO
var _current_seat: Node = null
var _current_seat_point: Node3D = null
var _sit_yaw_tween: Tween
var _seat_audio: AudioStreamPlayer3D

enum CameraMode { FPP, TPP, ORBIT }

@onready var head: Node3D = $Head
@onready var eye_target: Node3D = get_node_or_null("EyeTarget") as Node3D
@onready var fpp_camera: Camera3D = $Head/Camera3D
@onready var spring_arm: SpringArm3D = $Head/SpringArm3D
@onready var tpp_camera: Camera3D = $Head/SpringArm3D/TPPCamera
@onready var death_camera: Camera3D = get_node_or_null("DeathCamera3D") as Camera3D
@onready var wake_camera: Camera3D = get_node_or_null("WakeCamera3D") as Camera3D
@onready var death_audio_player: AudioStreamPlayer = get_node_or_null("DeathAudioPlayer") as AudioStreamPlayer
@onready var desaturate_rect: ColorRect = get_node_or_null("DeathHUD/DesaturateRect") as ColorRect
@onready var fade_overlay: ColorRect = get_node_or_null("DeathHUD/FadeOverlay") as ColorRect
@onready var face_mesh: MeshInstance3D = $PlayerModel/GeneralSkeleton/Face
@onready var body_mesh: MeshInstance3D = get_node_or_null("PlayerModel/GeneralSkeleton/Body") as MeshInstance3D
@onready var hair_mesh: MeshInstance3D = $PlayerModel/GeneralSkeleton/Hair
@onready var hair_shadow_proxy: MeshInstance3D = get_node_or_null("PlayerModel/GeneralSkeleton/HairShadowProxy") as MeshInstance3D
@onready var face_shadow_proxy: MeshInstance3D = get_node_or_null("PlayerModel/GeneralSkeleton/FaceShadowProxy") as MeshInstance3D
@onready var player_model: Node = get_node_or_null("PlayerModel")
@onready var spring_bone_sim: SpringBoneSimulator3D = $PlayerModel/GeneralSkeleton/SpringBoneSimulator3D
@onready var bust_spring_bone_sim: SpringBoneSimulator3D = $PlayerModel/GeneralSkeleton/BustSpringBoneSimulator3D
@onready var skeleton: Skeleton3D = get_node_or_null("PlayerModel/GeneralSkeleton") as Skeleton3D
@onready var foot_align_modifier: SkeletonModifier3D = get_node_or_null("PlayerModel/GeneralSkeleton/FootAlignModifier3D") as SkeletonModifier3D
@onready var anim_player: AnimationPlayer = $PlayerModel/AnimationPlayer
@onready var standing_collision: CollisionShape3D = get_node_or_null("CollisionShape3D") as CollisionShape3D
@onready var physical_bone_simulator: PhysicalBoneSimulator3D = get_node_or_null("PlayerModel/GeneralSkeleton/PhysicalBoneSimulator3D") as PhysicalBoneSimulator3D
@onready var hips_phys_bone: PhysicalBone3D = get_node_or_null("PlayerModel/GeneralSkeleton/PhysicalBoneSimulator3D/PhysicalBone_Hips") as PhysicalBone3D
@onready var head_phys_bone: PhysicalBone3D = get_node_or_null("PlayerModel/GeneralSkeleton/PhysicalBoneSimulator3D/PhysicalBone_Head") as PhysicalBone3D
@onready var footstep_audio: AudioStreamPlayer3D = get_node_or_null("FootstepAudio") as AudioStreamPlayer3D
@onready var surface_raycast: RayCast3D = get_node_or_null("SurfaceRayCast") as RayCast3D
@onready var foot_ray_left: RayCast3D = get_node_or_null("FootRayLeft") as RayCast3D
@onready var foot_ray_right: RayCast3D = get_node_or_null("FootRayRight") as RayCast3D
@onready var anim_test_label: Label = get_node_or_null("AnimTestHUD/AnimTestLabel") as Label
@onready var foot_status_row: Control = get_node_or_null("AnimTestHUD/FootStatusRow") as Control
@onready var foot_status_label: Label = get_node_or_null("AnimTestHUD/FootStatusRow/FootStatusLabel") as Label
@onready var debug_angle_hud: CanvasLayer = get_node_or_null("DebugHUD") as CanvasLayer
@onready var camera_angle_label: Label = get_node_or_null("DebugHUD/CameraAngleLabel") as Label
@onready var interact_ray: RayCast3D = get_node_or_null("Head/Camera3D/InteractRayCast") as RayCast3D
@onready var crosshair_dot: Control = get_node_or_null("InteractHUD/CrosshairDot") as Control
@onready var interact_prompt_box: Control = get_node_or_null("InteractHUD/InteractPromptBox") as Control
@onready var interact_prompt_label: Label = get_node_or_null("InteractHUD/InteractPromptBox/InteractPromptLabel") as Label
@onready var blood_puddle_decal: Decal = get_node_or_null("BloodPuddleDecal") as Decal

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _left_foot_idx: int = -1
var _right_foot_idx: int = -1
var _left_toes_idx: int = -1
var _right_toes_idx: int = -1
var _foot_test_mode: int = 0
var _talk_area: Node
var _current_interactable: Node
var _idle_anim: StringName = &""
var _default_idle_anim: StringName = &""
var _action_idle_anim: StringName = &""
var _action_to_idle_anim: StringName = &""
var _walk_anim: StringName = &""
var _run_anim: StringName = &""
var _salute_anim: StringName = &""
var _wake_sleep_anim: StringName = &""
var _death_anims: Array[StringName] = []
var _active_death_anim: StringName = &""
var _idle_idx: int = 1
var _is_saluting: bool = false
var _is_transitioning_to_idle: bool = false
var _is_ragdolling: bool = false
var _action_idle_hold_timer: float = 0.0
var _camera_mode: CameraMode = CameraMode.FPP
var _target_zoom: float = 2.5
var _fpp_camera_base_pos: Vector3 = Vector3(0.0, 0.04, -0.11)
var _head_base_pos: Vector3 = Vector3(0.0, 1.5, -0.14)
var _head_bone_idx: int = -1
var _hips_bone_idx: int = -1
var _bob_phase: float = PI * 0.65
var _bob_offset: Vector3 = Vector3.ZERO
var _target_bob_offset: Vector3 = Vector3.ZERO
var _run_cam_z_offset: float = 0.0
var _target_run_cam_z: float = 0.0
var dialogue_locked: bool = false
var ui_locked: bool = false
var is_dead: bool = false
var _death_audio_base_volume_db: float = 0.0
var _room_ambient_player: AudioStreamPlayer
var _resume_ambient_on_respawn: bool = false
var _waiting_anim_finish_ragdoll: bool = false
var _eye_close_blend_idx: int = -1
var _manual_blood_amount: float = 0.0
var _is_sleeping_transition: bool = false
var _sleep_seq_tween: Tween
var _blood_puddle_tween: Tween
var _lighter_on: bool = false
var _lighter_rig: Node3D
var _lighter_model: Node3D
var _lighter_mesh: Node3D
var _lighter_target: Node3D
var _lighter_arm_mod: SkeletonModifier3D
var _lighter_flame: GPUParticles3D
var _lighter_light: OmniLight3D
var _lighter_audio: AudioStreamPlayer
var _lighter_fade_tween: Tween
var _lighter_base_energy_factor: float = 0.0
var _lighter_crouch_blend: float = 0.0
var _elbow_preset_idx: int = 0
var _lighter_time: float = 0.0
var collected_cards: Array[Dictionary] = []
var spawn_transform: Transform3D = Transform3D.IDENTITY
var _is_respawning: bool = false
var _is_waking_intro: bool = false
var _wake_transition_started: bool = false
var _wake_intro_elapsed: float = 0.0
var _wake_body_focus_offset: Vector3 = Vector3.ZERO
var _wake_scene_cam_anchor: Vector3 = Vector3(3.75, 1.56, -0.88)
var _wake_night_sky_panel: Node3D
var _wake_night_sky_was_visible: bool = true
var _ragdoll_delay_tween: Tween
var _death_seq_tween: Tween
var _wake_seq_tween: Tween
var _has_dialogue_target: bool = false
var _dialogue_look_target: Vector3 = Vector3.ZERO
var _default_fpp_fov: float = 75.0
var _default_tpp_fov: float = 75.0


func _ready() -> void:
	# Przechwycenie i ukrycie kursora myszy przy starcie
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	spawn_transform = global_transform
	if death_camera:
		death_camera.top_level = true
		death_camera.current = false
	var scene_wake_cam := get_parent().get_node_or_null("WakeCamera3D") as Camera3D if get_parent() else null
	if scene_wake_cam != null:
		if wake_camera and wake_camera != scene_wake_cam:
			wake_camera.current = false
		wake_camera = scene_wake_cam
		wake_camera.top_level = true
		wake_camera.current = false
		_wake_scene_cam_anchor = scene_wake_cam.global_position
	else:
		_wake_scene_cam_anchor = wake_camera_base_pos
	if wake_camera:
		wake_camera.top_level = true
		wake_camera.current = false
	if death_audio_player:
		_death_audio_base_volume_db = death_audio_player.volume_db
		if death_audio_player.stream == null and death_sound_stream != null:
			death_audio_player.stream = death_sound_stream
	_resolve_room_ambient_player()
	if face_mesh:
		_eye_close_blend_idx = face_mesh.find_blend_shape_by_name("Fcl_EYE_Close")
		if not play_wake_intro:
			_set_player_eyes_closed(0.0)
	_set_desaturation(0.0)
	if fade_overlay:
		fade_overlay.modulate.a = 0.0
	if head:
		_head_base_pos = head.position
	if fpp_camera:
		_fpp_camera_base_pos = fpp_camera.position
		_default_fpp_fov = fpp_camera.fov
	if tpp_camera:
		_default_tpp_fov = tpp_camera.fov
	if spring_arm:
		spring_arm.add_excluded_object(get_rid())
		_target_zoom = clampf(spring_arm.spring_length, min_zoom, max_zoom)
	if skeleton:
		_head_bone_idx = skeleton.find_bone("Head")
		_hips_bone_idx = skeleton.find_bone("Hips")
	if physical_bone_simulator and skeleton:
		# Zakotwicz stawy Jolt w układzie spoczynkowym T-Pose (0°), zanim zacznie się animacja idle/śmierci,
		# aby kolejne zgony i respawny zawsze używały tych samych limitów kątowych.
		skeleton.reset_bone_poses()
		skeleton.force_update_all_bone_transforms()
		physical_bone_simulator.active = true
		physical_bone_simulator.physical_bones_start_simulation()
		physical_bone_simulator.physical_bones_stop_simulation()
		physical_bone_simulator.active = false
	_apply_camera_mode()
	_configure_variant_list(idle_variants, Animation.LOOP_LINEAR)
	_configure_variant_list(death_anims, Animation.LOOP_NONE)
	_death_anims.clear()
	for anim_name in death_anims:
		if anim_player and anim_player.has_animation(anim_name):
			_death_anims.append(StringName(anim_name))
	if _death_anims.is_empty():
		for lib_name in [&"dying", &"falling_back_death"]:
			var resolved := _setup_library(lib_name, Animation.LOOP_NONE)
			if resolved != &"":
				_death_anims.append(resolved)
	_walk_anim = _setup_library(&"walk", Animation.LOOP_LINEAR)
	_run_anim = _setup_animation_loop(StringName(run_anim_name), Animation.LOOP_LINEAR)
	if _run_anim == &"":
		_run_anim = _setup_library(&"run", Animation.LOOP_LINEAR)
	_salute_anim = _setup_library(&"salute", Animation.LOOP_NONE)
	_wake_sleep_anim = _setup_animation_loop(StringName(wake_sleep_anim_name), Animation.LOOP_LINEAR)
	if _wake_sleep_anim == &"":
		_wake_sleep_anim = _setup_library(&"sleeping_idle", Animation.LOOP_LINEAR)
	_make_animation_in_place(_wake_sleep_anim)
	_default_idle_anim = _setup_animation_loop(StringName(default_idle_anim), Animation.LOOP_LINEAR)
	_action_idle_anim = _setup_animation_loop(StringName(action_idle_anim), Animation.LOOP_LINEAR)
	_action_to_idle_anim = _setup_animation_loop(StringName(action_to_idle_anim), Animation.LOOP_NONE)
	if _default_idle_anim == &"":
		_default_idle_anim = &"idle/mixamo_com"
	_make_animation_in_place(_action_to_idle_anim)
	_make_animation_in_place(_action_idle_anim)
	_make_animation_in_place(_default_idle_anim)
	var default_idx := _find_variant_index(idle_variants, String(_default_idle_anim))
	if default_idx >= 0:
		_idle_idx = default_idx
	_idle_anim = _resolve_variant_anim(idle_variants, _idle_idx, _default_idle_anim)
	if anim_player:
		anim_player.animation_finished.connect(_on_animation_finished)
		if _idle_anim != &"":
			anim_player.play(_idle_anim)
	_setup_footstep_audio()
	_setup_lighter()
	_setup_foot_rays()
	_setup_interact_ray()
	_setup_blood_puddle()
	_update_anim_test_label()
	if play_wake_intro and not (SaveManager and SaveManager.has_seen_cutscene("wake_intro")):
		_start_wake_intro()


func _apply_camera_mode() -> void:
	var is_fpp := _camera_mode == CameraMode.FPP
	if fpp_camera:
		fpp_camera.current = is_fpp
		fpp_camera.cull_mask = (1048575 & ~head_layer_mask) if (is_fpp and not _is_waking_intro) else 1048575
		if not is_fpp:
			_bob_offset = Vector3.ZERO
			_target_bob_offset = Vector3.ZERO
			_run_cam_z_offset = 0.0
			_target_run_cam_z = 0.0
			fpp_camera.position = _fpp_camera_base_pos
	if tpp_camera:
		tpp_camera.current = not is_fpp
	if death_camera and not is_dead:
		death_camera.current = false
	if wake_camera and not _is_waking_intro:
		wake_camera.current = false
	if _camera_mode != CameraMode.ORBIT and head:
		head.rotation.y = 0.0
	_sync_head_shadow_state()
	if not is_fpp:
		_set_interact_prompt_visible(false)
	if crosshair_dot:
		crosshair_dot.visible = not _is_waking_intro and not is_dead and not (ui_locked or dialogue_locked or _is_dialogue_open())
	if body_mesh:
		body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if spring_bone_sim and spring_bone_sim.has_method("reset"):
		spring_bone_sim.reset()
	if bust_spring_bone_sim:
		bust_spring_bone_sim.external_force = Vector3.ZERO
		if bust_spring_bone_sim.has_method("reset"):
			bust_spring_bone_sim.reset()


func _sync_head_shadow_state() -> void:
	var has_hair_proxy := hair_shadow_proxy != null and hair_shadow_proxy.mesh != null
	var has_face_proxy := face_shadow_proxy != null and face_shadow_proxy.mesh != null
	if face_mesh:
		face_mesh.layers = head_layer_mask
		face_mesh.visible = true
		face_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if has_face_proxy else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if hair_mesh:
		hair_mesh.layers = head_layer_mask
		hair_mesh.visible = true
		hair_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if has_hair_proxy else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if hair_shadow_proxy:
		hair_shadow_proxy.layers = 2
		hair_shadow_proxy.visible = true
		hair_shadow_proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	if face_shadow_proxy:
		face_shadow_proxy.layers = 2
		face_shadow_proxy.visible = true
		face_shadow_proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY


func set_dialogue_locked(locked: bool, look_target_world: Vector3 = Vector3.ZERO) -> void:
	dialogue_locked = locked
	_has_dialogue_target = locked and look_target_world != Vector3.ZERO
	_dialogue_look_target = look_target_world
	if locked:
		_is_saluting = false
		_cancel_action_to_idle_transition(false)
		_target_bob_offset = Vector3.ZERO
		_target_run_cam_z = 0.0
		velocity.x = 0.0
		velocity.z = 0.0


func set_ui_locked(locked: bool) -> void:
	ui_locked = locked
	if locked:
		_is_saluting = false
		_cancel_action_to_idle_transition(false)
		_target_bob_offset = Vector3.ZERO
		_target_run_cam_z = 0.0
		velocity.x = 0.0
		velocity.z = 0.0


func _setup_library(lib_name: StringName, loop_mode: Animation.LoopMode) -> StringName:
	if anim_player == null or not anim_player.has_animation_library(lib_name):
		return &""
	var lib := anim_player.get_animation_library(lib_name)
	var anim_list := lib.get_animation_list()
	if anim_list.is_empty():
		return &""
	for anim_name in anim_list:
		var anim := lib.get_animation(anim_name)
		if anim != null:
			anim.loop_mode = loop_mode
	return StringName("%s/%s" % [lib_name, anim_list[0]])


func _configure_variant_list(variants: Array[String], loop_mode: Animation.LoopMode) -> void:
	if anim_player == null:
		return
	for anim_name in variants:
		if anim_player.has_animation(anim_name):
			var anim := anim_player.get_animation(anim_name)
			if anim != null:
				anim.loop_mode = loop_mode


func _resolve_variant_anim(variants: Array[String], idx: int, fallback: StringName) -> StringName:
	if not variants.is_empty():
		var candidate := StringName(variants[clampi(idx, 0, variants.size() - 1)])
		if anim_player == null or anim_player.has_animation(candidate):
			return candidate
	return fallback


func _setup_animation_loop(anim_name: StringName, loop_mode: Animation.LoopMode) -> StringName:
	if anim_player == null or anim_name == &"" or not anim_player.has_animation(anim_name):
		return &""
	var anim := anim_player.get_animation(anim_name)
	if anim != null:
		anim.loop_mode = loop_mode
	return anim_name


func _make_animation_in_place(anim_name: StringName) -> void:
	if anim_player == null or not anim_player.has_animation(anim_name):
		return
	var full_name := String(anim_name)
	var slash_idx := full_name.find("/")
	if slash_idx < 0:
		return
	var lib_name := StringName(full_name.substr(0, slash_idx))
	var short_name := StringName(full_name.substr(slash_idx + 1))
	var src_lib := anim_player.get_animation_library(lib_name)
	if src_lib == null:
		return
	var src_anim := src_lib.get_animation(short_name)
	if src_anim == null:
		return

	var local_lib := src_lib.duplicate() as AnimationLibrary
	var anim := src_anim.duplicate() as Animation
	for t_idx in range(anim.get_track_count()):
		if anim.track_get_type(t_idx) != Animation.TYPE_POSITION_3D:
			continue
		var t_path := String(anim.track_get_path(t_idx))
		if t_path.ends_with(":Hips") or t_path.ends_with(":Root"):
			var key_count := anim.track_get_key_count(t_idx)
			if key_count <= 0:
				continue
			var base_pos: Vector3 = anim.track_get_key_value(t_idx, 0)
			for k_idx in range(key_count):
				var pos: Vector3 = anim.track_get_key_value(t_idx, k_idx)
				anim.track_set_key_value(t_idx, k_idx, Vector3(base_pos.x, pos.y, base_pos.z))
	local_lib.remove_animation(short_name)
	local_lib.add_animation(short_name, anim)
	anim_player.remove_animation_library(lib_name)
	anim_player.add_animation_library(lib_name, local_lib)


func _find_variant_index(variants: Array[String], anim_name: String) -> int:
	for i in range(variants.size()):
		if variants[i] == anim_name:
			return i
	return -1


func _set_active_idle(anim_name: StringName, play_now: bool, blend_time: float = 0.14) -> void:
	if anim_name == &"":
		return
	var idx := _find_variant_index(idle_variants, String(anim_name))
	if idx >= 0:
		_idle_idx = idx
	_idle_anim = anim_name
	if play_now and anim_player and anim_player.has_animation(_idle_anim):
		anim_player.speed_scale = 1.0
		anim_player.play(_idle_anim, blend_time)
	_update_anim_test_label()


func _start_action_to_idle_transition() -> void:
	_action_idle_hold_timer = 0.0
	if anim_player and _action_to_idle_anim != &"" and anim_player.has_animation(_action_to_idle_anim):
		_is_transitioning_to_idle = true
		anim_player.speed_scale = 1.0
		anim_player.play(_action_to_idle_anim, 0.14)
		_update_anim_test_label()
	else:
		_is_transitioning_to_idle = false
		_set_active_idle(_default_idle_anim, true, 0.14)


func _cancel_action_to_idle_transition(keep_current_idle: bool = false) -> void:
	var was_active := _is_transitioning_to_idle or _action_idle_hold_timer > 0.0
	_is_transitioning_to_idle = false
	_action_idle_hold_timer = 0.0
	if was_active and not keep_current_idle and _default_idle_anim != &"":
		_set_active_idle(_default_idle_anim, false)
	elif was_active:
		_update_anim_test_label()


func _cycle_idle_variant(step: int) -> void:
	if idle_variants.is_empty():
		return
	_cancel_action_to_idle_transition(true)
	_idle_idx = posmod(_idle_idx + step, idle_variants.size())
	_idle_anim = _resolve_variant_anim(idle_variants, _idle_idx, _idle_anim)
	if anim_player and _idle_anim != &"" and anim_player.has_animation(_idle_anim):
		if is_on_floor() and Vector2(velocity.x, velocity.z).length() <= 0.1 and not _is_saluting:
			anim_player.speed_scale = 1.0
			anim_player.play(_idle_anim, 0.15)
	_update_anim_test_label()


func _update_anim_test_label() -> void:
	if anim_test_label == null:
		return
	if _is_waking_intro:
		anim_test_label.visible = false
		if foot_status_row:
			foot_status_row.visible = false
		return
	anim_test_label.visible = true
	var idle_name := idle_variants[_idle_idx] if not idle_variants.is_empty() else "-"
	var idle_pos := (_idle_idx + 1) if not idle_variants.is_empty() else 0
	var idle_line := "Idle: %s (%d/%d)" % [idle_name, idle_pos, idle_variants.size()]
	if _is_transitioning_to_idle:
		idle_line = "Idle: %s (4->2)" % String(_action_to_idle_anim)
	if _lighter_on:
		var p_show := lighter_elbow_pole_crouch if is_crouching else lighter_elbow_pole_standing
		idle_line += "\n[P] Pole(%s): (%.2f, %.2f, %.2f) | CrouchOff: (%.2f, %.2f, %.2f)" % [
			"crouch" if is_crouching else "stand",
			p_show.x, p_show.y, p_show.z,
			lighter_crouch_target_offset.x, lighter_crouch_target_offset.y, lighter_crouch_target_offset.z
		]
	if foot_status_row != null and foot_status_label != null:
		if anim_test_label.text != idle_line:
			anim_test_label.text = idle_line
		var suffix := _format_foot_status_suffix()
		foot_status_row.visible = (suffix != "")
		if suffix != "" and foot_status_label.text != suffix:
			foot_status_label.text = suffix
		return
	var foot_line := _format_foot_status_line()
	var full_text := idle_line if foot_line == "" else (idle_line + "\n" + foot_line)
	if anim_test_label.text != full_text:
		anim_test_label.text = full_text


func _format_foot_status_suffix() -> String:
	if foot_align_modifier == null:
		return ""
	if not foot_align_modifier.active:
		return ": WYŁ (oryginał bez korekty)"
	var offset_deg: float = foot_align_modifier.get("foot_pitch_offset_deg")
	var mode_desc := "Auto (płasko 0°)" if absf(offset_deg) < 0.05 else ("Korekta %+.1f°" % offset_deg)
	if foot_align_modifier.has_method("get_visual_pitch_angles_deg"):
		var angs: Vector2 = foot_align_modifier.call("get_visual_pitch_angles_deg")
		return ": %s | L:%+.1f° R:%+.1f°" % [mode_desc, angs.x, angs.y]
	return ": %s" % mode_desc


func _format_foot_status_line() -> String:
	if foot_align_modifier == null:
		return ""
	if not foot_align_modifier.active:
		return "Stopy [F]: WYŁ (oryginał bez korekty)"
	var offset_deg: float = foot_align_modifier.get("foot_pitch_offset_deg")
	var mode_desc := "Auto (płasko 0°)" if absf(offset_deg) < 0.05 else ("Korekta %+.1f°" % offset_deg)
	if foot_align_modifier.has_method("get_visual_pitch_angles_deg"):
		var angs: Vector2 = foot_align_modifier.call("get_visual_pitch_angles_deg")
		return "Stopy [F]: %s | L:%+.1f° R:%+.1f°" % [mode_desc, angs.x, angs.y]
	return "Stopy [F]: %s" % mode_desc


func _cycle_foot_test_mode() -> void:
	if foot_align_modifier == null:
		return
	_foot_test_mode = (_foot_test_mode + 1) % 4
	match _foot_test_mode:
		0:
			foot_align_modifier.active = true
			foot_align_modifier.set("foot_pitch_offset_deg", 0.0)
			if foot_align_modifier.has_method("reset_smoothing"):
				foot_align_modifier.call("reset_smoothing")
		1:
			foot_align_modifier.active = true
			foot_align_modifier.set("foot_pitch_offset_deg", -15.0)
			if foot_align_modifier.has_method("reset_smoothing"):
				foot_align_modifier.call("reset_smoothing")
		2:
			foot_align_modifier.active = true
			foot_align_modifier.set("foot_pitch_offset_deg", 15.0)
			if foot_align_modifier.has_method("reset_smoothing"):
				foot_align_modifier.call("reset_smoothing")
		3:
			foot_align_modifier.active = false
	_update_anim_test_label()


func _on_animation_finished(anim_name: StringName) -> void:
	if is_dead and not _is_ragdolling and anim_name == _active_death_anim:
		if _waiting_anim_finish_ragdoll:
			_waiting_anim_finish_ragdoll = false
			_start_ragdoll()
		elif anim_player:
			anim_player.pause()
		return
	if anim_name == _salute_anim and _is_saluting:
		_is_saluting = false
		if anim_player and _idle_anim != &"":
			anim_player.speed_scale = 1.0
			anim_player.play(_idle_anim, 0.2)
	elif anim_name == _action_to_idle_anim and _is_transitioning_to_idle:
		_is_transitioning_to_idle = false
		_set_active_idle(_default_idle_anim, true, 0.14)


func _kill_ragdoll_tween() -> void:
	if _ragdoll_delay_tween and _ragdoll_delay_tween.is_valid():
		_ragdoll_delay_tween.kill()


func _kill_death_tweens() -> void:
	_kill_ragdoll_tween()
	_kill_blood_puddle_tween()
	if _death_seq_tween and _death_seq_tween.is_valid():
		_death_seq_tween.kill()


func _trigger_death() -> void:
	if _is_waking_intro or is_dead or _is_respawning or ui_locked or dialogue_locked or _is_dialogue_open():
		return
	_kill_death_tweens()
	is_dead = true
	_is_ragdolling = false
	_is_saluting = false
	_cancel_action_to_idle_transition(false)
	_set_player_eyes_closed(0.0)
	_target_bob_offset = Vector3.ZERO
	_target_run_cam_z = 0.0
	velocity = Vector3.ZERO
	set_clothing_blood(maxf(_manual_blood_amount, death_blood_amount))
	_hide_blood_puddle()
	if standing_collision:
		standing_collision.disabled = true
	if foot_align_modifier:
		foot_align_modifier.set("death_pose_mode", true)
		foot_align_modifier.influence = 1.0
		foot_align_modifier.active = true
	if foot_ray_left:
		foot_ray_left.enabled = false
	if foot_ray_right:
		foot_ray_right.enabled = false
	if bust_spring_bone_sim:
		bust_spring_bone_sim.external_force = Vector3.ZERO
	if crosshair_dot:
		crosshair_dot.visible = false
	_set_interact_prompt_visible(false)
	if interact_prompt_label:
		interact_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Pokaż głowę i włosy w widoku kamery śmierci oraz zachowaj pełny cień włosów
	_sync_head_shadow_state()

	_activate_death_camera()
	_set_desaturation(death_desaturation_strength)
	_pause_room_ambient_music()
	if death_audio_player:
		if death_sound_stream != null:
			death_audio_player.stream = death_sound_stream
		death_audio_player.volume_db = _death_audio_base_volume_db
		if death_audio_player.stream != null:
			death_audio_player.stop()
			death_audio_player.play()

	if _death_anims.is_empty() or anim_player == null:
		_waiting_anim_finish_ragdoll = false
		_start_ragdoll()
		_schedule_respawn_sequence(death_fade_out_delay)
		return

	_active_death_anim = _death_anims[randi() % _death_anims.size()]
	var is_long_death := _is_longer_death_anim(_active_death_anim)
	var clip := anim_player.get_animation(_active_death_anim)
	var seek_pos := 0.0
	if death_anim_start_offset > 0.0 and is_long_death and clip:
		seek_pos = clampf(death_anim_start_offset, 0.0, maxf(clip.length - 0.05, 0.0))

	var anim_speed := 1.0
	var target_duration := _get_shortest_death_anim_duration()
	if sync_death_anim_duration and clip and target_duration > 0.05:
		var remaining_len := maxf(clip.length - seek_pos, 0.05)
		if remaining_len > target_duration:
			anim_speed = remaining_len / target_duration
			if max_death_anim_speed_scale > 1.0:
				anim_speed = minf(anim_speed, max_death_anim_speed_scale)

	anim_player.active = true
	anim_player.speed_scale = anim_speed
	anim_player.play(_active_death_anim, 0.12)
	if seek_pos > 0.0:
		anim_player.seek(seek_pos, true)
	var effective_len := (clip.length - seek_pos) / anim_speed if clip else 0.0
	print("[Player] Odtworzono animację śmierci: %s (czas=%.2fs, speed=%.2fx)" % [String(_active_death_anim), effective_len, anim_speed])
	if sync_death_anim_duration:
		# Obie animacje kończą się w tej samej sekundzie (czas krótszej animacji), a potem włączają ragdoll.
		_waiting_anim_finish_ragdoll = true
		_schedule_respawn_sequence(death_fade_out_delay)
	elif is_long_death:
		_waiting_anim_finish_ragdoll = true
	else:
		_waiting_anim_finish_ragdoll = false
		_schedule_respawn_sequence(death_fade_out_delay)
		_schedule_ragdoll_start()


func _resolve_room_ambient_player() -> AudioStreamPlayer:
	if _room_ambient_player and is_instance_valid(_room_ambient_player):
		return _room_ambient_player
	if room_ambient_player_path != NodePath():
		_room_ambient_player = get_node_or_null(room_ambient_player_path) as AudioStreamPlayer
	if _room_ambient_player == null and get_parent():
		_room_ambient_player = get_parent().get_node_or_null("RoomAmbientPlayer") as AudioStreamPlayer
	if _room_ambient_player == null and get_tree() and get_tree().current_scene:
		_room_ambient_player = get_tree().current_scene.find_child("RoomAmbientPlayer", true, false) as AudioStreamPlayer
	return _room_ambient_player


func _pause_room_ambient_music() -> void:
	var ambient := _resolve_room_ambient_player()
	if ambient == null:
		_resume_ambient_on_respawn = false
		return
	_resume_ambient_on_respawn = ambient.playing or ambient.autoplay or ambient.stream != null
	if ambient.playing and not ambient.stream_paused:
		ambient.stream_paused = true


func _resume_room_ambient_music() -> void:
	if not _resume_ambient_on_respawn:
		return
	_resume_ambient_on_respawn = false
	var ambient := _resolve_room_ambient_player()
	if ambient == null:
		return
	ambient.stream_paused = false
	if not ambient.playing and ambient.stream != null:
		ambient.play()


func _set_player_eyes_closed(weight: float) -> void:
	if face_mesh == null:
		return
	if _eye_close_blend_idx < 0:
		_eye_close_blend_idx = face_mesh.find_blend_shape_by_name("Fcl_EYE_Close")
	if _eye_close_blend_idx >= 0:
		face_mesh.set_blend_shape_value(_eye_close_blend_idx, clampf(weight, 0.0, 1.0))


func _get_shortest_death_anim_duration() -> float:
	if anim_player == null:
		return 0.0
	var shortest := INF
	for candidate in _death_anims:
		if anim_player.has_animation(candidate):
			shortest = minf(shortest, anim_player.get_animation(candidate).length)
	return 0.0 if is_inf(shortest) else shortest


func _is_longer_death_anim(anim_name: StringName) -> bool:
	if anim_player == null or not anim_player.has_animation(anim_name):
		return false
	var this_len := anim_player.get_animation(anim_name).length
	var longest_len := this_len
	for candidate in _death_anims:
		if anim_player.has_animation(candidate):
			longest_len = maxf(longest_len, anim_player.get_animation(candidate).length)
	return is_equal_approx(this_len, longest_len) and this_len > 3.0


func _schedule_ragdoll_start() -> void:
	_kill_ragdoll_tween()
	if ragdoll_start_delay <= 0.0:
		_start_ragdoll()
		return
	_ragdoll_delay_tween = create_tween()
	_ragdoll_delay_tween.tween_interval(ragdoll_start_delay)
	_ragdoll_delay_tween.tween_callback(_start_ragdoll)


func _start_ragdoll() -> void:
	if _is_ragdolling or not is_dead:
		return
	var start_post_long_fade := (not sync_death_anim_duration) and _is_longer_death_anim(_active_death_anim)
	_waiting_anim_finish_ragdoll = false
	_is_ragdolling = true
	if standing_collision:
		standing_collision.disabled = true
	if foot_align_modifier:
		foot_align_modifier.set("death_pose_mode", true)
		foot_align_modifier.influence = 1.0
		foot_align_modifier.active = true
	if foot_ray_left:
		foot_ray_left.enabled = false
	if foot_ray_right:
		foot_ray_right.enabled = false
	# Zatrzymanie na bieżącej klatce bez stop() (który resetuje do T-Pose),
	# a wyłączenie active dopiero po przejęciu pozy przez PhysicalBoneSimulator3D.
	if anim_player:
		anim_player.pause()
		anim_player.speed_scale = 1.0
	if skeleton:
		skeleton.force_update_all_bone_transforms()
	if physical_bone_simulator:
		physical_bone_simulator.active = true
		physical_bone_simulator.physical_bones_start_simulation()
	_spawn_blood_puddle()
	if anim_player:
		anim_player.active = false
	print("[Player] Ragdoll uruchomiony po animacji śmierci: %s" % String(_active_death_anim))
	if start_post_long_fade:
		_schedule_respawn_sequence(long_death_ragdoll_hold_duration)


func _set_desaturation(amount: float) -> void:
	if desaturate_rect == null:
		return
	var clamped := clampf(amount, 0.0, 1.0)
	var mat := desaturate_rect.material as ShaderMaterial
	if mat:
		mat.set_shader_parameter("desaturation", clamped)
	desaturate_rect.visible = clamped > 0.001


func _schedule_respawn_sequence(fade_wait: float = death_fade_out_delay) -> void:
	if _death_seq_tween and _death_seq_tween.is_valid():
		_death_seq_tween.kill()
	_death_seq_tween = create_tween()
	_death_seq_tween.tween_interval(maxf(fade_wait, 0.0))
	if fade_overlay:
		var fade_dur := maxf(death_fade_out_duration, 0.05)
		_death_seq_tween.tween_property(fade_overlay, "modulate:a", 1.0, fade_dur)
		if death_audio_player and death_audio_player.playing:
			_death_seq_tween.parallel().tween_property(death_audio_player, "volume_db", death_audio_fade_db, fade_dur)
	_death_seq_tween.tween_callback(_respawn_player)
	if fade_overlay:
		_death_seq_tween.tween_property(fade_overlay, "modulate:a", 0.0, maxf(death_fade_in_duration, 0.05))
	_death_seq_tween.tween_callback(_on_respawn_fade_finished)


func _reset_standing_state() -> void:
	velocity = Vector3.ZERO
	_is_saluting = false
	_cancel_action_to_idle_transition(false)
	_set_player_eyes_closed(0.0)
	_bob_offset = Vector3.ZERO
	_target_bob_offset = Vector3.ZERO
	_run_cam_z_offset = 0.0
	_target_run_cam_z = 0.0
	_bob_phase = PI * 0.65

	if head:
		head.position = _head_base_pos
		head.rotation = Vector3.ZERO
	if fpp_camera:
		fpp_camera.position = _fpp_camera_base_pos
		fpp_camera.rotation = Vector3.ZERO
		fpp_camera.fov = _default_fpp_fov
	if tpp_camera:
		tpp_camera.fov = _default_tpp_fov

	if standing_collision:
		standing_collision.disabled = false
	if foot_ray_left:
		foot_ray_left.enabled = true
	if foot_ray_right:
		foot_ray_right.enabled = true
	if foot_align_modifier:
		foot_align_modifier.set("death_pose_mode", false)
		foot_align_modifier.influence = 1.0
		foot_align_modifier.active = (_foot_test_mode != 3)
		if foot_align_modifier.has_method("reset_smoothing"):
			foot_align_modifier.call("reset_smoothing")

	if skeleton:
		skeleton.reset_bone_poses()
	if anim_player:
		anim_player.active = true
		anim_player.speed_scale = 1.0
		if _idle_anim != &"":
			anim_player.play(_idle_anim, 0.0)
			anim_player.advance(0.0)

	if spring_bone_sim and spring_bone_sim.has_method("reset"):
		spring_bone_sim.reset()
	if bust_spring_bone_sim:
		bust_spring_bone_sim.external_force = Vector3.ZERO
		if bust_spring_bone_sim.has_method("reset"):
			bust_spring_bone_sim.reset()


func _respawn_player() -> void:
	_kill_ragdoll_tween()
	_kill_sit_yaw_tween()
	_notify_npc_stand_up(0.0)
	_hide_blood_puddle()
	_set_desaturation(0.0)
	is_sitting = false
	is_sit_transitioning = false
	_is_sit_exiting = false
	_track_sit_head_bone = false
	_sit_head_blend = 0.0
	_current_seat = null
	_current_seat_point = null
	collision_shape.disabled = false

	if physical_bone_simulator:
		physical_bone_simulator.physical_bones_stop_simulation()
		physical_bone_simulator.active = false
	if death_audio_player:
		death_audio_player.stop()
		death_audio_player.volume_db = _death_audio_base_volume_db

	global_transform = spawn_transform
	_is_ragdolling = false
	_waiting_anim_finish_ragdoll = false
	_active_death_anim = &""
	_reset_standing_state()

	is_dead = false
	_is_respawning = true
	_camera_mode = CameraMode.FPP
	set_clothing_blood(_manual_blood_amount)
	if death_camera:
		death_camera.current = false
	_apply_camera_mode()
	_resume_room_ambient_music()


func _on_respawn_fade_finished() -> void:
	_is_respawning = false


func _get_current_hips_world_pos() -> Vector3:
	if _is_ragdolling and hips_phys_bone:
		return hips_phys_bone.global_position
	if skeleton and _hips_bone_idx >= 0:
		return skeleton.to_global(skeleton.get_bone_global_pose(_hips_bone_idx).origin)
	return global_position + Vector3(0.0, 0.8, 0.0)


func _select_death_camera_position(hips_pos: Vector3) -> Vector3:
	var floor_y := global_position.y
	var ray_start := Vector3(hips_pos.x, maxf(hips_pos.y + 0.15, floor_y + 0.9), hips_pos.z)
	var fwd := (-global_basis.z * Vector3(1.0, 0.0, 1.0)).normalized()
	if fwd.length_squared() < 0.001:
		fwd = Vector3.FORWARD
	var right := (global_basis.x * Vector3(1.0, 0.0, 1.0)).normalized()
	if right.length_squared() < 0.001:
		right = Vector3.RIGHT

	var dirs: Array[Vector3] = [
		(fwd * 0.7 + -right * 0.7).normalized(),
		(fwd * 0.7 + right * 0.7).normalized(),
		-right,
		right,
		(-fwd * 0.7 + -right * 0.7).normalized(),
		(-fwd * 0.7 + right * 0.7).normalized(),
		-fwd,
		fwd
	]

	var exclude_rids: Array[RID] = [get_rid()]
	if physical_bone_simulator:
		for child in physical_bone_simulator.get_children():
			if child is PhysicalBone3D:
				exclude_rids.append((child as PhysicalBone3D).get_rid())

	var world_3d := get_world_3d()
	if world_3d == null:
		return ray_start + dirs[0] * death_camera_distance + Vector3(0.0, death_camera_height - 0.9, 0.0)
	var space_state := world_3d.direct_space_state
	if space_state == null:
		return ray_start + dirs[0] * death_camera_distance + Vector3(0.0, death_camera_height - 0.9, 0.0)

	var cam_y := floor_y + death_camera_height
	var best_fallback_pos := Vector3(hips_pos.x, cam_y, hips_pos.z) + dirs[0] * 0.75
	var best_clearance := -1.0

	for dir in dirs:
		var candidate := Vector3(hips_pos.x, cam_y, hips_pos.z) + dir * death_camera_distance
		var query := PhysicsRayQueryParameters3D.create(ray_start, candidate, 1, exclude_rids)
		query.collide_with_areas = false
		query.hit_from_inside = false
		var hit := space_state.intersect_ray(query)
		if hit.is_empty():
			return candidate
		var hit_pos: Vector3 = hit["position"]
		var hit_dist := ray_start.distance_to(hit_pos)
		var safe_dist := hit_dist - death_camera_margin
		if safe_dist > best_clearance:
			best_clearance = safe_dist
			var ray_dir := (candidate - ray_start).normalized()
			best_fallback_pos = ray_start + ray_dir * maxf(safe_dist, 0.55)
			best_fallback_pos.y = maxf(best_fallback_pos.y, floor_y + 0.55)

	return best_fallback_pos


func _activate_death_camera() -> void:
	if death_camera == null:
		return
	var hips_pos := _get_current_hips_world_pos()
	death_camera.global_position = _select_death_camera_position(hips_pos)
	_aim_death_camera(hips_pos)
	if fpp_camera:
		fpp_camera.current = false
	if tpp_camera:
		tpp_camera.current = false
	death_camera.current = true


func _aim_camera_at(cam: Camera3D, look_target: Vector3) -> void:
	if cam == null:
		return
	var diff := look_target - cam.global_position
	if diff.length_squared() <= 0.0001:
		return
	if absf(diff.normalized().dot(Vector3.UP)) > 0.999:
		cam.look_at(look_target, Vector3.FORWARD)
	else:
		cam.look_at(look_target, Vector3.UP)


func _aim_death_camera(look_target: Vector3) -> void:
	_aim_camera_at(death_camera, look_target)


func _update_death_camera(_delta: float) -> void:
	_aim_camera_at(death_camera, _get_current_hips_world_pos())


func _start_wake_intro() -> void:
	if wake_camera == null:
		return
	if _wake_seq_tween and _wake_seq_tween.is_valid():
		_wake_seq_tween.kill()
	_is_waking_intro = true
	_wake_transition_started = false
	_wake_intro_elapsed = 0.0
	velocity = Vector3.ZERO
	_target_bob_offset = Vector3.ZERO
	_target_run_cam_z = 0.0

	if standing_collision:
		standing_collision.disabled = true
	if foot_ray_left:
		foot_ray_left.enabled = false
	if foot_ray_right:
		foot_ray_right.enabled = false
	if foot_align_modifier:
		foot_align_modifier.set("death_pose_mode", false)
		foot_align_modifier.active = false
	if crosshair_dot:
		crosshair_dot.visible = false
	_set_interact_prompt_visible(false)
	if interact_prompt_label:
		interact_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if anim_test_label:
		anim_test_label.visible = false
	if foot_status_row:
		foot_status_row.visible = false

	# W widoku kamery cutscene pokazujemy pełną postać (włącznie z głową i włosami)
	_sync_head_shadow_state()
	_set_player_eyes_closed(1.0)
	if body_mesh:
		body_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

	global_position = wake_bed_surface_pos
	rotation = Vector3(0.0, deg_to_rad(wake_bed_yaw_deg), 0.0)

	if anim_player and _wake_sleep_anim != &"" and anim_player.has_animation(_wake_sleep_anim):
		anim_player.active = true
		anim_player.speed_scale = 1.0
		anim_player.play(_wake_sleep_anim, 0.0)
		anim_player.advance(0.0)
	if skeleton:
		skeleton.force_update_all_bone_transforms()

	_align_sleeping_player_to_bed()

	if spring_bone_sim and spring_bone_sim.has_method("reset"):
		spring_bone_sim.reset()
	if bust_spring_bone_sim:
		bust_spring_bone_sim.external_force = Vector3.ZERO
		if bust_spring_bone_sim.has_method("reset"):
			bust_spring_bone_sim.reset()

	if fpp_camera:
		fpp_camera.current = false
	if tpp_camera:
		tpp_camera.current = false
	if death_camera:
		death_camera.current = false
	_hide_obstructing_night_sky_panel()
	wake_camera.global_position = _wake_scene_cam_anchor
	wake_camera.current = true
	_aim_camera_at(wake_camera, _get_wake_look_target())


func _align_sleeping_player_to_bed() -> void:
	_wake_body_focus_offset = Vector3(0.0, 0.15, 0.0)
	if skeleton == null:
		return

	var head_idx := _head_bone_idx if _head_bone_idx >= 0 else skeleton.find_bone("Head")
	var hips_idx := _hips_bone_idx if _hips_bone_idx >= 0 else skeleton.find_bone("Hips")
	var lfoot_idx := _left_foot_idx if _left_foot_idx >= 0 else skeleton.find_bone("LeftFoot")
	var rfoot_idx := _right_foot_idx if _right_foot_idx >= 0 else skeleton.find_bone("RightFoot")
	if head_idx < 0 or hips_idx < 0:
		return

	var head_local := skeleton.to_global(skeleton.get_bone_global_pose(head_idx).origin) - global_position
	var hips_local := skeleton.to_global(skeleton.get_bone_global_pose(hips_idx).origin) - global_position
	var feet_local := hips_local
	if lfoot_idx >= 0 and rfoot_idx >= 0:
		var lf := skeleton.to_global(skeleton.get_bone_global_pose(lfoot_idx).origin) - global_position
		var rf := skeleton.to_global(skeleton.get_bone_global_pose(rfoot_idx).origin) - global_position
		feet_local = (lf + rf) * 0.5

	# Automatyczne dopasowanie obrotu i wysokości tylko wtedy, gdy poza animacji leży poziomo
	var is_lying_pose := absf(head_local.y - feet_local.y) < 0.75
	if wake_auto_align_to_bed and is_lying_pose:
		var head_dir_xz := Vector3(head_local.x - feet_local.x, 0.0, head_local.z - feet_local.z)
		if head_dir_xz.length_squared() < 0.01:
			head_dir_xz = Vector3(head_local.x - hips_local.x, 0.0, head_local.z - hips_local.z)
		if head_dir_xz.length_squared() >= 0.01:
			var target_dir := Vector3(0.0, 0.0, 1.0).rotated(Vector3.UP, deg_to_rad(wake_bed_yaw_deg)).normalized()
			rotation.y += head_dir_xz.normalized().signed_angle_to(target_dir, Vector3.UP)

		var probe_bones: Array[String] = ["Head", "UpperChest", "Spine", "Hips", "LeftLowerLeg", "RightLowerLeg", "LeftFoot", "RightFoot"]
		var torso_bones: Array[String] = ["Head", "UpperChest", "Chest", "Spine", "Hips"]
		var min_x := INF
		var max_x := -INF
		var min_torso_y := INF
		for bname in probe_bones:
			var bidx := skeleton.find_bone(bname)
			if bidx < 0:
				continue
			var rel := skeleton.to_global(skeleton.get_bone_global_pose(bidx).origin) - global_position
			min_x = minf(min_x, rel.x)
			max_x = maxf(max_x, rel.x)
		for bname in torso_bones:
			var bidx := skeleton.find_bone(bname)
			if bidx < 0:
				continue
			var rel := skeleton.to_global(skeleton.get_bone_global_pose(bidx).origin) - global_position
			min_torso_y = minf(min_torso_y, rel.y)

		var head_world_rel := skeleton.to_global(skeleton.get_bone_global_pose(head_idx).origin) - global_position
		var mid_x := (min_x + max_x) * 0.5 if min_x < max_x else head_world_rel.x
		var body_floor_rel_y := min_torso_y if min_torso_y < INF else minf(hips_local.y, head_local.y)
		# Grubość tułowia/bioder nad środkiem kości (~0.09 m) trzyma ciało tuż na powierzchni narzuty/materaca
		global_position = Vector3(
			wake_bed_surface_pos.x - mid_x,
			(wake_bed_surface_pos.y + 0.09) - body_floor_rel_y,
			(wake_bed_surface_pos.z + wake_bed_pillow_offset_z) - head_world_rel.z
		)

	var hips_w := skeleton.to_global(skeleton.get_bone_global_pose(hips_idx).origin)
	var head_w := skeleton.to_global(skeleton.get_bone_global_pose(head_idx).origin)
	_wake_body_focus_offset = hips_w.lerp(head_w, 0.45) - global_position


func _get_wake_look_target() -> Vector3:
	return global_position + _wake_body_focus_offset


func _hide_obstructing_night_sky_panel() -> void:
	var root := get_parent() if get_parent() else get_tree().current_scene
	if root == null:
		return
	_wake_night_sky_panel = root.find_child("NightSkyPanel", true, false) as Node3D
	if _wake_night_sky_panel and _wake_night_sky_panel.global_position.x <= _wake_scene_cam_anchor.x + 0.05:
		_wake_night_sky_was_visible = _wake_night_sky_panel.visible
		_wake_night_sky_panel.visible = false
	else:
		_wake_night_sky_panel = null


func _restore_night_sky_panel() -> void:
	if _wake_night_sky_panel and is_instance_valid(_wake_night_sky_panel):
		_wake_night_sky_panel.visible = _wake_night_sky_was_visible
	_wake_night_sky_panel = null


func _update_wake_camera(delta: float) -> void:
	if wake_camera == null:
		return
	_set_player_eyes_closed(1.0)
	_wake_intro_elapsed += delta
	var phase := _wake_intro_elapsed * wake_camera_orbit_speed
	var orbit_offset := Vector3(
		sin(phase) * wake_camera_orbit_amp.x,
		cos(phase * 0.7) * wake_camera_orbit_amp.y,
		(cos(phase) - 1.0) * wake_camera_orbit_amp.z
	)
	wake_camera.global_position = _wake_scene_cam_anchor + orbit_offset
	_aim_camera_at(wake_camera, _get_wake_look_target())
	if not _wake_transition_started and _wake_intro_elapsed >= wake_intro_duration:
		_begin_wake_transition()


func _begin_wake_transition() -> void:
	if not _is_waking_intro or _wake_transition_started:
		return
	_wake_transition_started = true
	if _wake_seq_tween and _wake_seq_tween.is_valid():
		_wake_seq_tween.kill()
	_wake_seq_tween = create_tween()
	if fade_overlay:
		_wake_seq_tween.tween_property(fade_overlay, "modulate:a", 1.0, maxf(wake_fade_out_duration, 0.05))
	_wake_seq_tween.tween_callback(_switch_from_bed_to_gameplay)
	if fade_overlay:
		_wake_seq_tween.tween_property(fade_overlay, "modulate:a", 0.0, maxf(wake_fade_in_duration, 0.05))


func _switch_from_bed_to_gameplay() -> void:
	_is_waking_intro = false
	_wake_transition_started = false
	if SaveManager:
		SaveManager.mark_cutscene_seen("wake_intro")
	if wake_stand_beside_bed:
		global_position = wake_beside_bed_pos
		rotation = Vector3(0.0, deg_to_rad(wake_beside_bed_yaw_deg), 0.0)
	else:
		global_transform = spawn_transform
	_reset_standing_state()

	_camera_mode = CameraMode.FPP
	if wake_camera:
		wake_camera.current = false
	_restore_night_sky_panel()
	_set_player_eyes_closed(0.0)
	_apply_camera_mode()
	_update_anim_test_label()


func _is_fov_zooming() -> bool:
	if _is_waking_intro or is_dead or ui_locked or dialogue_locked or _is_dialogue_open():
		return false
	return Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)


func _unhandled_input(event: InputEvent) -> void:
	if _is_waking_intro:
		var skip_intro := (InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo())
		if event is InputEventKey and event.pressed and not event.echo:
			if event.physical_keycode == KEY_SPACE or event.physical_keycode == KEY_E:
				skip_intro = true
		if skip_intro and not _wake_transition_started and _wake_intro_elapsed >= 0.2:
			_begin_wake_transition()
			get_viewport().set_input_as_handled()
		return

	if ui_locked or dialogue_locked:
		return

	# Obrót kamery myszą
	if not is_dead and event is InputEventMouseMotion and Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
		var sens := mouse_sensitivity * (zoom_mouse_sensitivity_scale if _is_fov_zooming() else 1.0)
		var is_sit_active := is_sitting or is_sit_transitioning
		if _camera_mode == CameraMode.ORBIT or is_sit_active:
			if not _is_sit_exiting:
				head.rotation.y -= event.relative.x * sens
				if is_sit_active:
					var max_yaw := deg_to_rad(sit_max_yaw_deg)
					head.rotation.y = clamp(head.rotation.y, -max_yaw, max_yaw)
		else:
			rotate_y(-event.relative.x * sens)
		var effective_min_pitch_deg := _get_sit_min_pitch_deg(head.rotation.y) if is_sit_active else min_pitch_deg
		head.rotation.x = clamp(
			head.rotation.x - event.relative.y * sens,
			deg_to_rad(effective_min_pitch_deg),
			deg_to_rad(max_pitch_deg)
		)

	if not is_dead and is_sitting:
		var stand_pressed := InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo()
		if not stand_pressed and event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_E:
			stand_pressed = true
		if stand_pressed and not is_sit_transitioning and not _is_dialogue_open():
			if _current_interactable != null and (_current_interactable == _resolve_talk_area() or _current_interactable is FoodPropMesh):
				_current_interactable.call("interact", self)
			else:
				exit_seat()
			get_viewport().set_input_as_handled()
			return

	if not is_dead and InputMap.has_action(&"interact") and event.is_action_pressed(&"interact") and not event.is_echo():
		if _camera_mode == CameraMode.FPP and not _is_talk_area_blocking() and _current_interactable != null:
			_current_interactable.call("interact", self)
			get_viewport().set_input_as_handled()
			return
	if not is_dead and InputMap.has_action(&"foot_test_toggle") and event.is_action_pressed(&"foot_test_toggle") and not event.is_echo():
		_cycle_foot_test_mode()
		get_viewport().set_input_as_handled()
		return

	# Przełączanie kamery (0: FPP -> 1: TPP -> 2: Orbit) klawiszem V
	if event is InputEventKey and event.pressed and not event.echo:
		if not is_dead and event.physical_keycode == KEY_V:
			_camera_mode = ((_camera_mode + 1) % 3) as CameraMode
			_apply_camera_mode()
		elif not is_dead and not _is_respawning and event.physical_keycode == KEY_M:
			if not _is_dialogue_open():
				_trigger_death()
		elif not is_dead and event.physical_keycode == KEY_G:
			var move_held := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D)
			if is_on_floor() and not move_held and not _is_saluting and _salute_anim != &"" and anim_player:
				_cancel_action_to_idle_transition(false)
				_is_saluting = true
				anim_player.speed_scale = 1.0
				anim_player.play(_salute_anim, 0.15)
		elif not is_dead and event.physical_keycode == KEY_U:
			var move_held_u := Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_D)
			if is_on_floor() and not move_held_u and not _is_saluting and not _is_transitioning_to_idle:
				if _idle_anim == _action_idle_anim:
					_start_action_to_idle_transition()
				elif _action_idle_anim != &"":
					_set_active_idle(_action_idle_anim, true)
					_action_idle_hold_timer = 1.2
		elif not is_dead and event.physical_keycode == KEY_I:
			_cycle_idle_variant(1)
		elif not is_dead and event.physical_keycode == KEY_O:
			_cycle_idle_variant(-1)
		elif not is_dead and event.physical_keycode == KEY_F:
			_cycle_foot_test_mode()
		elif not is_dead and blood_test_key != KEY_NONE and event.physical_keycode == blood_test_key:
			_cycle_test_blood()
		elif not is_dead and not _is_waking_intro and lighter_key != KEY_NONE and event.physical_keycode == lighter_key:
			toggle_lighter()
			get_viewport().set_input_as_handled()
		elif not is_dead and _lighter_on and elbow_test_key != KEY_NONE and event.physical_keycode == elbow_test_key:
			_cycle_elbow_pole_preset()
			get_viewport().set_input_as_handled()
		elif not is_dead and event.physical_keycode == KEY_E:
			if _camera_mode == CameraMode.FPP and not _is_talk_area_blocking() and _current_interactable != null:
				_current_interactable.call("interact", self)
				get_viewport().set_input_as_handled()

	# Zoom scrollem wyłącznie w trybie TPP lub Orbit (zablokowany po śmierci)
	if not is_dead and _camera_mode != CameraMode.FPP and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			_target_zoom = clampf(_target_zoom - zoom_step, min_zoom, max_zoom)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			_target_zoom = clampf(_target_zoom + zoom_step, min_zoom, max_zoom)


func _process(delta: float) -> void:
	if is_sitting:
		_update_sit_head_tracking(delta)
		_update_eye_target()
		_update_dialogue_look(delta)
		_update_camera_fov(delta)
		_update_debug_angle_label()
		if not is_sit_transitioning and (Input.is_action_just_pressed("crouch") or Input.is_action_just_pressed("ui_cancel")):
			if _current_seat != null:
				_current_seat.call("interact", self)
		var sitting_target: Node = null
		var dialogue_open := ui_locked or dialogue_locked or _is_dialogue_open()
		if _camera_mode == CameraMode.FPP and not is_sit_transitioning and not dialogue_open and interact_ray and interact_ray.enabled:
			interact_ray.force_raycast_update()
			if interact_ray.is_colliding():
				var hit_it := _find_interactable(interact_ray.get_collider())
				if hit_it != null and (hit_it == _resolve_talk_area() or hit_it is FoodPropMesh):
					sitting_target = hit_it
		_current_interactable = sitting_target
		var is_npc_sit_target := (sitting_target != null and sitting_target == _resolve_talk_area())
		if interact_prompt_label:
			var show_prompt := (not is_sit_transitioning and _camera_mode == CameraMode.FPP and _current_seat != null and not is_npc_sit_target and not dialogue_open)
			if show_prompt:
				var prompt_txt := "Wstań"
				if sitting_target is FoodPropMesh:
					var raw_fp: Variant = sitting_target.get("prompt_text")
					prompt_txt = "Zjedz" if (raw_fp == null or str(raw_fp) == "") else str(raw_fp)
				else:
					var raw_stand: Variant = _current_seat.get("stand_prompt_text")
					prompt_txt = "Wstań" if (raw_stand == null or str(raw_stand) == "") else str(raw_stand)
				var formatted := prompt_txt if interact_prompt_box != null else ("[E] %s" % prompt_txt)
				if interact_prompt_label.text != formatted:
					interact_prompt_label.text = formatted
			_set_interact_prompt_visible(show_prompt)
		return

	if Input.is_action_just_pressed("crouch"):
		is_crouching = not is_crouching

	var target_head_y: float = crouch_head_y if is_crouching else standing_head_y
	var head_lerp := clampf(delta * 10.0, 0.0, 1.0)
	head.position.x = lerp(head.position.x, _head_base_pos.x, head_lerp)
	head.position.y = lerp(head.position.y, target_head_y, head_lerp)
	head.position.z = lerp(head.position.z, _head_base_pos.z, head_lerp)

	var capsule := collision_shape.shape as CapsuleShape3D
	if capsule:
		var target_h: float = crouch_height if is_crouching else standing_height
		capsule.height = lerp(capsule.height, target_h, delta * 10.0)
		collision_shape.position.y = capsule.height * 0.5
	_update_camera_fov(delta)
	if is_dead:
		_update_death_camera(delta)
	elif _is_waking_intro:
		_update_wake_camera(delta)
	elif fpp_camera and _camera_mode == CameraMode.FPP:
		var bob_smooth := 16.0 if _target_bob_offset != Vector3.ZERO else bob_return_smooth
		_bob_offset = _bob_offset.lerp(_target_bob_offset, clampf(bob_smooth * delta, 0.0, 1.0))
		_run_cam_z_offset = lerpf(_run_cam_z_offset, _target_run_cam_z, clampf(10.0 * delta, 0.0, 1.0))
		fpp_camera.position = _fpp_camera_base_pos + Vector3(_bob_offset.x, _bob_offset.y, _run_cam_z_offset)
	_update_interaction_detection()
	_update_shower_blood_wash(delta)
	_update_lighter(delta)
	_update_anim_test_label()
	_update_debug_angle_label()
	_update_eye_target()


func _update_eye_target() -> void:
	if eye_target == null:
		return
	if is_sitting and fpp_camera != null:
		eye_target.global_position = fpp_camera.global_position
	elif head != null:
		eye_target.position = Vector3(0.0, head.position.y + _fpp_camera_base_pos.y, 0.0)


func _update_camera_fov(delta: float) -> void:
	var zooming_fov := _is_fov_zooming()
	var fov_weight := clampf(fov_zoom_smooth * delta, 0.0, 1.0)
	if fpp_camera:
		var target_fpp_fov := zoom_fov if (zooming_fov and _camera_mode == CameraMode.FPP) else _default_fpp_fov
		fpp_camera.fov = lerpf(fpp_camera.fov, target_fpp_fov, fov_weight)
	if tpp_camera:
		var target_tpp_fov := zoom_fov if (zooming_fov and _camera_mode != CameraMode.FPP) else _default_tpp_fov
		tpp_camera.fov = lerpf(tpp_camera.fov, target_tpp_fov, fov_weight)
	if spring_arm and _camera_mode != CameraMode.FPP:
		spring_arm.spring_length = lerpf(
			spring_arm.spring_length,
			_target_zoom,
			clampf(zoom_smooth * delta, 0.0, 1.0)
		)


func _update_debug_angle_label() -> void:
	if debug_angle_hud == null or not debug_angle_hud.visible or camera_angle_label == null or head == null:
		return
	camera_angle_label.text = "Kamera Head | Pitch: %+.1f° | Yaw: %+.1f°" % [
		rad_to_deg(head.rotation.x),
		rad_to_deg(head.rotation.y)
	]


func _get_sit_min_pitch_deg(head_yaw_rad: float) -> float:
	var yaw_deg := absf(rad_to_deg(head_yaw_rad))
	var t := 0.0 if sit_max_yaw_deg <= 0.0 else clampf(yaw_deg / sit_max_yaw_deg, 0.0, 1.0)
	return lerpf(sit_min_pitch_center_deg, sit_min_pitch_side_deg, t)


func _update_dialogue_look(delta: float) -> void:
	if not dialogue_locked or not _has_dialogue_target or head == null:
		return
	var cam_origin := head.global_position + Vector3(0.0, 0.04, 0.0)
	var to_npc := _dialogue_look_target - cam_origin
	if to_npc.length_squared() <= 0.0001:
		return
	var w := clampf(dialogue_camera_turn_speed * delta, 0.0, 1.0)
	var desired_world_yaw := atan2(-to_npc.x, -to_npc.z)
	var horiz_dist := Vector2(to_npc.x, to_npc.z).length()
	var raw_pitch := atan2(to_npc.y, horiz_dist)
	if is_sitting:
		# Podczas siedzenia obracamy wyłącznie głowę, z zachowaniem limitów yaw/pitch.
		var max_yaw := deg_to_rad(sit_max_yaw_deg)
		var target_head_yaw := clampf(wrapf(desired_world_yaw - rotation.y, -PI, PI), -max_yaw, max_yaw)
		head.rotation.y = lerp_angle(head.rotation.y, target_head_yaw, w)
		var eff_min_pitch := deg_to_rad(_get_sit_min_pitch_deg(head.rotation.y))
		var desired_pitch := clampf(raw_pitch, eff_min_pitch, deg_to_rad(max_pitch_deg))
		head.rotation.x = lerp_angle(head.rotation.x, desired_pitch, w)
	else:
		rotation.y = lerp_angle(rotation.y, desired_world_yaw, w)
		var desired_pitch := clampf(raw_pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))
		head.rotation.x = lerp_angle(head.rotation.x, desired_pitch, w)
		if _camera_mode == CameraMode.ORBIT:
			head.rotation.y = lerp_angle(head.rotation.y, 0.0, w)


func _physics_process(delta: float) -> void:
	if is_sitting or is_sit_transitioning:
		velocity = Vector3.ZERO
		return
	if is_dead or _is_waking_intro:
		velocity = Vector3.ZERO
		return

	# Grawitacja (wyłącznie do utrzymania postaci na podłodze)
	if not is_on_floor():
		velocity.y -= gravity * delta

	if dialogue_locked or ui_locked:
		_is_saluting = false
		_cancel_action_to_idle_transition(false)
		_target_bob_offset = Vector3.ZERO
		_target_run_cam_z = 0.0
		_bob_phase = PI * 0.65
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		_update_foot_raycasts()
		_update_dialogue_look(delta)
		if anim_player:
			if _idle_anim != &"" and anim_player.current_animation != _idle_anim:
				anim_player.play(_idle_anim, 0.2)
			anim_player.speed_scale = 1.0
		return

	# Odczyt WSAD (działa od razu bez ręcznego konfigurowania Input Map)
	var input_vec := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W))
	).normalized()

	var direction := (transform.basis * Vector3(input_vec.x, 0.0, input_vec.y)).normalized()
	var is_shift_held := Input.is_physical_key_pressed(KEY_SHIFT)
	var target_speed := (speed * crouch_speed_multiplier) if is_crouching else (run_speed if is_shift_held else speed)

	if direction != Vector3.ZERO:
		velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	var pre_slide_vel := velocity
	var wish_vel := direction * target_speed
	move_and_slide()
	_handle_door_push_collisions(pre_slide_vel, wish_vel, delta)
	_update_foot_raycasts()

	var on_floor := is_on_floor()
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var is_moving := horizontal_speed > 0.1
	var is_running := is_moving and not is_crouching and (is_shift_held or horizontal_speed > speed * 1.2) and _run_anim != &""	
	var current_speed_scale := 1.0
	if on_floor and is_moving:
		var anim_ref_speed := run_anim_base_speed if is_running else walk_anim_base_speed
		current_speed_scale = clampf(horizontal_speed / maxf(anim_ref_speed, 0.1), 0.5, 2.0)

	if _is_saluting and (input_vec != Vector2.ZERO or horizontal_speed > 0.15):
		_is_saluting = false

	if _action_idle_hold_timer > 0.0:
		if input_vec != Vector2.ZERO or horizontal_speed > 0.15 or _is_saluting:
			_cancel_action_to_idle_transition(false)
		else:
			_action_idle_hold_timer -= delta
			if _action_idle_hold_timer <= 0.0:
				_start_action_to_idle_transition()

	if _is_transitioning_to_idle and (input_vec != Vector2.ZERO or horizontal_speed > 0.15 or _is_saluting):
		_cancel_action_to_idle_transition(false)

	if anim_player:
		if _is_saluting and _salute_anim != &"":
			anim_player.speed_scale = 1.0
		elif _is_transitioning_to_idle and _action_to_idle_anim != &"":
			anim_player.speed_scale = 1.0
		else:
			var target_anim: StringName
			if is_crouching:
				
				target_anim = &"crouch/crouch_fwd" if is_moving else &"crouch/crouch_idle"
			else:
				target_anim = (_run_anim if is_running else _walk_anim) if is_moving else _idle_anim
			if target_anim != &"" and anim_player.current_animation != target_anim:
				anim_player.play(target_anim, 0.2)
			if is_crouching:
				if on_floor and is_moving:
					var anim_len := anim_player.get_animation(&"crouch/crouch_fwd").length
					var step_freq := walk_bob_frequency * maxf(current_speed_scale, 0.5)
					anim_player.speed_scale = (anim_len * 0.5) * (step_freq / PI)
				else:
					anim_player.speed_scale = 1.0
			else:
				anim_player.speed_scale = current_speed_scale if on_floor and is_moving else 1.0
	_target_run_cam_z = -run_camera_forward_offset if (on_floor and is_running) else 0.0
	if on_floor and horizontal_speed > 0.2:
		var bob_freq := run_bob_frequency if is_running else walk_bob_frequency
		var bob_amp_y := run_bob_amplitude_y if is_running else walk_bob_amplitude_y
		var bob_amp_x := run_bob_amplitude_x if is_running else walk_bob_amplitude_x
		var prev_step_index := int(floor(_bob_phase / PI))
		_bob_phase += delta * bob_freq * maxf(current_speed_scale, 0.5)
		var next_step_index := int(floor(_bob_phase / PI))
		if next_step_index != prev_step_index:
			_play_footstep_sound()
		_target_bob_offset = Vector3(
			cos(_bob_phase) * bob_amp_x,
			-0.5 * (1.0 + cos(_bob_phase * 2.0)) * bob_amp_y,
			0.0
		)
	else:
		_target_bob_offset = Vector3.ZERO
		if _bob_offset.length() < 0.002:
			_bob_phase = PI * 0.65


func _setup_footstep_audio() -> void:
	if footstep_audio == null:
		footstep_audio = AudioStreamPlayer3D.new()
		footstep_audio.name = "FootstepAudio"
		footstep_audio.position = Vector3(0.0, 0.05, 0.0)
		footstep_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		add_child(footstep_audio)
	footstep_audio.bus = &"SFX"
	if surface_raycast == null:
		surface_raycast = RayCast3D.new()
		surface_raycast.name = "SurfaceRayCast"
		surface_raycast.position = Vector3(0.0, 0.5, 0.0)
		surface_raycast.target_position = Vector3(0.0, -1.2, 0.0)
		surface_raycast.enabled = true
		surface_raycast.exclude_parent = true
		surface_raycast.collide_with_areas = false
		surface_raycast.collide_with_bodies = true
		add_child(surface_raycast)
	surface_raycast.add_exception(self)

	if wood_step_stream == null:
		wood_step_stream = _create_wood_step_stream(0.070, 215.0, 160.0, 1337)
	if carpet_step_stream == null:
		carpet_step_stream = _create_carpet_step_stream(0.090, 2727)
	if tile_step_stream == null:
		tile_step_stream = _create_tile_step_sfx()
	if metal_step_stream == null:
		metal_step_stream = _create_metal_step_sfx()
	if _seat_audio == null:
		_seat_audio = AudioStreamPlayer3D.new()
		_seat_audio.name = "SeatAudio"
		_seat_audio.position = Vector3(0.0, 0.5, 0.0)
		_seat_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		_seat_audio.bus = &"SFX"
		add_child(_seat_audio)
	if sit_sound == null:
		sit_sound = _create_seat_sfx_stream(true)
	if stand_sound == null:
		stand_sound = _create_seat_sfx_stream(false)


func _setup_foot_rays() -> void:
	if skeleton:
		_left_foot_idx = skeleton.find_bone("LeftFoot")
		_right_foot_idx = skeleton.find_bone("RightFoot")
		_left_toes_idx = skeleton.find_bone("LeftToes")
		_right_toes_idx = skeleton.find_bone("RightToes")
	for ray in [foot_ray_left, foot_ray_right]:
		if ray:
			ray.enabled = true
			ray.exclude_parent = true
			ray.add_exception(self)


func _update_foot_raycasts() -> void:
	if skeleton == null:
		return
	_update_foot_ray(foot_ray_left, _left_foot_idx, _left_toes_idx)
	_update_foot_ray(foot_ray_right, _right_foot_idx, _right_toes_idx)


func _update_foot_ray(ray: RayCast3D, foot_idx: int, toes_idx: int) -> void:
	if ray == null or foot_idx < 0:
		return
	var foot_world := skeleton.to_global(skeleton.get_bone_global_pose(foot_idx).origin)
	var sample_xz := foot_world
	if toes_idx >= 0:
		var toes_world := skeleton.to_global(skeleton.get_bone_global_pose(toes_idx).origin)
		sample_xz = foot_world.lerp(toes_world, 0.45)
	ray.global_position = Vector3(sample_xz.x, maxf(foot_world.y, global_position.y) + 0.30, sample_xz.z)
	ray.force_raycast_update()


func _setup_interact_ray() -> void:
	if interact_prompt_label == null:
		interact_prompt_label = get_node_or_null("InteractHUD/InteractPromptLabel") as Label
	if interact_ray:
		interact_ray.enabled = true
		interact_ray.exclude_parent = true
		interact_ray.add_exception(self)
	_set_interact_prompt_visible(false)
	if interact_prompt_box:
		interact_prompt_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if interact_prompt_label:
		interact_prompt_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_resolve_talk_area()


func _set_interact_prompt_visible(vis: bool) -> void:
	if interact_prompt_box != null:
		interact_prompt_box.visible = vis
	elif interact_prompt_label != null:
		interact_prompt_label.visible = vis


func _resolve_talk_area() -> Node:
	if _talk_area != null and is_instance_valid(_talk_area):
		return _talk_area
	var current := get_tree().current_scene
	if current == null:
		return null
	_talk_area = current.find_child("TalkArea", true, false)
	if _talk_area is CollisionObject3D and interact_ray:
		interact_ray.add_exception(_talk_area as CollisionObject3D)
	return _talk_area


func _is_dialogue_open() -> bool:
	var ta := _resolve_talk_area()
	if ta != null and bool(ta.get("is_talking")):
		return true
	var current := get_tree().current_scene
	if current:
		var dp := current.get_node_or_null("UI/DialogPanel") as Control
		if dp != null and dp.visible:
			return true
	return false


func _is_talk_area_blocking() -> bool:
	var ta := _resolve_talk_area()
	if ta == null:
		return false
	return bool(ta.get("is_talking"))


func _update_interaction_detection() -> void:
	var is_fpp := _camera_mode == CameraMode.FPP
	var dialogue_open := ui_locked or dialogue_locked or _is_dialogue_open()
	var talk_priority := _is_talk_area_blocking()

	var detected: Node = null
	if is_fpp and not _is_waking_intro and not is_dead and not dialogue_open and not talk_priority and interact_ray and interact_ray.enabled:
		interact_ray.force_raycast_update()
		if interact_ray.is_colliding():
			detected = _find_interactable(interact_ray.get_collider())

	_current_interactable = detected

	if crosshair_dot:
		crosshair_dot.visible = not _is_waking_intro and not dialogue_open and not is_dead
		crosshair_dot.modulate = Color(1.0, 1.0, 1.0, 1.0)

	var is_npc_talk := (detected != null and detected == _resolve_talk_area())
	if interact_prompt_label:
		if detected != null and not is_npc_talk:
			var raw_prompt: Variant = detected.get("prompt_text")
			var p_text := "" if raw_prompt == null else str(raw_prompt)
			if p_text == "":
				p_text = "Zjedz" if detected is FoodPropMesh else "Zbadaj"
			var formatted := p_text if interact_prompt_box != null else ("[E] %s" % p_text)
			if interact_prompt_label.text != formatted:
				interact_prompt_label.text = formatted
			_set_interact_prompt_visible(true)
		else:
			_set_interact_prompt_visible(false)


func _find_interactable(hit_obj: Object) -> Node:
	if not (hit_obj is Node):
		return null
	var hit_node := hit_obj as Node
	if hit_node.has_method("interact"):
		return hit_node
	for child in hit_node.get_children():
		if child.has_method("interact"):
			return child
	var cur := hit_node.get_parent()
	var steps := 0
	while cur != null and steps < 3:
		if cur.name == "Room" or cur.name == "Furniture" or cur.name == "Structure":
			break
		if cur.has_method("interact"):
			return cur
		if hit_node.is_in_group(&"npc"):
			var npc_talk := cur.get_node_or_null("TalkArea")
			if npc_talk != null and npc_talk.has_method("interact"):
				return npc_talk
		cur = cur.get_parent()
		steps += 1
	return null


static func classify_surface(collider: Object, world_pos: Vector3) -> String:
	if collider is Node:
		var node := collider as Node
		for candidate in [node, node.get_parent()]:
			if candidate == null:
				continue
			if candidate.has_meta("surface_type"):
				var meta_val := str(candidate.get_meta("surface_type")).strip_edges().to_lower()
				if meta_val != "":
					return meta_val
			if candidate.is_in_group(&"surface_carpet"):
				return "carpet"
			if candidate.is_in_group(&"surface_tile"):
				return "tile"
			if candidate.is_in_group(&"surface_metal"):
				return "metal"
			for group_name in candidate.get_groups():
				var group_str := str(group_name)
				if group_str.begins_with("surface_"):
					var gtype := group_str.trim_prefix("surface_").to_lower()
					if gtype != "wood":
						return gtype
			var lower_name := String(candidate.name).to_lower()
			if lower_name.contains("metal") or lower_name.contains("steel") or lower_name.contains("iron") or lower_name.contains("grate"):
				return "metal"
			if lower_name.contains("tile") or lower_name.contains("ceramic") or lower_name.contains("porcelain") or lower_name.contains("tray") or lower_name.contains("polygonroom"):
				return "tile"
			if candidate is GeometryInstance3D:
				var mat: Material = (candidate as GeometryInstance3D).material_override
				if mat == null and candidate is CSGPrimitive3D:
					mat = (candidate as CSGPrimitive3D).get("material") as Material
				if mat != null:
					var mat_key := (String(mat.resource_name) + " " + String(mat.resource_path)).to_lower()
					if mat_key.contains("metal") or mat_key.contains("steel") or mat_key.contains("iron") or mat_key.contains("grate"):
						return "metal"
					if mat_key.contains("tile") or mat_key.contains("ceramic") or mat_key.contains("porcelain"):
						return "tile"
	# Strefa łazienki (PolygonRoom, tylko parter) — dywanik BathMat został już wyłapany wyżej jako "carpet".
	if world_pos.y < 2.8 and world_pos.x >= 3.20 and world_pos.x <= 8.45 and world_pos.z >= -9.55 and world_pos.z <= -3.65:
		return "tile"
	return "wood"


func _detect_surface_type() -> String:
	if surface_raycast == null:
		return "wood"
	surface_raycast.force_raycast_update()
	if not surface_raycast.is_colliding():
		return classify_surface(null, global_position)
	return classify_surface(surface_raycast.get_collider(), global_position)


func _play_footstep_sound() -> void:
	if footstep_audio == null:
		return
	var surface := _detect_surface_type()
	var stream_to_play: AudioStream = wood_step_stream
	var vol_db: float = wood_volume_db
	match surface:
		"carpet":
			stream_to_play = carpet_step_stream
			vol_db = carpet_volume_db
		"tile":
			stream_to_play = tile_step_stream
			vol_db = tile_volume_db
		"metal":
			stream_to_play = metal_step_stream
			vol_db = metal_volume_db
	if stream_to_play == null:
		return
	footstep_audio.stream = stream_to_play
	footstep_audio.volume_db = vol_db
	if is_crouching:
		footstep_audio.volume_db -= 12.0
	footstep_audio.pitch_scale = randf_range(step_pitch_min, step_pitch_max)
	footstep_audio.play()


func _create_wood_step_stream(duration: float, start_freq: float, end_freq: float, seed_val: int) -> AudioStreamWAV:
	var sample_rate := 44100
	var sample_count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val

	var attack_samples := maxi(int(sample_rate * 0.002), 1)
	var release_samples := maxi(int(sample_rate * 0.005), 1)
	var phase := 0.0
	var phase_body := 0.0
	var lp_noise := 0.0
	var max_abs := 0.0001

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(sample_count)
		var dt := 1.0 / float(sample_rate)

		var freq := lerpf(start_freq, end_freq, minf(norm_t * 1.6, 1.0))
		phase += TAU * freq * dt
		phase_body += TAU * (freq * 0.56) * dt

		var knock := sin(phase) * exp(-t * 58.0) * 0.78 + sin(phase_body) * exp(-t * 46.0) * 0.35
		lp_noise = lerpf(lp_noise, rng.randf_range(-1.0, 1.0), 0.16)
		var noise_part := lp_noise * exp(-t * 95.0) * 0.14

		var fade := 1.0
		if i < attack_samples:
			fade = float(i) / float(attack_samples)
		elif i > sample_count - release_samples:
			fade = float(sample_count - i) / float(release_samples)

		var val := (knock + noise_part) * fade
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))

	return _encode_mono_wav(samples, sample_rate, 0.85 / max_abs)


func _create_carpet_step_stream(duration: float, seed_val: int) -> AudioStreamWAV:
	var sample_rate := 44100
	var sample_count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	var rng := RandomNumberGenerator.new()
	rng.seed = seed_val

	var attack_samples := maxi(int(sample_rate * 0.010), 1)
	var release_samples := maxi(int(sample_rate * 0.014), 1)
	var lp1 := 0.0
	var lp2 := 0.0
	var max_abs := 0.0001

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(sample_count)

		lp1 = lerpf(lp1, rng.randf_range(-1.0, 1.0), 0.14)
		lp2 = lerpf(lp2, lp1, 0.14)

		var shape := pow(sin(PI * norm_t), 0.75) * exp(-t * 16.0)
		var fade := 1.0
		if i < attack_samples:
			fade = float(i) / float(attack_samples)
		elif i > sample_count - release_samples:
			fade = float(sample_count - i) / float(release_samples)

		var val := lp2 * shape * fade
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))

	return _encode_mono_wav(samples, sample_rate, 0.85 / max_abs)


func _create_tile_step_sfx() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.065
	var sample_count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	var rng := RandomNumberGenerator.new()
	rng.seed = 4242
	var echo_delay := int(sample_rate * 0.018)
	var phase := 0.0
	var prev_noise := 0.0
	var max_abs := 0.0001

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var dt := 1.0 / float(sample_rate)
		var freq := lerpf(1150.0, 680.0, minf(t * 28.0, 1.0))
		phase += TAU * freq * dt
		var click := sin(phase) * exp(-t * 105.0) * 0.72 + sin(phase * 1.9) * exp(-t * 140.0) * 0.30
		var raw_n := rng.randf_range(-1.0, 1.0)
		var hp_n := (raw_n - prev_noise) * 0.5
		prev_noise = raw_n
		var val := click + hp_n * exp(-t * 150.0) * 0.32
		if i >= echo_delay:
			val += samples[i - echo_delay] * 0.22
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))

	return _encode_mono_wav(samples, sample_rate, 0.85 / max_abs)


func _create_metal_step_sfx() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.13
	var sample_count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)

	var rng := RandomNumberGenerator.new()
	rng.seed = 8181
	var p1 := 0.0
	var p2 := 0.0
	var p3 := 0.0
	var prev_n := 0.0
	var max_abs := 0.0001

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var dt := 1.0 / float(sample_rate)
		p1 += TAU * 485.0 * dt
		p2 += TAU * 1090.0 * dt
		p3 += TAU * 1740.0 * dt
		var ring := sin(p1) * exp(-t * 32.0) * 0.50 + sin(p2) * exp(-t * 48.0) * 0.35 + sin(p3) * exp(-t * 68.0) * 0.22
		var raw_n := rng.randf_range(-1.0, 1.0)
		var scrape := (raw_n - prev_n) * exp(-t * 90.0) * 0.24
		prev_n = raw_n
		var fade := 1.0 if i > 40 else float(i) / 40.0
		if i > sample_count - 400:
			fade *= float(sample_count - i) / 400.0
		var val := (ring + scrape) * fade
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))

	return _encode_mono_wav(samples, sample_rate, 0.85 / max_abs)


func _encode_mono_wav(samples: PackedFloat32Array, sample_rate: int, gain: float) -> AudioStreamWAV:
	var sample_count := samples.size()
	var data := PackedByteArray()
	data.resize(sample_count * 2)
	for i in range(sample_count):
		var s := clampf(samples[i] * gain, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(s * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav


## Ustawia poziom krwi na ubraniach i skórze modelu gracza (0.0..1.0).
func set_clothing_blood(amount: float) -> void:
	if player_model and player_model.has_method("set_blood_amount"):
		player_model.call("set_blood_amount", clampf(amount, 0.0, 1.0), true, true)


func _cycle_test_blood() -> void:
	if _manual_blood_amount < 0.1:
		_manual_blood_amount = 0.52
	elif _manual_blood_amount < 0.6:
		_manual_blood_amount = 0.68
	else:
		_manual_blood_amount = 0.0
	set_clothing_blood(_manual_blood_amount)
	print("[Player] Krew (ubrania/skóra): %.2f" % _manual_blood_amount)


func _setup_lighter() -> void:
	var attach: Node3D = fpp_camera if fpp_camera != null else head
	if attach == null:
		return

	# Cel dla prawej dłoni gracza w FPP (top_level = true, żeby przycięty pitch nie był nadpisywany przez FPPCamera).
	_lighter_target = Node3D.new()
	_lighter_target.name = "LighterHandTarget"
	_lighter_target.top_level = true
	_lighter_target.position = lighter_hand_target_offset
	attach.add_child(_lighter_target)

	var parent_node: Node3D = attach
	var hand_bone_name := ""
	if skeleton != null:
		if skeleton.find_bone("RightHand") >= 0:
			hand_bone_name = "RightHand"
		elif skeleton.find_bone("J_Bip_R_Hand") >= 0:
			hand_bone_name = "J_Bip_R_Hand"
	if skeleton != null and hand_bone_name != "":
		var bone_att := skeleton.get_node_or_null("HandHolder") as BoneAttachment3D
		if bone_att == null:
			bone_att = BoneAttachment3D.new()
			bone_att.name = "HandHolder"
			bone_att.bone_name = hand_bone_name
			skeleton.add_child(bone_att)
		parent_node = bone_att

		_lighter_arm_mod = SkeletonModifier3D.new()
		_lighter_arm_mod.name = "LighterArmModifier3D"
		_lighter_arm_mod.set_script(_LighterArmModifierScript)
		_lighter_arm_mod.set("target_node", _lighter_target)
		_lighter_arm_mod.set("pole_ref_node", self)
		_lighter_arm_mod.influence = 0.0
		_lighter_arm_mod.active = true
		skeleton.add_child(_lighter_arm_mod)

	_lighter_rig = Node3D.new()
	_lighter_rig.name = "LighterRig"
	# Klasyczne podpięcie jako dziecko HandHolder — dziedziczy pozycję i obrót dłoni w każdej pozie.
	_lighter_rig.top_level = false
	_lighter_rig.position = lighter_offset
	_lighter_rig.rotation_degrees = lighter_rotation
	_lighter_rig.visible = false
	parent_node.add_child(_lighter_rig)

	# Węzeł LighterModel (skala 1.0, żeby cząsteczki płomienia nie malały przy zmianie lighter_scale).
	_lighter_model = Node3D.new()
	_lighter_model.name = "LighterModel"
	_lighter_rig.add_child(_lighter_model)

	# Gotowy model zapalniczki res://models/props/a_lighter.glb (skala 0.012 ≈ 6.1 cm wysokości).
	_lighter_mesh = _LighterScene.instantiate() as Node3D
	if _lighter_mesh != null:
		_lighter_mesh.name = "LighterGLB"
		_lighter_mesh.scale = Vector3.ONE * lighter_scale
		_lighter_mesh.visible = true
		for mi in _lighter_mesh.find_children("*", "MeshInstance3D", true, false):
			var mesh_node := mi as MeshInstance3D
			mesh_node.layers = 1
			mesh_node.visible = (String(mesh_node.name) != "Plane")
			mesh_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		_lighter_model.add_child(_lighter_mesh)

	# Mały płomień (GPUParticles3D) jako dziecko LighterModel — local_coords = false + pionowy kierunek w świecie.
	_lighter_flame = GPUParticles3D.new()
	_lighter_flame.name = "LighterFlame"
	_lighter_flame.position = flame_offset
	_lighter_flame.local_coords = false
	_lighter_flame.emitting = false
	_lighter_flame.amount = 14
	_lighter_flame.lifetime = 0.26
	var pmat := ParticleProcessMaterial.new()
	pmat.direction = Vector3(0.0, 1.0, 0.0)
	pmat.spread = 8.0
	pmat.initial_velocity_min = 0.14
	pmat.initial_velocity_max = 0.22
	pmat.gravity = Vector3(0.0, 0.65, 0.0)
	pmat.scale_min = 0.6
	pmat.scale_max = 1.15
	_lighter_flame.process_material = pmat
	var flame_mesh := SphereMesh.new()
	flame_mesh.radius = 0.009
	flame_mesh.height = 0.022
	var flame_mat := StandardMaterial3D.new()
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.albedo_color = Color(1.0, 0.72, 0.22, 0.88)
	flame_mesh.material = flame_mat
	_lighter_flame.draw_pass_1 = flame_mesh
	_lighter_model.add_child(_lighter_flame)

	# Ciepłe źródło światła zapalniczki jako dziecko LighterModel tuż nad knotem.
	_lighter_light = OmniLight3D.new()
	_lighter_light.name = "LighterLight"
	_lighter_light.position = flame_offset + Vector3(0.0, 0.036, 0.0)
	_lighter_light.light_color = lighter_light_color
	_lighter_light.light_energy = 0.0
	_lighter_light.omni_range = lighter_omni_range
	_lighter_light.omni_attenuation = 1.4
	_lighter_light.shadow_enabled = true
	_lighter_light.shadow_bias = 0.02
	_lighter_model.add_child(_lighter_light)

	_lighter_audio = AudioStreamPlayer.new()
	_lighter_audio.name = "LighterAudio"
	_lighter_audio.bus = &"SFX"
	_lighter_audio.volume_db = lighter_audio_volume_db
	if lighter_flick_sound == null:
		lighter_flick_sound = _create_lighter_flick_sfx()
	_lighter_audio.stream = lighter_flick_sound
	add_child(_lighter_audio)


func toggle_lighter() -> void:
	set_lighter_on(not _lighter_on)


func set_lighter_on(on: bool) -> void:
	if _lighter_rig == null:
		return
	_lighter_on = on
	if _lighter_audio != null and _lighter_audio.stream != null:
		_lighter_audio.pitch_scale = randf_range(0.95, 1.06) if on else randf_range(0.82, 0.90)
		_lighter_audio.play()
	if _lighter_fade_tween and _lighter_fade_tween.is_valid():
		_lighter_fade_tween.kill()
	if on:
		_lighter_rig.visible = true
		if _lighter_flame != null:
			_lighter_flame.emitting = true
		_lighter_fade_tween = create_tween()
		_lighter_fade_tween.parallel().tween_property(self, "_lighter_base_energy_factor", 1.0, 0.14)
		if _lighter_arm_mod != null:
			_lighter_fade_tween.parallel().tween_property(_lighter_arm_mod, "influence", 1.0, 0.22)
	else:
		if _lighter_flame != null:
			_lighter_flame.emitting = false
		_lighter_fade_tween = create_tween()
		_lighter_fade_tween.parallel().tween_property(self, "_lighter_base_energy_factor", 0.0, 0.18)
		if _lighter_arm_mod != null:
			_lighter_fade_tween.parallel().tween_property(_lighter_arm_mod, "influence", 0.0, 0.24)
		_lighter_fade_tween.tween_callback(func():
			if not _lighter_on and _lighter_rig != null:
				_lighter_rig.visible = false
		)


func _update_lighter(delta: float) -> void:
	if _lighter_rig == null or _lighter_light == null:
		return
	if is_dead and _lighter_on:
		set_lighter_on(false)
	var active := _lighter_on or _lighter_base_energy_factor > 0.01
	_lighter_rig.visible = active
	if _lighter_arm_mod != null:
		_lighter_arm_mod.set("hand_lock_weight", hand_lock_weight)
		_lighter_arm_mod.set("hand_max_tilt_deg", hand_max_tilt_deg)
		var eff_pole := lighter_elbow_pole_standing.lerp(lighter_elbow_pole_crouch, _lighter_crouch_blend)
		_lighter_arm_mod.set("elbow_pole_local", eff_pole)
	_lighter_crouch_blend = move_toward(_lighter_crouch_blend, 1.0 if is_crouching else 0.0, delta * 8.0)
	if _lighter_target != null and head != null:
		# Przy kucaniu przybliż cel bliżej barku, żeby 2-kościowe IK nie wykręcało ramienia na limicie zasięgu.
		var cam_ref: Node3D = fpp_camera if fpp_camera != null else head
		var eff_offset := lighter_hand_target_offset + lighter_crouch_target_offset * _lighter_crouch_blend
		_lighter_target.global_position = cam_ref.to_global(eff_offset)
		_lighter_target.global_basis = cam_ref.global_transform.basis
	# Zapamiętuj bazową pozę prawej ręki wyłącznie podczas spokojnego idle (przed zapaleniem).
	if not _lighter_on and _lighter_arm_mod != null and skeleton != null and is_on_floor() and not is_crouching:
		if Vector2(velocity.x, velocity.z).length() < 0.08 and _lighter_arm_mod.has_method("capture_idle_pose"):
			_lighter_arm_mod.call("capture_idle_pose", skeleton)
	if active:
		# Lokalne ustawienie wewnątrz HandHolder — dziedziczy pozycję i obrót dłoni w każdej pozie.
		_lighter_rig.position = lighter_offset
		_lighter_rig.rotation_degrees = lighter_rotation
		if _lighter_mesh != null:
			_lighter_mesh.scale = Vector3.ONE * lighter_scale
		if _lighter_flame != null:
			_lighter_flame.position = flame_offset
			_lighter_flame.global_basis = Basis.IDENTITY
		_lighter_light.position = flame_offset + Vector3(0.0, 0.036, 0.0)
	if _lighter_base_energy_factor <= 0.001:
		_lighter_light.light_energy = 0.0
		return
	_lighter_time += delta
	var flicker := 1.0 + sin(_lighter_time * 13.7) * 0.12 + sin(_lighter_time * 29.3) * 0.07
	_lighter_light.light_color = lighter_light_color
	_lighter_light.omni_range = lighter_omni_range
	_lighter_light.light_energy = lighter_energy * _lighter_base_energy_factor * flicker


func _create_lighter_flick_sfx() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.14
	var sample_count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(sample_count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 6161
	var p := 0.0
	var lp := 0.0
	var max_abs := 0.0001
	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var dt := 1.0 / float(sample_rate)
		p += TAU * 2850.0 * dt
		# Metaliczny klik krzesiwa na początku + krótkie syknięcie gazu.
		var click := sin(p) * exp(-t * 160.0) * 0.75
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.35)
		var puff := lp * exp(-maxf(t - 0.025, 0.0) * 32.0) * (0.45 if t >= 0.02 else 0.0)
		var val := click + puff
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_mono_wav(samples, sample_rate, 0.85 / max_abs)


func _cycle_elbow_pole_preset() -> void:
	const PRESETS: Array[Vector3] = [
		Vector3(0.65, -0.55, 0.45), # domyślny (kucanie)
		Vector3(0.90, -0.30, 0.35), # szerzej w prawo
		Vector3(0.45, -0.85, 0.30), # niżej (jak stanie)
		Vector3(0.55, -0.20, 0.80), # mocniej do tyłu
		Vector3(0.25, -0.60, 0.65), # bliżej ciała i do tyłu
	]
	_elbow_preset_idx = (_elbow_preset_idx + 1) % PRESETS.size()
	var chosen := PRESETS[_elbow_preset_idx]
	if is_crouching:
		lighter_elbow_pole_crouch = chosen
		print("[Lighter Pole][Crouch %d/%d] lighter_elbow_pole_crouch=%s | lighter_crouch_target_offset=%s" % [
			_elbow_preset_idx + 1, PRESETS.size(), str(lighter_elbow_pole_crouch), str(lighter_crouch_target_offset)
		])
	else:
		lighter_elbow_pole_standing = chosen
		print("[Lighter Pole][Stand %d/%d] lighter_elbow_pole_standing=%s | lighter_hand_target_offset=%s" % [
			_elbow_preset_idx + 1, PRESETS.size(), str(lighter_elbow_pole_standing), str(lighter_hand_target_offset)
		])


func _update_shower_blood_wash(delta: float) -> void:
	if is_dead or _is_waking_intro:
		return
	var in_shower := global_position.y < 2.8 and global_position.x >= 3.0 and global_position.x <= 4.4 and global_position.z <= -8.35 and global_position.z >= -9.65
	if not in_shower:
		return
	var ta := _resolve_talk_area()
	var npc := ta.get_parent() if ta != null else null
	if npc == null or not bool(npc.get("shower_active")):
		return
	var cur_blood := get_blood_amount()
	if cur_blood <= 0.001:
		return
	var next_blood := maxf(cur_blood - shower_blood_wash_rate * delta, 0.0)
	_manual_blood_amount = next_blood
	set_clothing_blood(next_blood)


func get_blood_amount() -> float:
	if player_model and player_model.has_method("get_blood_amount"):
		return float(player_model.call("get_blood_amount"))
	return _manual_blood_amount


func collect_card(card_data: Dictionary) -> void:
	var cid := str(card_data.get("id", "")).strip_edges()
	if cid.is_empty():
		return
	if has_collected_card(cid):
		return
	collected_cards.append(card_data.duplicate())
	var inv_hud := get_node_or_null("CardInventoryHUD")
	if inv_hud and inv_hud.has_method("refresh"):
		inv_hud.call("refresh")


func has_collected_card(card_id: String) -> bool:
	for item in collected_cards:
		if str(item.get("id", "")) == card_id:
			return true
	return false


func get_collected_cards() -> Array[Dictionary]:
	return collected_cards


func collect_item(item_data: Dictionary) -> void:
	collect_card(item_data)


func has_collected_item(item_id: String) -> bool:
	return has_collected_card(item_id)


func show_pickup_toast(message: String, hold_seconds: float = 2.6, fade_seconds: float = 0.45, custom_sound: AudioStream = null, volume_db: float = -10.0) -> void:
	var tree := get_tree()
	if tree == null:
		return
	var host := tree.current_scene if tree.current_scene != null else tree.root
	if host == null:
		return

	var toast_layer := host.get_node_or_null("CardPickupToastLayer") as CanvasLayer
	if toast_layer == null:
		toast_layer = CanvasLayer.new()
		toast_layer.name = "CardPickupToastLayer"
		toast_layer.layer = 18
		host.add_child(toast_layer)

	var toast_panel := toast_layer.get_node_or_null("PickupToastPanel") as PanelContainer
	var toast_label: Label
	if toast_panel == null:
		toast_panel = PanelContainer.new()
		toast_panel.name = "PickupToastPanel"
		toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		toast_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		toast_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
		toast_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
		toast_panel.offset_left = -270.0
		toast_panel.offset_top = -76.0
		toast_panel.offset_right = -24.0
		toast_panel.offset_bottom = -24.0

		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.06, 0.07, 0.14, 0.88)
		style.border_width_left = 2
		style.border_width_top = 2
		style.border_width_right = 2
		style.border_width_bottom = 2
		style.border_color = Color(0.45, 0.56, 0.85, 0.72)
		style.set_corner_radius_all(10)
		style.content_margin_left = 18.0
		style.content_margin_top = 10.0
		style.content_margin_right = 18.0
		style.content_margin_bottom = 10.0
		toast_panel.add_theme_stylebox_override("panel", style)

		toast_label = Label.new()
		toast_label.name = "ToastLabel"
		toast_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		toast_label.add_theme_color_override("font_color", Color(0.93, 0.96, 1.0, 1.0))
		toast_label.add_theme_font_size_override("font_size", 18)
		toast_panel.add_child(toast_label)
		toast_layer.add_child(toast_panel)
	else:
		toast_label = toast_panel.get_node_or_null("ToastLabel") as Label

	if toast_label:
		toast_label.text = message

	var sfx_player := toast_layer.get_node_or_null("CardPickupAudio") as AudioStreamPlayer
	if sfx_player == null:
		sfx_player = AudioStreamPlayer.new()
		sfx_player.name = "CardPickupAudio"
		sfx_player.bus = &"SFX"
		toast_layer.add_child(sfx_player)
	sfx_player.bus = &"SFX"
	sfx_player.volume_db = volume_db
	sfx_player.stream = custom_sound if custom_sound != null else _create_pickup_sfx_stream()
	sfx_player.play()

	if toast_panel.has_meta("active_tween"):
		var old_tw: Variant = toast_panel.get_meta("active_tween")
		if old_tw is Tween and (old_tw as Tween).is_valid():
			(old_tw as Tween).kill()

	toast_panel.visible = true
	toast_panel.modulate = Color(1.0, 1.0, 1.0, 0.0)
	var tw := toast_panel.create_tween()
	toast_panel.set_meta("active_tween", tw)
	tw.tween_property(toast_panel, "modulate:a", 1.0, 0.15)
	tw.tween_interval(maxf(hold_seconds, 0.5))
	tw.tween_property(toast_panel, "modulate:a", 0.0, maxf(fade_seconds, 0.1))
	tw.tween_callback(func() -> void:
		if is_instance_valid(toast_panel):
			toast_panel.visible = false
	)


func _create_pickup_sfx_stream() -> AudioStreamWAV:
	var sample_rate := 44100
	var duration := 0.14
	var sample_count := int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(sample_count * 2)

	for i in range(sample_count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(sample_count)
		var env := exp(-norm_t * 6.5) * minf(norm_t * 18.0, 1.0)
		var freq := 660.0 if norm_t < 0.4 else 880.0
		var wave := sin(TAU * freq * t) * 0.7 + sin(TAU * freq * 1.5 * t) * 0.25
		var sample := clampf(wave * env * 0.7, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(sample * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_DISABLED
	wav.data = data
	return wav


func play_sleep_transition(on_dark_callback: Callable, fade_out_sec: float = 0.65, black_hold_sec: float = 0.30, fade_in_sec: float = 0.75) -> bool:
	if _is_sleeping_transition or _is_waking_intro or is_dead or _is_respawning or ui_locked or dialogue_locked:
		return false
	_is_sleeping_transition = true
	set_ui_locked(true)
	if _sleep_seq_tween and _sleep_seq_tween.is_valid():
		_sleep_seq_tween.kill()

	_sleep_seq_tween = create_tween()
	if fade_overlay:
		fade_overlay.modulate.a = 0.0
		_sleep_seq_tween.tween_property(fade_overlay, "modulate:a", 1.0, maxf(fade_out_sec, 0.05)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if on_dark_callback.is_valid():
		_sleep_seq_tween.tween_callback(on_dark_callback)
	_sleep_seq_tween.tween_interval(maxf(black_hold_sec, 0.05))
	if fade_overlay:
		_sleep_seq_tween.tween_property(fade_overlay, "modulate:a", 0.0, maxf(fade_in_sec, 0.05)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_sleep_seq_tween.tween_callback(func() -> void:
		_is_sleeping_transition = false
		set_ui_locked(false)
	)
	return true


func _setup_blood_puddle() -> void:
	if blood_puddle_decal == null:
		return
	blood_puddle_decal.top_level = true
	blood_puddle_decal.visible = false
	blood_puddle_decal.cull_mask = 1
	blood_puddle_decal.upper_fade = 0.0
	blood_puddle_decal.lower_fade = 0.0
	blood_puddle_decal.normal_fade = 0.0
	if blood_puddle_texture != null:
		blood_puddle_decal.texture_albedo = blood_puddle_texture
	elif blood_puddle_decal.texture_albedo == null:
		blood_puddle_texture = _create_blood_puddle_texture()
		blood_puddle_decal.texture_albedo = blood_puddle_texture


func _spawn_blood_puddle() -> void:
	if blood_puddle_decal == null:
		return
	_setup_blood_puddle()
	_kill_blood_puddle_tween()

	var hips_pos := _get_current_hips_world_pos()
	blood_puddle_decal.global_position = Vector3(hips_pos.x, blood_puddle_y, hips_pos.z)
	blood_puddle_decal.rotation = Vector3(0.0, randf_range(0.0, TAU), 0.0)
	blood_puddle_decal.size = Vector3(blood_puddle_start_size, blood_puddle_depth, blood_puddle_start_size)
	blood_puddle_decal.modulate = Color(1.0, 1.0, 1.0, 0.0)
	blood_puddle_decal.visible = true

	_blood_puddle_tween = create_tween()
	_blood_puddle_tween.parallel().tween_property(blood_puddle_decal, "modulate:a", 1.0, 0.25)
	_blood_puddle_tween.parallel().tween_property(
		blood_puddle_decal,
		"size",
		Vector3(blood_puddle_end_size, blood_puddle_depth, blood_puddle_end_size),
		maxf(blood_puddle_grow_duration, 0.1)
	).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


func _hide_blood_puddle() -> void:
	_kill_blood_puddle_tween()
	if blood_puddle_decal:
		blood_puddle_decal.visible = false
		blood_puddle_decal.modulate = Color(1.0, 1.0, 1.0, 0.0)


func _kill_blood_puddle_tween() -> void:
	if _blood_puddle_tween and _blood_puddle_tween.is_valid():
		_blood_puddle_tween.kill()


func _create_blood_puddle_texture() -> ImageTexture:
	var res := 128
	var center := float(res - 1) * 0.5
	var img := Image.create(res, res, false, Image.FORMAT_RGBA8)

	for y in range(res):
		for x in range(res):
			var dx := (float(x) - center) / center
			var dy := (float(y) - center) / center
			var r := sqrt(dx * dx + dy * dy)
			var theta := atan2(dy, dx)
			var edge := 0.72 + 0.13 * sin(theta * 3.0 + 0.6) + 0.09 * cos(theta * 5.0 - 1.1) + 0.05 * sin(theta * 9.0 + 2.2)
			var norm_r := r / maxf(edge, 0.2)
			if norm_r >= 1.0:
				img.set_pixel(x, y, Color(0.35, 0.01, 0.012, 0.0))
				continue
			var falloff := 1.0 - smoothstep(0.68, 1.0, norm_r)
			var alpha := 0.94 * pow(falloff, 1.25)
			var core_t := 1.0 - smoothstep(0.0, 0.65, norm_r)
			var red := lerpf(0.54, 0.30, core_t)
			var green := lerpf(0.025, 0.008, core_t)
			var blue := lerpf(0.025, 0.010, core_t)
			img.set_pixel(x, y, Color(red, green, blue, alpha))

	return ImageTexture.create_from_image(img)


func _handle_door_push_collisions(pre_slide_vel: Vector3, wish_vel: Vector3, delta: float) -> void:
	var best_pushes: Dictionary = {}
	var horiz_pre := Vector3(pre_slide_vel.x, 0.0, pre_slide_vel.z)
	var horiz_wish := Vector3(wish_vel.x, 0.0, wish_vel.z)
	var col_count := get_slide_collision_count()
	for i in range(col_count):
		var col := get_slide_collision(i)
		if col == null:
			continue
		var door := _find_pushable_door(col.get_collider())
		if door == null:
			continue
		var n := col.get_normal()
		var horiz_n := Vector3(n.x, 0.0, n.z)
		if horiz_n.length_squared() < 0.01:
			continue
		horiz_n = horiz_n.normalized()
		var push_speed := maxf(-horiz_pre.dot(horiz_n), -horiz_wish.dot(horiz_n))
		if push_speed < 0.05:
			continue
		var did := door.get_instance_id()
		if not best_pushes.has(did) or push_speed > float(best_pushes[did]["speed"]):
			best_pushes[did] = {
				"door": door,
				"pos": col.get_position(),
				"normal": horiz_n,
				"speed": push_speed,
			}
	for did in best_pushes:
		var hit: Dictionary = best_pushes[did]
		var door_node: Node = hit["door"]
		door_node.call("apply_body_push", self, hit["pos"], hit["normal"], hit["speed"], delta)


func _find_pushable_door(collider: Object) -> Node:
	var cur := collider as Node
	if cur == null or cur.name != "DoorLeafBody":
		return null
	var hinge := cur.get_parent()
	if hinge == null:
		return null
	var door := hinge.get_parent()
	if door != null and door.has_method("apply_body_push"):
		return door
	return null



func _update_sit_head_tracking(delta: float) -> void:
	if not _track_sit_head_bone or head == null or skeleton == null or _head_bone_idx < 0:
		return
	var bone_local := to_local(skeleton.to_global(skeleton.get_bone_global_pose(_head_bone_idx).origin))
	var target_pos := Vector3(
		bone_local.x,
		bone_local.y + sit_head_offset_y,
		bone_local.z + sit_head_offset_z
	)
	if _sit_head_blend < 1.0:
		_sit_head_blend = minf(_sit_head_blend + delta / 0.18, 1.0)
		head.position = _sit_head_start_pos.lerp(target_pos, smoothstep(0.0, 1.0, _sit_head_blend))
	else:
		head.position = target_pos


func _kill_sit_yaw_tween() -> void:
	if _sit_yaw_tween and _sit_yaw_tween.is_valid():
		_sit_yaw_tween.kill()
	_sit_yaw_tween = null


func get_free_table_seat(_from_pos: Vector3 = Vector3.ZERO) -> Node3D:
	if not is_sitting:
		return null
	var ref_pos := _current_seat_point.global_position if (_current_seat_point != null and is_instance_valid(_current_seat_point)) else global_position
	var chosen_seat: Node3D = null
	var best_dist := INF
	for node in get_tree().get_nodes_in_group(&"table_seats"):
		var seat_pt := node as Node3D
		if seat_pt == null or seat_pt == _current_seat_point:
			continue
		var dist_from_player := Vector2(seat_pt.global_position.x - ref_pos.x, seat_pt.global_position.z - ref_pos.z).length()
		if dist_from_player < 0.15 or dist_from_player > 2.5:
			continue
		if dist_from_player < best_dist:
			best_dist = dist_from_player
			chosen_seat = seat_pt
	return chosen_seat


func _notify_npc_go_to_seat() -> void:
	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root == null:
		return
	var npc := scene_root.find_child("Magician", true, false) as Node3D
	if npc == null or not npc.has_method("go_to_seat"):
		return
	var chosen_seat := get_free_table_seat(npc.global_position)
	if chosen_seat != null:
		npc.call("go_to_seat", chosen_seat)


func _notify_npc_stand_up(delay_sec: float = -1.0) -> void:
	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root == null:
		return
	var npc := scene_root.find_child("Magician", true, false)
	if npc != null and npc.has_method("request_stand_up"):
		npc.call("request_stand_up", delay_sec)


func apply_saved_state(pos: Vector3, body_yaw: float, head_pitch: float, head_yaw: float) -> void:
	_kill_sit_yaw_tween()
	is_sitting = false
	is_sit_transitioning = false
	_is_sit_exiting = false
	_track_sit_head_bone = false
	_sit_head_blend = 0.0
	is_crouching = false
	_current_seat = null
	_current_seat_point = null
	_current_interactable = null
	velocity = Vector3.ZERO
	_bob_offset = Vector3.ZERO
	_target_bob_offset = Vector3.ZERO
	_run_cam_z_offset = 0.0
	_target_run_cam_z = 0.0

	if collision_shape:
		collision_shape.disabled = false
	if standing_collision:
		standing_collision.disabled = false

	global_position = pos
	rotation = Vector3(0.0, body_yaw, 0.0)
	if head:
		head.position = _head_base_pos
		head.rotation = Vector3(head_pitch, head_yaw, 0.0)
	if fpp_camera:
		fpp_camera.position = _fpp_camera_base_pos
		fpp_camera.rotation = Vector3.ZERO
	_update_eye_target()

	if anim_player:
		anim_player.active = true
		anim_player.speed_scale = 1.0
		if _idle_anim != &"" and anim_player.has_animation(_idle_anim):
			anim_player.play(_idle_anim, 0.0)
			anim_player.advance(0.0)


func enter_seat(seat: Node, seat_xform: Transform3D) -> void:
	if is_sitting or is_sit_transitioning:
		return
	_kill_sit_yaw_tween()
	is_sitting = true
	is_sit_transitioning = true
	_is_sit_exiting = false
	is_crouching = false
	_current_interactable = null
	_current_seat = seat
	_saved_pos_before_sit = global_position
	_sit_head_start_pos = head.position if head else _head_base_pos
	_sit_head_blend = 0.0
	_track_sit_head_bone = true
	velocity = Vector3.ZERO
	collision_shape.disabled = true
	global_position = seat_xform.origin
	rotation.y = seat_xform.basis.get_euler().y
	_current_seat_point = null
	if seat != null and seat.get("seat_point_path") is NodePath:
		_current_seat_point = seat.get_node_or_null(seat.get("seat_point_path")) as Node3D
	_notify_npc_go_to_seat()

	if anim_player.has_animation("sit/sitting_enter"):
		_play_seat_sound(true)
		anim_player.play("sit/sitting_enter", 0.15)
		await anim_player.animation_finished

	if not is_sitting:
		return
	if anim_player.has_animation("sit/sitting_idle"):
		anim_player.play("sit/sitting_idle", 0.2)
	is_sit_transitioning = false


func exit_seat() -> void:
	if not is_sitting or is_sit_transitioning:
		return
	is_sit_transitioning = true
	_is_sit_exiting = true

	var has_exit := anim_player.has_animation("sit/sitting_exit")
	_notify_npc_stand_up()
	if head:
		_kill_sit_yaw_tween()
		head.rotation.y = wrapf(head.rotation.y, -PI, PI)
		var exit_dur := maxf(anim_player.get_animation("sit/sitting_exit").length if has_exit else 0.5, 0.05)
		_sit_yaw_tween = create_tween()
		_sit_yaw_tween.tween_property(head, "rotation:y", 0.0, exit_dur).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	if has_exit:
		_play_seat_sound(false)
		anim_player.play("sit/sitting_exit", 0.15)
		await anim_player.animation_finished

	if not is_sitting:
		return
	_track_sit_head_bone = false
	_sit_head_blend = 0.0
	is_sitting = false
	is_sit_transitioning = false
	_is_sit_exiting = false
	_current_seat = null
	_current_seat_point = null
	if head:
		head.rotation.y = 0.0
	collision_shape.disabled = false
	global_position = _saved_pos_before_sit


func _play_seat_sound(is_sit: bool) -> void:
	if _seat_audio == null:
		return
	var st: AudioStream = sit_sound if is_sit else stand_sound
	if st == null:
		return
	_seat_audio.stream = st
	_seat_audio.volume_db = seat_audio_volume_db
	_seat_audio.pitch_scale = randf_range(0.95, 1.05)
	_seat_audio.play()


func _create_seat_sfx_stream(is_sit: bool) -> AudioStreamWAV:
	# Lekki placeholder: miękki szelest materiału i stłumione stuknięcie krzesła.
	var sample_rate := 44100
	var duration := 0.28 if is_sit else 0.24
	var count := int(sample_rate * duration)
	var samples := PackedFloat32Array()
	samples.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 4411 if is_sit else 4422
	var lp := 0.0
	var phase := 0.0
	var max_abs := 0.0001
	for i in range(count):
		var t := float(i) / float(sample_rate)
		var norm_t := float(i) / float(count)
		lp = lerpf(lp, rng.randf_range(-1.0, 1.0), 0.12)
		var freq := lerpf(110.0, 62.0, norm_t) if is_sit else lerpf(78.0, 130.0, norm_t)
		phase += TAU * freq / float(sample_rate)
		var thump := sin(phase) * exp(-t * (14.0 if is_sit else 18.0)) * 0.55
		var rustle := lp * pow(sin(PI * norm_t), 0.8) * 0.55
		var val := thump + rustle
		samples[i] = val
		max_abs = maxf(max_abs, absf(val))
	return _encode_mono_wav(samples, sample_rate, 0.8 / max_abs)
