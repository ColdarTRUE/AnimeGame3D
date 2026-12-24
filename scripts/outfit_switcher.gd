extends Node3D

const _FootAlignModifierScript = preload("res://scripts/foot_align_modifier_3d.gd")
const _PlayerScript = preload("res://scripts/player.gd")

@export var switch_key: Key = KEY_T
@export var character_label: String = "Magician"
@export var outfits: Array[MeshInstance3D] = []
@export var current_index: int = 0
@export var hidden_hat_material: Material
@export_range(0.0, 1.0, 0.05) var blood_amount: float = 0.0
@export var include_body_skin_blood: bool = true
@export var include_face_blood: bool = true
@export_range(0.0, 1.0, 0.05) var face_blood_scale: float = 0.45

const _COLORED_OUTFIT_SPECS: Array[Dictionary] = [
	{
		"node": "Body_ColoredEyebrows",
		"vrm": "res://models/Magician_colored_eyebrows.vrm",
		"update_hair": true,
		"materials": [
			"res://materials/outfits/ColoredEyebrows_Body_00_SKIN.tres",
			"res://materials/outfits/ColoredEyebrows_HairBack_00_HAIR.tres",
			"res://materials/outfits/ColoredEyebrows_Shoes_01_CLOTH.tres",
			"res://materials/outfits/ColoredEyebrows_Bottoms_01_CLOTH.tres",
			"res://materials/outfits/ColoredEyebrows_Tops_01_CLOTH_01.tres",
			"res://materials/outfits/ColoredEyebrows_Accessory_SilkHat_01_CLOTH.tres",
			"res://materials/outfits/ColoredEyebrows_Tops_01_CLOTH_02.tres",
			"res://materials/outfits/ColoredEyebrows_Tops_01_CLOTH_03.tres",
			"res://materials/outfits/ColoredEyebrows_Accessory_Tie_01_CLOTH.tres",
			"res://materials/outfits/ColoredEyebrows_Onepiece_00_CLOTH.tres",
		],
	},
	{
		"node": "Body_BaseWhiteColored",
		"vrm": "res://models/Magician_base_white_colored.vrm",
		"materials": [
			"res://materials/outfits/BaseWhiteColored_Body_00_SKIN.tres",
			"res://materials/outfits/BaseWhiteColored_HairBack_00_HAIR.tres",
		],
	},
	{
		"node": "Body_BathTowelColored",
		"vrm": "res://models/Magician_bath_towel_colored.vrm",
		"materials": [
			"res://materials/outfits/BathTowelColored_Body_00_SKIN.tres",
			"res://materials/outfits/BathTowelColored_HairBack_00_HAIR.tres",
			"res://materials/outfits/BathTowelColored_Tops_01_CLOTH.tres",
		],
	},
	{
		"node": "Body_SchoolDayColored",
		"vrm": "res://models/Magician_school_day_colored.vrm",
		"materials": [
			"res://materials/outfits/SchoolDayColored_Body_00_SKIN.tres",
			"res://materials/outfits/SchoolDayColored_HairBack_00_HAIR.tres",
			"res://materials/outfits/SchoolDayColored_Bottoms_01_CLOTH.tres",
			"res://materials/outfits/SchoolDayColored_Tops_01_CLOTH_01.tres",
			"res://materials/outfits/SchoolDayColored_Tops_01_CLOTH_02.tres",
			"res://materials/outfits/SchoolDayColored_Tops_02_CLOTH.tres",
			"res://materials/outfits/SchoolDayColored_Accessory_Tie_01_CLOTH.tres",
			"res://materials/outfits/SchoolDayColored_Shoes_01_CLOTH.tres",
		],
	},
]

const _VRM_TO_HUMANOID_BONE_MAP: Dictionary = {
	"J_Bip_C_Hips": &"Hips",
	"J_Bip_C_Spine": &"Spine",
	"J_Bip_C_Chest": &"Chest",
	"J_Bip_C_UpperChest": &"UpperChest",
	"J_Bip_C_Neck": &"Neck",
	"J_Bip_C_Head": &"Head",
	"J_Adj_L_FaceEye": &"LeftEye",
	"J_Adj_R_FaceEye": &"RightEye",
	"J_Bip_L_Shoulder": &"LeftShoulder",
	"J_Bip_L_UpperArm": &"LeftUpperArm",
	"J_Bip_L_LowerArm": &"LeftLowerArm",
	"J_Bip_L_Hand": &"LeftHand",
	"J_Bip_L_Thumb1": &"LeftThumbMetacarpal",
	"J_Bip_L_Thumb2": &"LeftThumbProximal",
	"J_Bip_L_Thumb3": &"LeftThumbDistal",
	"J_Bip_L_Index1": &"LeftIndexProximal",
	"J_Bip_L_Index2": &"LeftIndexIntermediate",
	"J_Bip_L_Index3": &"LeftIndexDistal",
	"J_Bip_L_Middle1": &"LeftMiddleProximal",
	"J_Bip_L_Middle2": &"LeftMiddleIntermediate",
	"J_Bip_L_Middle3": &"LeftMiddleDistal",
	"J_Bip_L_Ring1": &"LeftRingProximal",
	"J_Bip_L_Ring2": &"LeftRingIntermediate",
	"J_Bip_L_Ring3": &"LeftRingDistal",
	"J_Bip_L_Little1": &"LeftLittleProximal",
	"J_Bip_L_Little2": &"LeftLittleIntermediate",
	"J_Bip_L_Little3": &"LeftLittleDistal",
	"J_Bip_R_Shoulder": &"RightShoulder",
	"J_Bip_R_UpperArm": &"RightUpperArm",
	"J_Bip_R_LowerArm": &"RightLowerArm",
	"J_Bip_R_Hand": &"RightHand",
	"J_Bip_R_Thumb1": &"RightThumbMetacarpal",
	"J_Bip_R_Thumb2": &"RightThumbProximal",
	"J_Bip_R_Thumb3": &"RightThumbDistal",
	"J_Bip_R_Index1": &"RightIndexProximal",
	"J_Bip_R_Index2": &"RightIndexIntermediate",
	"J_Bip_R_Index3": &"RightIndexDistal",
	"J_Bip_R_Middle1": &"RightMiddleProximal",
	"J_Bip_R_Middle2": &"RightMiddleIntermediate",
	"J_Bip_R_Middle3": &"RightMiddleDistal",
	"J_Bip_R_Ring1": &"RightRingProximal",
	"J_Bip_R_Ring2": &"RightRingIntermediate",
	"J_Bip_R_Ring3": &"RightRingDistal",
	"J_Bip_R_Little1": &"RightLittleProximal",
	"J_Bip_R_Little2": &"RightLittleIntermediate",
	"J_Bip_R_Little3": &"RightLittleDistal",
	"J_Bip_L_UpperLeg": &"LeftUpperLeg",
	"J_Bip_L_LowerLeg": &"LeftLowerLeg",
	"J_Bip_L_Foot": &"LeftFoot",
	"J_Bip_L_ToeBase": &"LeftToes",
	"J_Bip_R_UpperLeg": &"RightUpperLeg",
	"J_Bip_R_LowerLeg": &"RightLowerLeg",
	"J_Bip_R_Foot": &"RightFoot",
	"J_Bip_R_ToeBase": &"RightToes",
}

@export_group("Obrót ciała NPC")
@export var auto_turn_to_target: bool = false
@export var look_target: Node3D
@export_range(10.0, 120.0, 1.0) var turn_trigger_angle_deg: float = 55.0
@export_range(1.0, 20.0, 0.5) var turn_stop_angle_deg: float = 5.0
@export_range(0.5, 12.0, 0.5) var body_turn_speed: float = 4.5
@export_range(0.0, 20.0, 0.1) var turn_distance: float = 1.6
@export_range(0.0, 10.0, 0.1) var turn_cooldown: float = 2.0

@export_group("Podążanie NPC")
@export var enable_npc_follow: bool = false
@export var is_following: bool = false
@export var follow_toggle_key: Key = KEY_H
@export var follow_toggle_max_distance: float = 3.2
@export var stop_distance: float = 1.9
@export var follow_resume_margin: float = 0.25
@export var follow_walk_speed: float = 2.15
@export var follow_catchup_speed: float = 3.15
@export var follow_catchup_distance: float = 4.2
@export var follow_acceleration: float = 10.0
@export var follow_turn_speed: float = 7.5
@export var walk_anim_base_speed: float = 2.0
@export var npc_walk_anim_name: String = "walk/mixamo_com"
@export var npc_idle_anim_name: String = "idle_anim"
@export var avoidance_probe_distance: float = 1.25
@export var avoidance_angle_deg: float = 35.0
@export var avoidance_wide_angle_deg: float = 70.0
@export var avoidance_steer_smooth: float = 9.0
@export var unstuck_timeout: float = 0.5
@export var unstuck_duration: float = 0.6
@export var npc_sit_stand_delay: float = 0.7
@export var npc_sit_max_distance: float = 5.5
@export var npc_sit_sound: AudioStream
@export var npc_stand_sound: AudioStream
@export var npc_seat_audio_volume_db: float = -15.0
@export_group("Autonomiczny spacer NPC")
@export var wander_enabled: bool = true
@export var wander_wait_min: float = 2.0
@export var wander_wait_max: float = 5.0
@export_range(0.3, 1.0, 0.02) var wander_speed_scale: float = 0.68
@export var wander_radius: float = 2.6
@export var auto_bathroom_towel: bool = true

@export_group("Dźwięk NPC i prysznica")
@export var npc_wood_step_stream: AudioStream
@export var npc_carpet_step_stream: AudioStream
@export var npc_tile_step_stream: AudioStream
@export var npc_metal_step_stream: AudioStream
@export var npc_step_volume_db: float = -16.0
@export var shower_stream: AudioStream
@export var shower_volume_db: float = -18.0

var _in_bathroom_towel_mode: bool = false
var _outfit_before_bathroom: int = -1
var _bathroom_outfit_cooldown: float = 0.0
var _npc_footstep_audio: AudioStreamPlayer3D
var _npc_surface_ray: RayCast3D
var _npc_step_timer: float = 0.0
var _shower_audio: AudioStreamPlayer3D
var _shower_water: GPUParticles3D
var _shower_mist: GPUParticles3D
var _shower_interact_area: Node
var player_shower_on: bool = false
var _npc_in_shower: bool = false
var shower_active: bool = false
var _shower_fade_tween: Tween

var _wander_origin: Vector3 = Vector3.ZERO
var _wander_timer: float = 8.0
var _is_wandering: bool = false
var _wander_target_pos: Vector3 = Vector3.ZERO
var _wander_target_yaw: float = 0.0
var _has_wander_target_yaw: bool = false
var _wander_idle_yaw: float = 0.0
var _has_wander_idle_yaw: bool = false
var _wander_stuck_timer: float = 0.0
var _wander_best_dist: float = INF
var _recent_wander_markers: Array[String] = []
var _last_wander_zone: String = ""
var _same_zone_streak: int = 0

var is_walking_to_seat: bool = false
var is_sitting: bool = false
var target_seat_point: Node3D = null
var _is_sit_transitioning: bool = false
var _stand_requested: bool = false
var _was_following_before_sit: bool = false
var _saved_pos_before_sit: Vector3 = Vector3.ZERO
var _sit_stand_delay_tween: Tween
var _seat_snap_tween: Tween
var _seat_stuck_timer: float = 0.0
var _seat_best_dist: float = INF
var _sit_retry_timer: float = 0.0
var _npc_seat_audio: AudioStreamPlayer3D

var _skeleton: Skeleton3D
var _talk_area: Node
var _is_turning_to_target: bool = false
var _turn_cooldown_timer: float = 0.0
var _unique_blood_mats: Dictionary = {}

var _npc_gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _collision_body: CharacterBody3D
var _player_ref: Node3D
var _anim_player: AnimationPlayer
var _npc_walk_anim: StringName = &""
var _npc_idle_anim: StringName = &"idle_anim"
var _is_follow_moving: bool = false
var _walk_visual_active: bool = false
var _walk_anim_hold_timer: float = 0.0
var _breadcrumbs: Array[Vector3] = []
var _avoid_side: float = 0.0
var _avoid_commit_timer: float = 0.0
var _smoothed_move_dir: Vector3 = Vector3.ZERO
var _stuck_timer: float = 0.0
var _unstuck_timer: float = 0.0
var _unstuck_dir: Vector3 = Vector3.ZERO
var _last_follow_xz: Vector2 = Vector2.ZERO
var _pushed_unlocked_door_last_frame: bool = false
var _npc_foot_modifier: SkeletonModifier3D
var _npc_foot_ray_left: RayCast3D
var _npc_foot_ray_right: RayCast3D
var _npc_left_foot_idx: int = -1
var _npc_right_foot_idx: int = -1
var _npc_left_toes_idx: int = -1
var _npc_right_toes_idx: int = -1


func _ready() -> void:
	_skeleton = get_node_or_null("GeneralSkeleton") as Skeleton3D
	_talk_area = get_node_or_null("TalkArea")
	if auto_turn_to_target and look_target == null:
		_resolve_look_target()
	_hydrate_colored_outfits()
	if character_label == "Player":
		_sync_player_head_shadow_proxies()
	_rebuild_outfits_list()
	_apply_outfit(current_index, false)
	if blood_amount > 0.001:
		set_blood_amount(blood_amount)
	if enable_npc_follow:
		_setup_npc_follow()
	else:
		set_physics_process(false)


func _hydrate_colored_outfits() -> void:
	if _skeleton == null:
		return
	for spec in _COLORED_OUTFIT_SPECS:
		var vrm_path := String(spec["vrm"])
		var packed := ResourceLoader.load(vrm_path) as PackedScene
		if packed == null:
			continue
		var vrm_inst := packed.instantiate()
		if vrm_inst == null:
			continue

		var src_skel := vrm_inst.find_child("GeneralSkeleton", true, false) as Skeleton3D
		if src_skel == null:
			src_skel = vrm_inst.find_child("Skeleton3D", true, false) as Skeleton3D

		var src_body := vrm_inst.find_child("Body", true, false) as MeshInstance3D
		if src_body != null:
			var target_name := String(spec["node"])
			var dst_body := _skeleton.get_node_or_null(target_name) as MeshInstance3D
			if dst_body == null:
				dst_body = MeshInstance3D.new()
				dst_body.name = target_name
				_skeleton.add_child(dst_body)
			dst_body.mesh = src_body.mesh
			dst_body.skin = _prepare_skin_for_skeleton(src_body.skin, src_skel)
			dst_body.skeleton = NodePath("..")
			dst_body.layers = 2
			dst_body.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON

			var mat_paths: Array = spec.get("materials", [])
			var surf_count := dst_body.mesh.get_surface_count() if dst_body.mesh != null else 0
			for surf_idx in range(mini(mat_paths.size(), surf_count)):
				var mat := ResourceLoader.load(String(mat_paths[surf_idx])) as Material
				if mat != null:
					dst_body.set_surface_override_material(surf_idx, mat)

			if hidden_hat_material != null and target_name == "Body_ColoredEyebrows" and surf_count > 5:
				dst_body.set_surface_override_material(5, hidden_hat_material)

		if bool(spec.get("update_hair", false)):
			var src_hair := vrm_inst.find_child("Hair", true, false) as MeshInstance3D
			var dst_hair := _skeleton.get_node_or_null("Hair") as MeshInstance3D
			if src_hair != null and dst_hair != null:
				var hair_layer_mask := 4 if character_label == "Player" else 2
				dst_hair.mesh = src_hair.mesh
				dst_hair.skin = _prepare_skin_for_skeleton(src_hair.skin, src_skel)
				dst_hair.skeleton = NodePath("..")
				dst_hair.layers = hair_layer_mask
				dst_hair.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				var hair_mat := ResourceLoader.load("res://materials/N00_000_Hair_00_HAIR (Instance).tres") as Material
				if hair_mat != null and dst_hair.mesh != null and dst_hair.mesh.get_surface_count() > 0:
					dst_hair.set_surface_override_material(0, hair_mat)

		vrm_inst.free()


func _prepare_skin_for_skeleton(src_skin: Skin, src_skel: Skeleton3D) -> Skin:
	if src_skin == null or _skeleton == null:
		return src_skin
	var needs_remap := false
	for i in range(src_skin.get_bind_count()):
		var bname := String(src_skin.get_bind_name(i))
		var target_name := String(_VRM_TO_HUMANOID_BONE_MAP.get(bname, bname))
		if target_name != bname or _skeleton.find_bone(target_name) < 0:
			needs_remap = true
			break
	if not needs_remap:
		return src_skin

	var remapped := src_skin.duplicate() as Skin
	for i in range(remapped.get_bind_count()):
		var raw_name := String(remapped.get_bind_name(i))
		var target_name := String(_VRM_TO_HUMANOID_BONE_MAP.get(raw_name, raw_name))
		if _skeleton.find_bone(target_name) >= 0:
			if target_name != raw_name:
				remapped.set_bind_name(i, StringName(target_name))
			continue
		if src_skel == null:
			continue
		var src_idx := src_skel.find_bone(raw_name)
		if src_idx < 0 and target_name != raw_name:
			src_idx = src_skel.find_bone(target_name)
		if src_idx < 0:
			continue
		var cur := src_skel.get_bone_parent(src_idx)
		while cur >= 0:
			var cur_raw := String(src_skel.get_bone_name(cur))
			var cur_target := String(_VRM_TO_HUMANOID_BONE_MAP.get(cur_raw, cur_raw))
			if _skeleton.find_bone(cur_target) >= 0:
				var rel := src_skel.get_bone_global_rest(cur).affine_inverse() * src_skel.get_bone_global_rest(src_idx)
				remapped.set_bind_name(i, StringName(cur_target))
				remapped.set_bind_pose(i, rel * remapped.get_bind_pose(i))
				break
			cur = src_skel.get_bone_parent(cur)
	return remapped


func _rebuild_outfits_list() -> void:
	var valid: Array[MeshInstance3D] = []
	for mesh_inst in outfits:
		if mesh_inst != null and is_instance_valid(mesh_inst) and String(mesh_inst.name) not in ["Body", "HairShadowProxy", "FaceShadowProxy"]:
			valid.append(mesh_inst)
	if valid.is_empty() and _skeleton != null:
		for spec in _COLORED_OUTFIT_SPECS:
			var mesh_inst := _skeleton.get_node_or_null(String(spec["node"])) as MeshInstance3D
			if mesh_inst != null:
				valid.append(mesh_inst)
	outfits = valid


## Tworzy/synchronizuje cieniujące proxy (layers = 2, SHADOWS_ONLY) dla Hair i Face gracza.
## W Godot 4 aktywna kamera FPP wyklucza warstwę 3 (bit 4) w cull_mask, co wyklucza węzły z tej warstwy także z map cieni (#77383).
func _sync_player_head_shadow_proxies() -> void:
	if _skeleton == null:
		return
	_sync_single_shadow_proxy("Hair", "HairShadowProxy")
	_sync_single_shadow_proxy("Face", "FaceShadowProxy")


func _sync_single_shadow_proxy(src_name: String, proxy_name: String) -> void:
	var src_mesh := _skeleton.get_node_or_null(src_name) as MeshInstance3D
	if src_mesh == null or src_mesh.mesh == null:
		return
	var proxy := _skeleton.get_node_or_null(proxy_name) as MeshInstance3D
	if proxy == null:
		proxy = MeshInstance3D.new()
		proxy.name = proxy_name
		_skeleton.add_child(proxy)
	proxy.transform = src_mesh.transform
	proxy.mesh = src_mesh.mesh
	proxy.skin = src_mesh.skin
	proxy.skeleton = NodePath("..")
	proxy.layers = 2
	proxy.visible = true
	proxy.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY

	var surf_count := proxy.mesh.get_surface_count()
	for surf_idx in range(surf_count):
		var mat: Material = src_mesh.get_surface_override_material(surf_idx)
		if mat == null:
			mat = proxy.mesh.surface_get_material(surf_idx)
		if mat != null:
			if mat.next_pass != null:
				var shadow_mat := mat.duplicate() as Material
				shadow_mat.next_pass = null
				proxy.set_surface_override_material(surf_idx, shadow_mat)
			else:
				proxy.set_surface_override_material(surf_idx, mat)


func _resolve_look_target() -> void:
	var current_scene := get_tree().current_scene if get_tree() else null
	if current_scene:
		var player := current_scene.find_child("Player", true, false)
		if player:
			look_target = player.find_child("EyeTarget", true, false) as Node3D


func _process(delta: float) -> void:
	if _turn_cooldown_timer > 0.0:
		_turn_cooldown_timer = maxf(_turn_cooldown_timer - delta, 0.0)

	if not auto_turn_to_target:
		return
	if is_sitting or is_walking_to_seat:
		_is_turning_to_target = false
		return
	if enable_npc_follow and (_walk_visual_active or _is_follow_moving or _is_wandering):
		_is_turning_to_target = false
		return
	if _talk_area and bool(_talk_area.get("_npc_turning")):
		_is_turning_to_target = false
		_turn_cooldown_timer = turn_cooldown
		return
	if look_target == null or not is_instance_valid(look_target):
		_resolve_look_target()
		if look_target == null:
			return

	var fwd_vec := _skeleton.global_transform.basis.z if _skeleton else global_transform.basis.z
	var cur_fwd := Vector3(fwd_vec.x, 0.0, fwd_vec.z)
	var to_target := Vector3(
		look_target.global_position.x - global_position.x,
		0.0,
		look_target.global_position.z - global_position.z
	)
	if cur_fwd.length_squared() < 0.0001 or to_target.length_squared() < 0.0001:
		return

	var horiz_dist := to_target.length()
	cur_fwd = cur_fwd.normalized()
	var target_dir := to_target / horiz_dist
	var delta_yaw := cur_fwd.signed_angle_to(target_dir, Vector3.UP)
	var abs_deg := absf(rad_to_deg(delta_yaw))

	if not _is_turning_to_target:
		if turn_distance > 0.0 and horiz_dist > turn_distance:
			return
		if _turn_cooldown_timer > 0.0:
			return
		if abs_deg > turn_trigger_angle_deg:
			_is_turning_to_target = true
		else:
			return

	var desired_rot_y := rotation.y + delta_yaw
	var t := clampf(1.0 - exp(-body_turn_speed * maxf(delta, 0.0001)), 0.0, 1.0)
	rotation.y = lerp_angle(rotation.y, desired_rot_y, t)
	if abs_deg <= turn_stop_angle_deg:
		_is_turning_to_target = false
		_turn_cooldown_timer = turn_cooldown


func _unhandled_input(event: InputEvent) -> void:
	if enable_npc_follow and InputMap.has_action(&"npc_follow") and event.is_action_pressed(&"npc_follow") and not event.is_echo():
		if _can_toggle_follow_hotkey():
			toggle_following(true)
			get_viewport().set_input_as_handled()
			return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == switch_key:
			next_outfit()
			get_viewport().set_input_as_handled()
			return
		if enable_npc_follow and follow_toggle_key != KEY_NONE and event.physical_keycode == follow_toggle_key:
			if _can_toggle_follow_hotkey():
				toggle_following(true)
				get_viewport().set_input_as_handled()


func toggle_following(show_toast: bool = true) -> bool:
	set_following(not is_following, show_toast)
	return is_following


func set_following(follow: bool, show_toast: bool = false) -> void:
	if not enable_npc_follow:
		return
	if follow:
		_cancel_wander()
	is_following = follow
	if is_sitting or is_walking_to_seat:
		_was_following_before_sit = follow
		if show_toast and _player_ref != null and is_instance_valid(_player_ref) and _player_ref.has_method("show_pickup_toast"):
			var msg_sit := "Magician: Idę za Tobą" if is_following else "Magician: Zostaję tutaj"
			_player_ref.call("show_pickup_toast", msg_sit, 1.9, 0.35)
		return
	_breadcrumbs.clear()
	_reset_avoidance_state()
	_resolve_player_ref()
	if is_following and _player_ref != null and is_instance_valid(_player_ref):
		_breadcrumbs.append(_player_ref.global_position)
	else:
		_is_follow_moving = false
		_walk_visual_active = false
		_walk_anim_hold_timer = 0.0
		if _collision_body != null:
			_collision_body.velocity.x = 0.0
			_collision_body.velocity.z = 0.0
		_play_npc_idle_if_appropriate()
	if show_toast and _player_ref != null and is_instance_valid(_player_ref) and _player_ref.has_method("show_pickup_toast"):
		var msg := "Magician: Idę za Tobą" if is_following else "Magician: Zostaję tutaj"
		_player_ref.call("show_pickup_toast", msg, 1.9, 0.35)


func _can_toggle_follow_hotkey() -> bool:
	if _talk_area != null and bool(_talk_area.get("is_talking")):
		return false
	_resolve_player_ref()
	if _player_ref == null or not is_instance_valid(_player_ref):
		return false
	if bool(_player_ref.get("is_dead")) or bool(_player_ref.get("_is_respawning")) or bool(_player_ref.get("_is_waking_intro")):
		return false
	if bool(_player_ref.get("ui_locked")) or bool(_player_ref.get("dialogue_locked")):
		return false
	if is_following:
		return true
	if _talk_area != null and bool(_talk_area.get("player_in_range")):
		return true
	return _player_ref.global_position.distance_to(global_position) <= follow_toggle_max_distance


func _resolve_player_ref() -> void:
	if _player_ref != null and is_instance_valid(_player_ref):
		return
	var current_scene := get_tree().current_scene if get_tree() else null
	if current_scene != null:
		_player_ref = current_scene.find_child("Player", true, false) as Node3D


func _setup_npc_follow() -> void:
	_resolve_player_ref()
	_anim_player = get_node_or_null("AnimationPlayer") as AnimationPlayer
	_prepare_npc_animations()

	_collision_body = get_node_or_null("CollisionBody") as CharacterBody3D
	if _collision_body != null:
		_collision_body.top_level = true
		_collision_body.collision_layer = 1
		_collision_body.collision_mask = 1
		_collision_body.global_position = global_position
		_collision_body.rotation = Vector3.ZERO
		if not _collision_body.is_in_group(&"npc"):
			_collision_body.add_to_group(&"npc")

	_setup_npc_foot_align()
	_setup_npc_footstep_and_shower_audio()
	_wander_origin = global_position
	_wander_timer = randf_range(wander_wait_min, wander_wait_max)


func _prepare_npc_animations() -> void:
	if _anim_player == null:
		return
	if _anim_player.has_animation(npc_idle_anim_name):
		_npc_idle_anim = StringName(npc_idle_anim_name)
	elif _anim_player.autoplay != &"":
		_npc_idle_anim = _anim_player.autoplay

	var target_walk := StringName(npc_walk_anim_name)
	if not _anim_player.has_animation(target_walk) and _anim_player.has_animation_library(&"walk"):
		var wlib := _anim_player.get_animation_library(&"walk")
		var wlist := wlib.get_animation_list()
		if not wlist.is_empty():
			target_walk = StringName("walk/%s" % String(wlist[0]))

	if _anim_player.has_animation(target_walk):
		_npc_walk_anim = _duplicate_and_make_in_place_loop(target_walk)

	for anim_key in [&"sit/sitting_enter", &"sit/sitting_exit"]:
		if _anim_player.has_animation(anim_key):
			var sit_anim := _anim_player.get_animation(anim_key)
			if sit_anim != null:
				sit_anim.loop_mode = Animation.LOOP_NONE
	if _anim_player.has_animation(&"sit/sitting_idle"):
		var sit_idle := _anim_player.get_animation(&"sit/sitting_idle")
		if sit_idle != null:
			sit_idle.loop_mode = Animation.LOOP_LINEAR


func _kill_sit_stand_delay_tween() -> void:
	if _sit_stand_delay_tween and _sit_stand_delay_tween.is_valid():
		_sit_stand_delay_tween.kill()
	_sit_stand_delay_tween = null


func _kill_seat_snap_tween() -> void:
	if _seat_snap_tween and _seat_snap_tween.is_valid():
		_seat_snap_tween.kill()
	_seat_snap_tween = null


func go_to_seat(seat_point: Node3D, quiet: bool = false) -> void:
	if not enable_npc_follow or seat_point == null or _collision_body == null:
		return
	_resolve_player_ref()
	if _player_ref == null or not is_instance_valid(_player_ref) or not bool(_player_ref.get("is_sitting")):
		return
	if _talk_area != null and bool(_talk_area.get("is_talking")) and not bool(_talk_area.get("_is_object_dialogue")):
		return
	var my_pos := _collision_body.global_position
	var seat_pos := seat_point.global_position
	var dist_xz := Vector2(seat_pos.x - my_pos.x, seat_pos.z - my_pos.z).length()
	var blocked := _has_wall_between(my_pos, seat_pos)
	if dist_xz > npc_sit_max_distance or blocked:
		if not quiet:
			print("[NPC Seat] Pominięto %s (dist=%.2fm, max=%.2fm, wall=%s)" % [seat_point.name, dist_xz, npc_sit_max_distance, str(blocked)])
		return
	_kill_sit_stand_delay_tween()
	_kill_seat_snap_tween()
	_cancel_wander()
	_stand_requested = false
	if is_sitting or (is_walking_to_seat and target_seat_point == seat_point):
		return
	if not is_walking_to_seat:
		_was_following_before_sit = is_following
	is_walking_to_seat = true
	target_seat_point = seat_point
	_seat_stuck_timer = 0.0
	_seat_best_dist = dist_xz
	_is_follow_moving = true
	_breadcrumbs.clear()
	_reset_avoidance_state()
	print("[NPC Seat] Start podejścia -> %s (dist=%.2fm)" % [seat_point.name, dist_xz])


func _play_npc_seat_sound(is_sit: bool) -> void:
	if _npc_seat_audio == null:
		_npc_seat_audio = AudioStreamPlayer3D.new()
		_npc_seat_audio.name = "NPCSeatAudio"
		_npc_seat_audio.position = Vector3(0.0, 0.5, 0.0)
		_npc_seat_audio.bus = &"SFX"
		add_child(_npc_seat_audio)
	var st: AudioStream = npc_sit_sound if is_sit else npc_stand_sound
	if st == null:
		return
	_npc_seat_audio.stream = st
	_npc_seat_audio.volume_db = npc_seat_audio_volume_db
	_npc_seat_audio.pitch_scale = randf_range(0.95, 1.05)
	_npc_seat_audio.play()


func _has_wall_between(from_pos: Vector3, to_pos: Vector3) -> bool:
	var w3d := get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return false
	# Promień na wysokości 1.5 m mija stoły/krzesła, ale trafia w ściany i zamknięte drzwi.
	var start := from_pos + Vector3(0.0, 1.5, 0.0)
	var finish := to_pos + Vector3(0.0, 1.5, 0.0)
	var total_len := start.distance_to(finish)
	if total_len < 0.2:
		return false
	var free_len := _ray_distance_to_static_obstacle(w3d.direct_space_state, start, finish, total_len)
	return free_len < total_len - 0.15


func request_stand_up(delay_sec: float = -1.0) -> void:
	if not enable_npc_follow:
		return
	_kill_sit_stand_delay_tween()
	if is_walking_to_seat:
		_kill_seat_snap_tween()
		is_walking_to_seat = false
		target_seat_point = null
		_seat_stuck_timer = 0.0
		_seat_best_dist = INF
		_is_follow_moving = false
		_reset_avoidance_state()
		is_following = _was_following_before_sit
		return
	if not is_sitting:
		return
	_stand_requested = true
	if _is_sit_transitioning:
		return
	var wait_time := npc_sit_stand_delay if delay_sec < 0.0 else delay_sec
	if wait_time <= 0.0:
		_stand_up_from_seat()
		return
	_sit_stand_delay_tween = create_tween()
	_sit_stand_delay_tween.tween_interval(wait_time)
	_sit_stand_delay_tween.tween_callback(_stand_up_from_seat)


func _begin_npc_sit(seat_point: Node3D) -> void:
	_resolve_player_ref()
	if _player_ref == null or not is_instance_valid(_player_ref) or not bool(_player_ref.get("is_sitting")):
		is_walking_to_seat = false
		target_seat_point = null
		_seat_stuck_timer = 0.0
		_seat_best_dist = INF
		_is_follow_moving = false
		_reset_avoidance_state()
		is_following = _was_following_before_sit
		return
	is_walking_to_seat = false
	is_sitting = true
	_is_sit_transitioning = true
	_seat_stuck_timer = 0.0
	_seat_best_dist = INF
	_is_follow_moving = false
	_walk_visual_active = false
	_walk_anim_hold_timer = 0.0
	_is_turning_to_target = false
	_saved_pos_before_sit = global_position
	_reset_avoidance_state()

	# SeatPoint jest zorientowany pod Playera (-Z przód), a model Magician patrzy w +Z -> obrót o PI.
	var target_pos := seat_point.global_position
	var target_yaw := seat_point.global_transform.basis.get_euler().y + PI
	if _collision_body != null:
		_collision_body.velocity = Vector3.ZERO
		# Bez kolizji z krzesłem/stołem, ale zostawiamy collision_layer = 1 pod InteractRayCast.
		_collision_body.collision_mask = 0
	if _npc_foot_modifier != null:
		_npc_foot_modifier.influence = 0.0

	var snap_dist := Vector2(target_pos.x - global_position.x, target_pos.z - global_position.z).length()
	if snap_dist > 0.05:
		_kill_seat_snap_tween()
		var start_yaw := rotation.y
		var delta_yaw := wrapf(target_yaw - start_yaw, -PI, PI)
		_seat_snap_tween = create_tween()
		_seat_snap_tween.parallel().tween_property(self, "global_position", target_pos, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_seat_snap_tween.parallel().tween_property(self, "rotation:y", start_yaw + delta_yaw, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if _collision_body != null:
			_seat_snap_tween.parallel().tween_property(_collision_body, "global_position", target_pos, 0.25).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		await _seat_snap_tween.finished
		if not is_sitting:
			return

	global_position = target_pos
	rotation = Vector3(0.0, target_yaw, 0.0)
	if _collision_body != null:
		_collision_body.velocity = Vector3.ZERO
		_collision_body.global_position = target_pos

	if _anim_player != null and _anim_player.has_animation(&"sit/sitting_enter"):
		print("[NPC Seat] Start animacji sit/sitting_enter na %s" % seat_point.name)
		_play_npc_seat_sound(true)
		_anim_player.speed_scale = 1.0
		_anim_player.play(&"sit/sitting_enter", 0.15)
		await _anim_player.animation_finished

	if not is_sitting:
		return
	if _stand_requested:
		_is_sit_transitioning = false
		_stand_up_from_seat()
		return
	if _anim_player != null and _anim_player.has_animation(&"sit/sitting_idle"):
		print("[NPC Seat] Przejście na sit/sitting_idle na %s" % seat_point.name)
		_anim_player.speed_scale = 1.0
		_anim_player.play(&"sit/sitting_idle", 0.2)
	_is_sit_transitioning = false


func _stand_up_from_seat() -> void:
	if not is_sitting or _is_sit_transitioning:
		return
	_is_sit_transitioning = true
	_stand_requested = false

	if _anim_player != null and _anim_player.has_animation(&"sit/sitting_exit"):
		_play_npc_seat_sound(false)
		_anim_player.speed_scale = 1.0
		_anim_player.play(&"sit/sitting_exit", 0.15)
		await _anim_player.animation_finished

	if not is_sitting:
		return
	is_sitting = false
	_is_sit_transitioning = false
	target_seat_point = null
	global_position = _saved_pos_before_sit
	if _collision_body != null:
		_collision_body.global_position = _saved_pos_before_sit
		_collision_body.velocity = Vector3.ZERO
		_collision_body.collision_mask = 1
	is_following = _was_following_before_sit
	_play_npc_idle_if_appropriate()


func apply_saved_state(pos: Vector3, yaw: float, follow: bool, saved_shower_on: bool = false) -> void:
	_kill_sit_stand_delay_tween()
	_kill_seat_snap_tween()
	_cancel_wander()
	_recent_wander_markers.clear()
	_last_wander_zone = ""
	_same_zone_streak = 0
	_bathroom_outfit_cooldown = 0.0
	_npc_step_timer = 0.0
	player_shower_on = saved_shower_on
	_npc_in_shower = pos.y < 2.8 and pos.x >= 3.0 and pos.x <= 4.4 and pos.z <= -8.35 and pos.z >= -9.65
	_sync_shower_prompt()
	_refresh_shower_state(true)
	is_sitting = false
	_is_sit_transitioning = false
	is_walking_to_seat = false
	_stand_requested = false
	target_seat_point = null
	_seat_stuck_timer = 0.0
	_seat_best_dist = INF
	_sit_retry_timer = 0.0
	_is_follow_moving = false
	_walk_visual_active = false
	_walk_anim_hold_timer = 0.0
	_is_turning_to_target = false
	_breadcrumbs.clear()
	_reset_avoidance_state()
	global_position = pos
	rotation.y = yaw
	if _collision_body != null:
		_collision_body.global_position = pos
		_collision_body.velocity = Vector3.ZERO
		_collision_body.collision_mask = 1
	is_following = follow
	_was_following_before_sit = follow
	if _anim_player != null and _npc_idle_anim != &"" and _anim_player.has_animation(_npc_idle_anim):
		_anim_player.speed_scale = 1.0
		_anim_player.play(_npc_idle_anim, 0.0)
		_anim_player.advance(0.0)
	if _skeleton != null:
		_skeleton.force_update_all_bone_transforms()


func _duplicate_and_make_in_place_loop(anim_name: StringName) -> StringName:
	var full_name := String(anim_name)
	var slash_idx := full_name.find("/")
	if slash_idx < 0:
		var direct_anim := _anim_player.get_animation(anim_name)
		if direct_anim != null:
			direct_anim.loop_mode = Animation.LOOP_LINEAR
		return anim_name

	var lib_name := StringName(full_name.substr(0, slash_idx))
	var short_name := StringName(full_name.substr(slash_idx + 1))
	var src_lib := _anim_player.get_animation_library(lib_name)
	if src_lib == null:
		return anim_name
	var src_anim := src_lib.get_animation(short_name)
	if src_anim == null:
		return anim_name

	var local_lib := src_lib.duplicate() as AnimationLibrary
	var anim := src_anim.duplicate() as Animation
	anim.loop_mode = Animation.LOOP_LINEAR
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
	_anim_player.remove_animation_library(lib_name)
	_anim_player.add_animation_library(lib_name, local_lib)
	return anim_name


func _setup_npc_foot_align() -> void:
	if _skeleton == null:
		return
	_npc_left_foot_idx = _skeleton.find_bone("LeftFoot")
	_npc_right_foot_idx = _skeleton.find_bone("RightFoot")
	_npc_left_toes_idx = _skeleton.find_bone("LeftToes")
	_npc_right_toes_idx = _skeleton.find_bone("RightToes")
	if _npc_left_foot_idx < 0 and _npc_right_foot_idx < 0:
		return

	_npc_foot_ray_left = RayCast3D.new()
	_npc_foot_ray_left.name = "NPCFootRayLeft"
	_npc_foot_ray_left.target_position = Vector3(0.0, -0.6, 0.0)
	_npc_foot_ray_left.enabled = true
	_npc_foot_ray_left.collide_with_areas = false
	_npc_foot_ray_left.collide_with_bodies = true
	if _collision_body != null:
		_npc_foot_ray_left.add_exception(_collision_body)
	add_child(_npc_foot_ray_left)

	_npc_foot_ray_right = RayCast3D.new()
	_npc_foot_ray_right.name = "NPCFootRayRight"
	_npc_foot_ray_right.target_position = Vector3(0.0, -0.6, 0.0)
	_npc_foot_ray_right.enabled = true
	_npc_foot_ray_right.collide_with_areas = false
	_npc_foot_ray_right.collide_with_bodies = true
	if _collision_body != null:
		_npc_foot_ray_right.add_exception(_collision_body)
	add_child(_npc_foot_ray_right)

	_npc_foot_modifier = SkeletonModifier3D.new()
	_npc_foot_modifier.name = "NPCFootAlignModifier3D"
	_npc_foot_modifier.set_script(_FootAlignModifierScript)
	_npc_foot_modifier.set("left_foot_ray", _npc_foot_ray_left)
	_npc_foot_modifier.set("right_foot_ray", _npc_foot_ray_right)
	_npc_foot_modifier.influence = 0.0
	_npc_foot_modifier.active = true
	_skeleton.add_child(_npc_foot_modifier)


func _update_npc_foot_rays() -> void:
	if _skeleton == null:
		return
	_update_single_npc_foot_ray(_npc_foot_ray_left, _npc_left_foot_idx, _npc_left_toes_idx)
	_update_single_npc_foot_ray(_npc_foot_ray_right, _npc_right_foot_idx, _npc_right_toes_idx)


func _update_single_npc_foot_ray(ray: RayCast3D, foot_idx: int, toes_idx: int) -> void:
	if ray == null or foot_idx < 0:
		return
	var foot_world := _skeleton.to_global(_skeleton.get_bone_global_pose(foot_idx).origin)
	var sample_xz := foot_world
	if toes_idx >= 0:
		var toes_world := _skeleton.to_global(_skeleton.get_bone_global_pose(toes_idx).origin)
		sample_xz = foot_world.lerp(toes_world, 0.45)
	ray.global_position = Vector3(sample_xz.x, maxf(foot_world.y, global_position.y) + 0.30, sample_xz.z)
	ray.force_raycast_update()


func _physics_process(delta: float) -> void:
	if not enable_npc_follow or _collision_body == null:
		return
	if is_sitting:
		_collision_body.velocity = Vector3.ZERO
		if not _is_sit_transitioning and _anim_player != null and _anim_player.has_animation(&"sit/sitting_idle") and _anim_player.current_animation != &"sit/sitting_idle":
			_anim_player.speed_scale = 1.0
			_anim_player.play(&"sit/sitting_idle", 0.2)
		return

	_resolve_player_ref()
	var talking_to_npc := (
		_talk_area != null
		and bool(_talk_area.get("is_talking"))
		and not bool(_talk_area.get("_is_object_dialogue"))
	)
	var player_unavailable := (
		_player_ref == null
		or not is_instance_valid(_player_ref)
		or bool(_player_ref.get("is_dead"))
		or bool(_player_ref.get("_is_respawning"))
		or bool(_player_ref.get("_is_waking_intro"))
	)

	if not _collision_body.is_on_floor():
		_collision_body.velocity.y -= _npc_gravity * delta
	elif _collision_body.velocity.y < 0.0:
		_collision_body.velocity.y = 0.0

	if is_following and not is_walking_to_seat and not player_unavailable:
		var p_crumb := _player_ref.global_position
		if _breadcrumbs.is_empty():
			_breadcrumbs.append(p_crumb)
		else:
			var last_c := _breadcrumbs[_breadcrumbs.size() - 1]
			var step_xz := Vector2(p_crumb.x - last_c.x, p_crumb.z - last_c.z).length()
			if step_xz > 3.5:
				_breadcrumbs.clear()
				_breadcrumbs.append(p_crumb)
			elif step_xz >= 0.50:
				_breadcrumbs.append(p_crumb)
				if _breadcrumbs.size() > 36:
					_breadcrumbs.pop_front()

	var wish_vel := Vector3.ZERO
	var my_pos := _collision_body.global_position
	_update_bathroom_outfit(my_pos, delta)
	_update_shower_audio(my_pos)
	var can_wander := (
		wander_enabled
		and not is_following
		and not is_walking_to_seat
		and not is_sitting
		and not _is_sit_transitioning
		and not talking_to_npc
		and not player_unavailable
		and not bool(_player_ref.get("is_sitting"))
		and not bool(_player_ref.get("ui_locked"))
		and not bool(_player_ref.get("dialogue_locked"))
	)
	if not can_wander and _is_wandering:
		_cancel_wander()

	# Automatyczne ponowienie podejścia do wolnego krzesła, gdy gracz usiadł zanim NPC doszedł.
	if is_following and not is_sitting and not is_walking_to_seat and not talking_to_npc and not player_unavailable and bool(_player_ref.get("is_sitting")):
		_sit_retry_timer -= delta
		if _sit_retry_timer <= 0.0:
			_sit_retry_timer = 0.25
			if _player_ref.has_method("get_free_table_seat"):
				var free_seat := _player_ref.call("get_free_table_seat", my_pos) as Node3D
				if free_seat != null:
					go_to_seat(free_seat, true)
	else:
		_sit_retry_timer = 0.0

	if is_walking_to_seat:
		if player_unavailable or not bool(_player_ref.get("is_sitting")) or target_seat_point == null or not is_instance_valid(target_seat_point):
			is_walking_to_seat = false
			target_seat_point = null
			_seat_stuck_timer = 0.0
			_seat_best_dist = INF
			_sit_retry_timer = 0.0
			_is_follow_moving = false
			_reset_avoidance_state()
			is_following = _was_following_before_sit
	if is_walking_to_seat and target_seat_point != null and is_instance_valid(target_seat_point) and not talking_to_npc:
		var seat_pos := target_seat_point.global_position
		var to_seat_xz := Vector3(seat_pos.x - my_pos.x, 0.0, seat_pos.z - my_pos.z)
		var dist_to_seat := to_seat_xz.length()
		if dist_to_seat <= 0.65:
			print("[NPC Seat] Zaliczono dojście -> %s (dist=%.2fm, próg=0.65m)" % [target_seat_point.name, dist_to_seat])
			_begin_npc_sit(target_seat_point)
			return
		if dist_to_seat < 1.2:
			if dist_to_seat < _seat_best_dist - 0.05:
				_seat_best_dist = dist_to_seat
				_seat_stuck_timer = 0.0
			else:
				_seat_stuck_timer += delta
				if _seat_stuck_timer >= 0.8:
					print("[NPC Seat] Zabezpieczenie (utknięcie) -> %s (dist=%.2fm)" % [target_seat_point.name, dist_to_seat])
					_begin_npc_sit(target_seat_point)
					return
		else:
			_seat_stuck_timer = 0.0
			_seat_best_dist = minf(_seat_best_dist, dist_to_seat)
		_is_follow_moving = true
		var dir_norm := to_seat_xz / dist_to_seat
		# Blisko krzesła idź wprost do celu, żeby omijanie stołu nie kręciło NPC w kółko.
		var move_dir_seat := dir_norm if dist_to_seat < 1.2 else _compute_avoidance_direction(my_pos, dir_norm, dist_to_seat, delta)
		wish_vel = move_dir_seat * follow_walk_speed
	elif is_following and not is_walking_to_seat and not talking_to_npc and not player_unavailable:
		var p_pos := _player_ref.global_position
		var to_player_xz := Vector3(p_pos.x - my_pos.x, 0.0, p_pos.z - my_pos.z)
		var dist_to_player := to_player_xz.length()
		var clear_to_player := _has_clear_walk_line(my_pos, p_pos)

		if clear_to_player:
			_breadcrumbs.clear()
		elif not _breadcrumbs.is_empty():
			for idx in range(_breadcrumbs.size() - 1, 0, -1):
				if _has_clear_walk_line(my_pos, _breadcrumbs[idx]):
					_breadcrumbs = _breadcrumbs.slice(idx)
					break
			while _breadcrumbs.size() > 1:
				var d0 := Vector2(_breadcrumbs[0].x - my_pos.x, _breadcrumbs[0].z - my_pos.z).length()
				if d0 <= 0.45:
					_breadcrumbs.pop_front()
				else:
					break
			if _breadcrumbs.size() == 1:
				var d_last := Vector2(_breadcrumbs[0].x - my_pos.x, _breadcrumbs[0].z - my_pos.z).length()
				if d_last <= 0.25:
					_breadcrumbs.clear()

		if _is_follow_moving:
			if clear_to_player and dist_to_player <= stop_distance:
				_is_follow_moving = false
			elif not clear_to_player and _breadcrumbs.is_empty() and dist_to_player <= stop_distance:
				_is_follow_moving = false
		else:
			if dist_to_player > stop_distance + follow_resume_margin:
				_is_follow_moving = true
			elif not clear_to_player and not _breadcrumbs.is_empty() and dist_to_player > stop_distance * 0.75:
				_is_follow_moving = true

		if _is_follow_moving:
			var steer_target := p_pos if (clear_to_player or _breadcrumbs.is_empty()) else _breadcrumbs[0]
			var to_steer := Vector3(steer_target.x - my_pos.x, 0.0, steer_target.z - my_pos.z)
			if to_steer.length_squared() > 0.0004:
				var desired_dir := to_steer.normalized()
				var dist_to_steer := to_steer.length()
				var move_dir := _compute_avoidance_direction(my_pos, desired_dir, dist_to_steer, delta)
				var target_spd := follow_walk_speed
				if dist_to_player > follow_catchup_distance:
					var catch_t := clampf((dist_to_player - follow_catchup_distance) / 2.0, 0.0, 1.0)
					target_spd = lerpf(follow_walk_speed, follow_catchup_speed, catch_t)
				if _unstuck_timer <= 0.0 and clear_to_player and dist_to_player < stop_distance + 0.50:
					var slow_t := clampf((dist_to_player - stop_distance) / 0.50, 0.25, 1.0)
					target_spd *= slow_t
				wish_vel = move_dir * target_spd
		else:
			_reset_avoidance_state()
	elif can_wander:
		if _is_wandering:
			var to_w_xz := Vector3(_wander_target_pos.x - my_pos.x, 0.0, _wander_target_pos.z - my_pos.z)
			var dist_w := to_w_xz.length()
			if dist_w <= 0.5:
				var keep_yaw := _has_wander_target_yaw
				var target_yaw := _wander_target_yaw
				_cancel_wander()
				if keep_yaw:
					_wander_idle_yaw = target_yaw
					_has_wander_idle_yaw = true
				else:
					# Fallback: obróć się w stronę gracza (w tym samym pokoju) albo środka pokoju.
					var face_pos := _wander_origin
					if not player_unavailable:
						var p_dist := Vector2(_player_ref.global_position.x - my_pos.x, _player_ref.global_position.z - my_pos.z).length()
						if p_dist <= 6.0 and not _has_wall_between(my_pos, _player_ref.global_position):
							face_pos = _player_ref.global_position
					var to_face := Vector3(face_pos.x - my_pos.x, 0.0, face_pos.z - my_pos.z)
					if to_face.length_squared() > 0.04:
						_wander_idle_yaw = atan2(to_face.x, to_face.z)
						_has_wander_idle_yaw = true
				_is_follow_moving = false
				_reset_avoidance_state()
			else:
				if dist_w < _wander_best_dist - 0.05:
					_wander_best_dist = dist_w
					_wander_stuck_timer = 0.0
				else:
					_wander_stuck_timer += delta
					if _wander_stuck_timer >= 1.5:
						_cancel_wander()
						_is_follow_moving = false
						_reset_avoidance_state()
				if _is_wandering:
					_is_follow_moving = true
					var w_desired := to_w_xz / dist_w
					# Blisko celu (np. wąskie wejście pod prysznic) idź prosto, gdy środek jest wolny.
					var w_dir := w_desired if (dist_w < 1.4 and _probe_obstacle_distance(my_pos, w_desired, dist_w, 0.12) >= dist_w - 0.15) else _compute_avoidance_direction(my_pos, w_desired, dist_w, delta)
					wish_vel = w_dir * (follow_walk_speed * wander_speed_scale)
		else:
			_is_follow_moving = false
			_reset_avoidance_state()
			if _has_wander_idle_yaw:
				rotation.y = lerp_angle(rotation.y, _wander_idle_yaw, clampf(body_turn_speed * delta, 0.0, 1.0))
				if absf(wrapf(_wander_idle_yaw - rotation.y, -PI, PI)) < deg_to_rad(3.0):
					_has_wander_idle_yaw = false
			_wander_timer -= delta
			if _wander_timer <= 0.0:
				_pick_next_wander_target(my_pos)
	else:
		_is_follow_moving = false
		_reset_avoidance_state()

	var prev_xz := Vector2(my_pos.x, my_pos.z)
	_collision_body.velocity.x = move_toward(_collision_body.velocity.x, wish_vel.x, follow_acceleration * delta)
	_collision_body.velocity.z = move_toward(_collision_body.velocity.z, wish_vel.z, follow_acceleration * delta)

	var pre_slide_vel := _collision_body.velocity
	_collision_body.move_and_slide()
	_pushed_unlocked_door_last_frame = _handle_npc_door_push_collisions(pre_slide_vel, wish_vel, delta)
	global_position = _collision_body.global_position

	var cur_xz := Vector2(global_position.x, global_position.z)
	_update_unstuck_check(prev_xz, cur_xz, wish_vel, delta)
	_last_follow_xz = cur_xz

	var actual_horiz := Vector3(_collision_body.velocity.x, 0.0, _collision_body.velocity.z)
	var horiz_speed := actual_horiz.length()
	if _is_follow_moving and horiz_speed > 0.12:
		_walk_anim_hold_timer = 0.10
		_walk_visual_active = true
	else:
		_walk_anim_hold_timer = maxf(_walk_anim_hold_timer - delta, 0.0)
		if _walk_anim_hold_timer <= 0.0:
			_walk_visual_active = false

	# Obrót przodem (+Z modelu Magician) w stronę ruchu lub gracza po zatrzymaniu
	if _walk_visual_active:
		var face_dir := actual_horiz.normalized() if horiz_speed > 0.22 else (wish_vel.normalized() if wish_vel.length_squared() > 0.001 else Vector3.ZERO)
		if face_dir.length_squared() > 0.0001:
			var desired_yaw := atan2(face_dir.x, face_dir.z)
			rotation.y = lerp_angle(rotation.y, desired_yaw, clampf(follow_turn_speed * delta, 0.0, 1.0))
			_is_turning_to_target = false
			_turn_cooldown_timer = 0.4
	elif is_following and not is_walking_to_seat and not talking_to_npc and not player_unavailable:
		var to_p := Vector3(_player_ref.global_position.x - global_position.x, 0.0, _player_ref.global_position.z - global_position.z)
		if to_p.length_squared() > 0.01:
			var desired_idle_yaw := atan2(to_p.x, to_p.z)
			if absf(wrapf(desired_idle_yaw - rotation.y, -PI, PI)) > deg_to_rad(6.0):
				rotation.y = lerp_angle(rotation.y, desired_idle_yaw, clampf(body_turn_speed * delta, 0.0, 1.0))

	_update_npc_walk_animation_and_feet(horiz_speed, talking_to_npc, delta)
	_update_npc_footstep_audio(horiz_speed, delta)


func _update_npc_walk_animation_and_feet(horiz_speed: float, talking_to_npc: bool, delta: float) -> void:
	if _npc_foot_modifier != null:
		var target_foot_inf := 1.0 if _walk_visual_active else 0.0
		_npc_foot_modifier.influence = move_toward(_npc_foot_modifier.influence, target_foot_inf, 6.0 * delta)
		if _walk_visual_active or _npc_foot_modifier.influence > 0.005:
			_update_npc_foot_rays()

	if _anim_player == null:
		return
	if talking_to_npc and String(_anim_player.current_animation).begins_with("salute"):
		_anim_player.speed_scale = 1.0
		return

	if _walk_visual_active and _npc_walk_anim != &"":
		if _anim_player.current_animation != _npc_walk_anim:
			_anim_player.play(_npc_walk_anim, 0.22)
		_anim_player.speed_scale = clampf(horiz_speed / maxf(walk_anim_base_speed, 0.1), 0.65, 1.55)
	else:
		_play_npc_idle_if_appropriate()


func _play_npc_idle_if_appropriate() -> void:
	if _anim_player == null or is_sitting or is_walking_to_seat:
		return
	var cur_anim := String(_anim_player.current_animation)
	if cur_anim.begins_with("salute") and _anim_player.is_playing():
		_anim_player.speed_scale = 1.0
		return
	_anim_player.speed_scale = 1.0
	if _npc_idle_anim != &"" and _anim_player.has_animation(_npc_idle_anim) and _anim_player.current_animation != _npc_idle_anim:
		_anim_player.play(_npc_idle_anim, 0.22)


func _cancel_wander() -> void:
	_is_wandering = false
	_has_wander_target_yaw = false
	_has_wander_idle_yaw = false
	_wander_stuck_timer = 0.0
	_wander_best_dist = INF
	_wander_timer = randf_range(wander_wait_min, maxf(wander_wait_max, wander_wait_min))


func _get_wander_zone(marker_name: String) -> String:
	var lower := marker_name.to_lower()
	if lower.contains("corridor"):
		return "corridor"
	if lower.contains("kitchen"):
		return "kitchen"
	if lower.contains("bath"):
		return "bathroom"
	if lower.contains("salon") or lower.contains("lamp"):
		return "salon"
	return "bedroom"


func _pick_next_wander_target(my_pos: Vector3) -> void:
	_wander_timer = randf_range(wander_wait_min, maxf(wander_wait_max, wander_wait_min))
	var scene_root := get_tree().current_scene if get_tree() else null
	var lighting := scene_root.find_child("LightingController", true, false) if scene_root else null
	var is_day := bool(lighting.call("is_daytime")) if (lighting != null and lighting.has_method("is_daytime")) else false

	# 1. Spróbuj punktów z grupy npc_wander_points (bez ściany po drodze, unikanie ostatnich 3 i wyjście z pokoju po 2 postojach).
	var visible_markers: Array[Node3D] = []
	var fresh_markers: Array[Node3D] = []
	var has_blocked_room_marker := false
	for node in get_tree().get_nodes_in_group(&"npc_wander_points"):
		var pt := node as Node3D
		if pt == null:
			continue
		var d := Vector2(pt.global_position.x - my_pos.x, pt.global_position.z - my_pos.z).length()
		if d < 1.2 or d > 14.0:
			continue
		if _has_wall_between(my_pos, pt.global_position):
			has_blocked_room_marker = true
			continue
		visible_markers.append(pt)
		if not _recent_wander_markers.has(String(pt.name)):
			fresh_markers.append(pt)

	var pool: Array[Node3D] = fresh_markers if not fresh_markers.is_empty() else visible_markers
	if not pool.is_empty():
		var weights: Array[int] = []
		var total_weight := 0
		for pt in pool:
			var pt_name := String(pt.name)
			var lower_name := pt_name.to_lower()
			var zone := _get_wander_zone(pt_name)
			var w := 2
			if is_day and (lower_name.contains("window") or lower_name.contains("salon")):
				w += 2
			elif not is_day and (lower_name.contains("lamp") or lower_name.contains("center") or lower_name.contains("room")):
				w += 2
			if _same_zone_streak >= 2:
				if zone != _last_wander_zone:
					w += 4
				else:
					w = 1
			if has_blocked_room_marker and lower_name.contains("corridor"):
				w += 2
			if _recent_wander_markers.has(pt_name):
				w = 1
			weights.append(w)
			total_weight += w

		var roll := randi() % total_weight
		var picked: Node3D = pool[pool.size() - 1]
		for i in range(pool.size()):
			roll -= weights[i]
			if roll < 0:
				picked = pool[i]
				break

		var picked_name := String(picked.name)
		_recent_wander_markers.append(picked_name)
		if _recent_wander_markers.size() > 3:
			_recent_wander_markers.pop_front()
		var picked_zone := _get_wander_zone(picked_name)
		if picked_zone == _last_wander_zone:
			_same_zone_streak += 1
		else:
			_last_wander_zone = picked_zone
			_same_zone_streak = 1

		_wander_target_pos = picked.global_position
		_wander_target_yaw = picked.global_transform.basis.get_euler().y
		_has_wander_target_yaw = true
		_wander_best_dist = Vector2(_wander_target_pos.x - my_pos.x, _wander_target_pos.z - my_pos.z).length()
		_wander_stuck_timer = 0.0
		_is_wandering = true
		return

	# 2. Fallback: losowy wolny punkt w promieniu wander_radius z odstępem od ścian w 4 kierunkach.
	var w3d := get_world_3d()
	var space := w3d.direct_space_state if w3d else null
	for _i in range(10):
		var ang := randf_range(0.0, TAU)
		var rad := randf_range(1.1, maxf(wander_radius, 1.2))
		var cand := _wander_origin + Vector3(cos(ang) * rad, 0.0, sin(ang) * rad)
		cand.y = my_pos.y
		var to_cand := Vector3(cand.x - my_pos.x, 0.0, cand.z - my_pos.z)
		var dist := to_cand.length()
		if dist < 0.9 or _has_wall_between(my_pos, cand):
			continue
		if space != null:
			if _probe_obstacle_distance(my_pos, to_cand / dist, dist, 0.16) < dist - 0.15:
				continue
			var clear := true
			for check_dir in [Vector3.RIGHT, Vector3.LEFT, Vector3.FORWARD, Vector3.BACK]:
				if _probe_obstacle_distance(cand, check_dir, 0.75, 0.0) < 0.65:
					clear = false
					break
			if not clear:
				continue
		_wander_target_pos = cand
		_has_wander_target_yaw = false
		_wander_best_dist = dist
		_wander_stuck_timer = 0.0
		_is_wandering = true
		return


func _reset_avoidance_state() -> void:
	_avoid_side = 0.0
	_avoid_commit_timer = 0.0
	_smoothed_move_dir = Vector3.ZERO
	_stuck_timer = 0.0
	_unstuck_timer = 0.0
	_unstuck_dir = Vector3.ZERO
	_pushed_unlocked_door_last_frame = false


func _compute_avoidance_direction(origin: Vector3, desired_dir: Vector3, dist_to_target: float, delta: float) -> Vector3:
	var steer_goal := desired_dir
	if _unstuck_timer > 0.0:
		_unstuck_timer = maxf(_unstuck_timer - delta, 0.0)
		if _unstuck_dir.length_squared() > 0.001:
			var free_u := _probe_obstacle_distance(origin, _unstuck_dir, 0.75, 0.12)
			if free_u < 0.30:
				_unstuck_dir = (-_unstuck_dir).normalized()
				_avoid_side = -_avoid_side
			steer_goal = _unstuck_dir
	else:
		var probe_len := minf(avoidance_probe_distance, maxf(dist_to_target - 0.15, 0.55))
		var d_fwd := _probe_obstacle_distance(origin, desired_dir, probe_len, 0.16)
		if d_fwd >= probe_len - 0.02:
			_avoid_commit_timer = maxf(_avoid_commit_timer - delta, 0.0)
			if _avoid_commit_timer <= 0.0:
				_avoid_side = 0.0
			steer_goal = desired_dir
		else:
			var ang_narrow := deg_to_rad(avoidance_angle_deg)
			var ang_wide := deg_to_rad(avoidance_wide_angle_deg)
			var dir_l35 := desired_dir.rotated(Vector3.UP, ang_narrow)
			var dir_r35 := desired_dir.rotated(Vector3.UP, -ang_narrow)
			var dir_l70 := desired_dir.rotated(Vector3.UP, ang_wide)
			var dir_r70 := desired_dir.rotated(Vector3.UP, -ang_wide)

			var full_probe := avoidance_probe_distance
			var d_l35 := _probe_obstacle_distance(origin, dir_l35, full_probe, 0.14)
			var d_r35 := _probe_obstacle_distance(origin, dir_r35, full_probe, 0.14)
			var d_l70 := _probe_obstacle_distance(origin, dir_l70, full_probe * 0.95, 0.0)
			var d_r70 := _probe_obstacle_distance(origin, dir_r70, full_probe * 0.95, 0.0)

			var score_l := d_l35 + 0.75 * d_l70
			var score_r := d_r35 + 0.75 * d_r70

			if _avoid_commit_timer > 0.0 and absf(_avoid_side) > 0.5:
				_avoid_commit_timer = maxf(_avoid_commit_timer - delta, 0.0)
				var chosen_35 := d_l35 if _avoid_side > 0.0 else d_r35
				var chosen_70 := d_l70 if _avoid_side > 0.0 else d_r70
				var other_score := score_r if _avoid_side > 0.0 else score_l
				var chosen_score := score_l if _avoid_side > 0.0 else score_r
				if chosen_35 < 0.38 and chosen_70 < 0.45 and other_score > chosen_score + 0.35:
					_avoid_side = -_avoid_side
					_avoid_commit_timer = 0.65
			else:
				_avoid_side = 1.0 if score_l >= score_r else -1.0
				_avoid_commit_timer = 0.60

			var side_d35 := d_l35 if _avoid_side > 0.0 else d_r35
			var side_d70 := d_l70 if _avoid_side > 0.0 else d_r70
			var blocked_ratio := clampf(1.0 - (d_fwd / maxf(probe_len, 0.2)), 0.0, 1.0)
			var deflect_deg := lerpf(avoidance_angle_deg, avoidance_angle_deg + 22.0, blocked_ratio)
			if side_d35 < full_probe * 0.70:
				# Szeroki mebel (np. kanapa lub komoda z TV) — odbij mocniej wzdłuż krawędzi przeszkody
				deflect_deg = lerpf(avoidance_wide_angle_deg, 88.0, blocked_ratio)
				if side_d70 < 0.42:
					deflect_deg = 98.0
			steer_goal = desired_dir.rotated(Vector3.UP, deg_to_rad(deflect_deg) * _avoid_side).normalized()

	if _smoothed_move_dir.length_squared() < 0.001:
		_smoothed_move_dir = steer_goal
	else:
		var t := clampf(avoidance_steer_smooth * delta, 0.0, 1.0)
		var blended := _smoothed_move_dir.lerp(steer_goal, t)
		blended.y = 0.0
		_smoothed_move_dir = blended.normalized() if blended.length_squared() > 0.0001 else steer_goal
	return _smoothed_move_dir


func _update_unstuck_check(prev_xz: Vector2, cur_xz: Vector2, wish_vel: Vector3, delta: float) -> void:
	var wish_spd := Vector2(wish_vel.x, wish_vel.z).length()
	if not _is_follow_moving or wish_spd < 0.45 or _pushed_unlocked_door_last_frame or _unstuck_timer > 0.0:
		_stuck_timer = maxf(_stuck_timer - delta * 2.0, 0.0)
		return

	var real_progress_spd := prev_xz.distance_to(cur_xz) / maxf(delta, 0.0005)
	if real_progress_spd < 0.25:
		_stuck_timer += delta
		if _stuck_timer >= unstuck_timeout:
			_stuck_timer = 0.0
			var base_dir := Vector3(wish_vel.x, 0.0, wish_vel.z).normalized()
			var origin := _collision_body.global_position
			var candidates: Array[float] = [65.0, -65.0, 95.0, -95.0, 125.0, -125.0]
			var best_dir := base_dir.rotated(Vector3.UP, deg_to_rad(80.0))
			var best_free := -1.0
			var best_sign := 1.0
			for ang_deg in candidates:
				var cdir := base_dir.rotated(Vector3.UP, deg_to_rad(ang_deg)).normalized()
				var free_d := _probe_obstacle_distance(origin, cdir, 1.35, 0.14)
				if free_d > best_free:
					best_free = free_d
					best_dir = cdir
					best_sign = 1.0 if ang_deg > 0.0 else -1.0
			_unstuck_dir = best_dir
			_unstuck_timer = unstuck_duration
			_avoid_side = best_sign
			_avoid_commit_timer = unstuck_duration + 0.35
			_smoothed_move_dir = best_dir
	else:
		_stuck_timer = maxf(_stuck_timer - delta * 2.0, 0.0)


## Sprawdza wolny dystans do statycznej przeszkody (na wysokości kolan/stolika 0.38 m oraz bioder/blatu 0.78 m),
## wykluczając samego NPC, gracza, pochylnię schodów oraz odblokowane DoorLeafBody.
func _probe_obstacle_distance(origin: Vector3, dir_xz: Vector3, max_dist: float, lateral_spread: float = 0.0) -> float:
	var w3d := get_world_3d()
	if w3d == null or w3d.direct_space_state == null or max_dist <= 0.01:
		return max_dist
	var dir := Vector3(dir_xz.x, 0.0, dir_xz.z)
	if dir.length_squared() < 0.0001:
		return max_dist
	dir = dir.normalized()
	var right := Vector3(-dir.z, 0.0, dir.x)

	var offsets: Array[float] = [0.0]
	if lateral_spread > 0.01:
		offsets.append(lateral_spread)
		offsets.append(-lateral_spread)

	var heights: Array[float] = [0.38, 0.78]
	var min_free := max_dist
	for lat in offsets:
		var lat_vec := right * lat
		for h in heights:
			var start := origin + lat_vec + Vector3(0.0, h, 0.0)
			var finish := start + dir * min_free
			var hit_d := _ray_distance_to_static_obstacle(w3d.direct_space_state, start, finish, min_free)
			if hit_d < min_free:
				min_free = hit_d
	return min_free


func _ray_distance_to_static_obstacle(space: PhysicsDirectSpaceState3D, start: Vector3, finish: Vector3, default_dist: float) -> float:
	if start.distance_squared_to(finish) < 0.0004:
		return default_dist
	var exclude_rids: Array[RID] = []
	if _collision_body != null:
		exclude_rids.append(_collision_body.get_rid())
	if _player_ref is CollisionObject3D:
		exclude_rids.append((_player_ref as CollisionObject3D).get_rid())

	for _attempt in range(4):
		var query := PhysicsRayQueryParameters3D.create(start, finish, 1, exclude_rids)
		query.collide_with_areas = false
		query.hit_from_inside = false
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return default_dist
		var hit_normal: Vector3 = hit.get("normal", Vector3.UP)
		if absf(hit_normal.y) >= 0.55:
			# Podłoga, dywan albo rampa schodów — nie jest przeszkodą do omijania
			var col_floor: Object = hit.get("collider")
			if col_floor is CollisionObject3D:
				exclude_rids.append((col_floor as CollisionObject3D).get_rid())
				continue
			return default_dist
		var collider_obj: Object = hit.get("collider")
		var door := _find_pushable_door(collider_obj)
		if door != null and not bool(door.get("is_locked")) and collider_obj is CollisionObject3D:
			exclude_rids.append((collider_obj as CollisionObject3D).get_rid())
			continue
		var hit_pos: Vector3 = hit.get("position", finish)
		return start.distance_to(hit_pos)
	return default_dist


func _has_clear_walk_line(from_pos: Vector3, to_pos: Vector3) -> bool:
	var w3d := get_world_3d()
	if w3d == null or w3d.direct_space_state == null:
		return true
	var space := w3d.direct_space_state
	var horiz_dist := Vector2(to_pos.x - from_pos.x, to_pos.z - from_pos.z).length()
	if horiz_dist < 0.12:
		return true
	for h in [0.38, 0.85]:
		var start := from_pos + Vector3(0.0, h, 0.0)
		var finish := to_pos + Vector3(0.0, h, 0.0)
		var total_len := start.distance_to(finish)
		var free_len := _ray_distance_to_static_obstacle(space, start, finish, total_len)
		if free_len < total_len - 0.05:
			return false
	return true


func _handle_npc_door_push_collisions(pre_slide_vel: Vector3, wish_vel: Vector3, delta: float) -> bool:
	if _collision_body == null:
		return false
	var pushed_unlocked := false
	var best_pushes: Dictionary = {}
	var horiz_pre := Vector3(pre_slide_vel.x, 0.0, pre_slide_vel.z)
	var horiz_wish := Vector3(wish_vel.x, 0.0, wish_vel.z)
	var col_count := _collision_body.get_slide_collision_count()
	for i in range(col_count):
		var col := _collision_body.get_slide_collision(i)
		if col == null:
			continue
		var collider_obj := col.get_collider()
		var door := _find_pushable_door(collider_obj)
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
		var contact_pos := col.get_position()
		if collider_obj is Node3D:
			var leaf_node := collider_obj as Node3D
			var hinge_node := leaf_node.get_parent() as Node3D
			if hinge_node != null:
				var r_xz := Vector2(contact_pos.x - hinge_node.global_position.x, contact_pos.z - hinge_node.global_position.z).length()
				if r_xz < 0.32:
					contact_pos = leaf_node.global_position
		var did := door.get_instance_id()
		if not best_pushes.has(did) or push_speed > float(best_pushes[did]["speed"]):
			best_pushes[did] = {
				"door": door,
				"pos": contact_pos,
				"normal": horiz_n,
				"speed": maxf(push_speed, 1.8),
			}
	for did in best_pushes:
		var hit: Dictionary = best_pushes[did]
		var door_node: Node = hit["door"]
		if not bool(door_node.get("is_locked")):
			pushed_unlocked = true
		door_node.call("apply_body_push", _collision_body, hit["pos"], hit["normal"], hit["speed"], delta)
	return pushed_unlocked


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


func _setup_npc_footstep_and_shower_audio() -> void:
	_npc_footstep_audio = get_node_or_null("NPCFootstepAudio") as AudioStreamPlayer3D
	if _npc_footstep_audio == null:
		_npc_footstep_audio = AudioStreamPlayer3D.new()
		_npc_footstep_audio.name = "NPCFootstepAudio"
		_npc_footstep_audio.position = Vector3(0.0, 0.05, 0.0)
		_npc_footstep_audio.bus = &"SFX"
		_npc_footstep_audio.unit_size = 3.0
		_npc_footstep_audio.max_distance = 12.0
		add_child(_npc_footstep_audio)

	_npc_surface_ray = get_node_or_null("NPCSurfaceRayCast") as RayCast3D
	if _npc_surface_ray == null:
		_npc_surface_ray = RayCast3D.new()
		_npc_surface_ray.name = "NPCSurfaceRayCast"
		_npc_surface_ray.position = Vector3(0.0, 0.5, 0.0)
		_npc_surface_ray.target_position = Vector3(0.0, -1.2, 0.0)
		_npc_surface_ray.enabled = true
		_npc_surface_ray.collide_with_areas = false
		_npc_surface_ray.collide_with_bodies = true
		if _collision_body != null:
			_npc_surface_ray.add_exception(_collision_body)
		add_child(_npc_surface_ray)

	_shower_audio = get_node_or_null("ShowerAudio") as AudioStreamPlayer3D
	if _shower_audio == null:
		_shower_audio = AudioStreamPlayer3D.new()
		_shower_audio.name = "ShowerAudio"
		_shower_audio.top_level = true
		_shower_audio.bus = &"SFX"
		_shower_audio.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		_shower_audio.unit_size = 2.0
		_shower_audio.max_distance = 10.0
		add_child(_shower_audio)
	_shower_audio.max_db = shower_volume_db
	_shower_audio.global_position = Vector3(3.85, 1.8, -9.16)
	_shower_audio.volume_db = -45.0
	if shower_stream == null:
		shower_stream = _create_shower_loop_sfx()
	_shower_audio.stream = shower_stream
	var scene_root := get_tree().current_scene if get_tree() else null
	if scene_root != null:
		_shower_water = scene_root.find_child("ShowerWater", true, false) as GPUParticles3D
		_shower_mist = scene_root.find_child("ShowerMist", true, false) as GPUParticles3D
		_shower_interact_area = scene_root.find_child("ShowerInteractArea", true, false)
		if _shower_water != null:
			_shower_water.emitting = false
		if _shower_mist != null:
			_shower_mist.emitting = false
	_sync_shower_prompt()


func _update_npc_footstep_audio(horiz_speed: float, delta: float) -> void:
	if _npc_footstep_audio == null or _collision_body == null:
		return
	if not _walk_visual_active or is_sitting or horiz_speed <= 0.25 or not _collision_body.is_on_floor():
		_npc_step_timer = minf(_npc_step_timer, 0.15)
		return
	_npc_step_timer -= delta
	if _npc_step_timer <= 0.0:
		_npc_step_timer = clampf(1.05 / maxf(horiz_speed, 0.5), 0.30, 0.62)
		_play_npc_footstep()


func _play_npc_footstep() -> void:
	_resolve_player_ref()
	var collider: Object = null
	if _npc_surface_ray != null:
		_npc_surface_ray.force_raycast_update()
		if _npc_surface_ray.is_colliding():
			collider = _npc_surface_ray.get_collider()
	var surface: String = _PlayerScript.classify_surface(collider, global_position)
	var st: AudioStream = null
	var vol_offset := 0.0
	match surface:
		"carpet":
			st = npc_carpet_step_stream if npc_carpet_step_stream != null else (_player_ref.get("carpet_step_stream") as AudioStream if _player_ref else null)
			vol_offset = -4.0
		"tile":
			st = npc_tile_step_stream if npc_tile_step_stream != null else (_player_ref.get("tile_step_stream") as AudioStream if _player_ref else null)
		"metal":
			st = npc_metal_step_stream if npc_metal_step_stream != null else (_player_ref.get("metal_step_stream") as AudioStream if _player_ref else null)
			vol_offset = 1.0
		_:
			st = npc_wood_step_stream if npc_wood_step_stream != null else (_player_ref.get("wood_step_stream") as AudioStream if _player_ref else null)
	if st == null:
		return
	_npc_footstep_audio.stream = st
	_npc_footstep_audio.volume_db = npc_step_volume_db + vol_offset + randf_range(-1.5, 1.0)
	_npc_footstep_audio.pitch_scale = randf_range(0.92, 1.12)
	_npc_footstep_audio.play()


func set_player_shower_on(on: bool) -> void:
	player_shower_on = on
	_sync_shower_prompt()
	_refresh_shower_state(false)


func _sync_shower_prompt() -> void:
	if _shower_interact_area == null or not is_instance_valid(_shower_interact_area):
		var sr := get_tree().current_scene if get_tree() else null
		if sr != null:
			_shower_interact_area = sr.find_child("ShowerInteractArea", true, false)
	if _shower_interact_area != null:
		_shower_interact_area.set("prompt_text", "Wyłącz prysznic" if player_shower_on else "Włącz prysznic")


func _refresh_shower_state(immediate: bool) -> void:
	var should_run := player_shower_on or _npc_in_shower
	if should_run != shower_active or immediate:
		_set_shower_active(should_run, immediate)


func _update_shower_audio(pos: Vector3) -> void:
	if _shower_audio == null:
		return
	var in_shower := pos.y < 2.8 and pos.x >= 3.0 and pos.x <= 4.4 and pos.z <= -8.35 and pos.z >= -9.65
	if in_shower != _npc_in_shower:
		var was_in := _npc_in_shower
		_npc_in_shower = in_shower
		# Po zakończeniu kąpieli przez Magician resetujemy też ręczny włącznik gracza.
		if was_in and not in_shower:
			player_shower_on = false
			_sync_shower_prompt()
		_refresh_shower_state(false)


func _set_shower_active(active: bool, immediate: bool) -> void:
	shower_active = active
	if _shower_water == null or not is_instance_valid(_shower_water) or _shower_mist == null or not is_instance_valid(_shower_mist):
		var sr := get_tree().current_scene if get_tree() else null
		if sr != null:
			_shower_water = sr.find_child("ShowerWater", true, false) as GPUParticles3D
			_shower_mist = sr.find_child("ShowerMist", true, false) as GPUParticles3D
	if _shower_water != null:
		_shower_water.emitting = active
	if _shower_mist != null:
		_shower_mist.emitting = active
	if _shower_fade_tween and _shower_fade_tween.is_valid():
		_shower_fade_tween.kill()
	_shower_fade_tween = null
	if _shower_audio == null:
		return
	if immediate:
		if active:
			_shower_audio.volume_db = shower_volume_db
			if not _shower_audio.playing:
				_shower_audio.play()
		else:
			_shower_audio.stop()
			_shower_audio.volume_db = -45.0
		return
	if active:
		if not _shower_audio.playing:
			_shower_audio.volume_db = -45.0
			_shower_audio.play()
		_shower_fade_tween = create_tween()
		_shower_fade_tween.tween_property(_shower_audio, "volume_db", shower_volume_db, 0.6)
	else:
		_shower_fade_tween = create_tween()
		_shower_fade_tween.tween_property(_shower_audio, "volume_db", -45.0, 0.9)
		_shower_fade_tween.tween_callback(_shower_audio.stop)


func _create_shower_loop_sfx() -> AudioStreamWAV:
	var sample_rate := 22050
	var duration := 2.0
	var sample_count := int(sample_rate * duration)
	var fade_len := int(sample_rate * 0.12)
	var rng := RandomNumberGenerator.new()
	rng.seed = 9091
	var raw := PackedFloat32Array()
	raw.resize(sample_count)
	var lp := 0.0
	var prev_lp := 0.0
	var max_abs := 0.0001
	for i in range(sample_count):
		var white := rng.randf_range(-1.0, 1.0)
		lp = lerpf(lp, white, 0.28)
		# Lekki szum wody (szum różowo-pasmowy + delikatny syk kropel).
		var v := (lp - prev_lp * 0.55) * 0.75 + white * 0.12
		prev_lp = lp
		raw[i] = v
		max_abs = maxf(max_abs, absf(v))

	var data := PackedByteArray()
	data.resize(sample_count * 2)
	var gain := 0.55 / max_abs
	for i in range(sample_count):
		var s := raw[i]
		# Krótki crossfade na końcu, żeby pętla nie klikała.
		if i < fade_len:
			var t := float(i) / float(fade_len)
			s = lerpf(raw[sample_count - fade_len + i], raw[i], t)
		var out_s := clampf(s * gain, -1.0, 1.0)
		data.encode_s16(i * 2, clampi(int(round(out_s * 32767.0)), -32768, 32767))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = sample_count
	wav.data = data
	return wav


func _get_towel_outfit_index() -> int:
	for i in range(outfits.size()):
		if outfits[i] != null and String(outfits[i].name) == "Body_BathTowelColored":
			return i
	return -1


func _update_bathroom_outfit(pos: Vector3, delta: float) -> void:
	if not auto_bathroom_towel:
		return
	if _bathroom_outfit_cooldown > 0.0:
		_bathroom_outfit_cooldown = maxf(_bathroom_outfit_cooldown - delta, 0.0)
		return
	var towel_idx := _get_towel_outfit_index()
	if towel_idx < 0:
		return
	# Histereza na progu Door_PolygonRoom (x = 3.10): wejście >= 3.45, wyjście <= 3.05.
	if not _in_bathroom_towel_mode:
		var entered_bath := pos.y < 2.8 and pos.x >= 3.45 and pos.x <= 8.45 and pos.z >= -9.55 and pos.z <= -3.65
		if entered_bath and current_index != towel_idx:
			_outfit_before_bathroom = current_index
			_in_bathroom_towel_mode = true
			_bathroom_outfit_cooldown = 0.6
			_apply_outfit(towel_idx, true)
	else:
		var exited_bath := pos.y >= 2.8 or pos.x <= 3.05 or pos.x > 8.6 or pos.z < -9.7 or pos.z > -3.5
		if exited_bath:
			var restore_idx := _outfit_before_bathroom
			_in_bathroom_towel_mode = false
			_outfit_before_bathroom = -1
			_bathroom_outfit_cooldown = 0.6
			if restore_idx >= 0 and restore_idx < outfits.size():
				_apply_outfit(restore_idx, true)


func next_outfit() -> void:
	if outfits.is_empty():
		return
	_in_bathroom_towel_mode = false
	_outfit_before_bathroom = -1
	_apply_outfit((current_index + 1) % outfits.size(), true)


func select_outfit(target_idx: int) -> void:
	if outfits.is_empty():
		return
	_in_bathroom_towel_mode = false
	_outfit_before_bathroom = -1
	_apply_outfit(target_idx, true)


func get_outfit_display_names() -> Array[String]:
	var names: Array[String] = []
	for mesh_inst in outfits:
		if mesh_inst == null:
			names.append("(pusty)")
		else:
			names.append(_format_outfit_name(String(mesh_inst.name)))
	return names


func _format_outfit_name(raw_name: String) -> String:
	match raw_name:
		"Body_ColoredEyebrows":
			return "Klasyczny (Colored Eyebrows)"
		"Body_BaseWhiteColored":
			return "Biała sukienka (Base White Colored)"
		"Body_BathTowelColored":
			return "Ręcznik (Bath Towel Colored)"
		"Body_SchoolDayColored":
			return "Mundurek szkolny (School Day Colored)"
	var cleaned := raw_name.trim_prefix("Body_")
	return cleaned.replace("_", " ")


func _apply_outfit(target_idx: int, log_change: bool) -> void:
	if outfits.is_empty():
		return
	current_index = posmod(target_idx, outfits.size())
	var active_mesh := outfits[current_index]
	for i in range(outfits.size()):
		var mesh_inst := outfits[i]
		if mesh_inst == null:
			continue
		mesh_inst.layers = 2
		mesh_inst.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		mesh_inst.visible = (i == current_index)

	var skel := get_node_or_null("GeneralSkeleton")
	if skel:
		var is_player := (character_label == "Player")
		var head_mask := 4 if is_player else 2
		var hair_proxy := skel.get_node_or_null("HairShadowProxy") as MeshInstance3D
		var face_proxy := skel.get_node_or_null("FaceShadowProxy") as MeshInstance3D
		var has_hair_proxy := is_player and hair_proxy != null and hair_proxy.mesh != null
		var has_face_proxy := is_player and face_proxy != null and face_proxy.mesh != null
		for child in skel.get_children():
			if child is MeshInstance3D:
				if child.name == "Hair":
					child.layers = head_mask
					child.visible = true
					child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if has_hair_proxy else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				elif child.name == "Face":
					child.layers = head_mask
					child.visible = true
					child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if has_face_proxy else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				elif child.name in ["HairShadowProxy", "FaceShadowProxy"]:
					child.layers = 2
					child.visible = is_player
					child.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
				elif child != active_mesh:
					child.visible = false

	if log_change and active_mesh != null:
		var label: String = character_label if not character_label.is_empty() else String(name)
		print("[%s] Aktywny strój: %s" % [label, active_mesh.name])


## Ustawia parametr blood_amount (0.0..1.0) w cel_shading.gdshader na materiałach ubrań oraz skóry postaci.
func set_blood_amount(amount: float, include_skin: bool = true, include_face: bool = true) -> void:
	blood_amount = clampf(amount, 0.0, 1.0)
	_apply_blood_to_outfits(include_skin and include_body_skin_blood, include_face and include_face_blood)


func get_blood_amount() -> float:
	return blood_amount


func _apply_blood_to_outfits(include_skin: bool = true, include_face: bool = true) -> void:
	for mesh_inst in outfits:
		if mesh_inst == null or not is_instance_valid(mesh_inst) or mesh_inst.mesh == null:
			continue
		_apply_blood_to_mesh(mesh_inst, blood_amount, include_skin, false)

	if include_face and _skeleton != null:
		var face_node := _skeleton.get_node_or_null("Face") as MeshInstance3D
		if face_node != null and is_instance_valid(face_node) and face_node.mesh != null:
			_apply_blood_to_mesh(face_node, blood_amount * face_blood_scale, true, true)


func _apply_blood_to_mesh(mesh_inst: MeshInstance3D, target_amount: float, include_skin: bool, is_face_mesh: bool) -> void:
	var surf_count := mesh_inst.mesh.get_surface_count()
	for surf_idx in range(surf_count):
		var mat := mesh_inst.get_surface_override_material(surf_idx)
		if mat == null:
			mat = mesh_inst.mesh.surface_get_material(surf_idx)
		if not (mat is ShaderMaterial):
			continue
		if hidden_hat_material != null and mat == hidden_hat_material:
			continue
		var shader_mat := mat as ShaderMaterial
		if not _is_blood_surface(mesh_inst, shader_mat, include_skin, is_face_mesh):
			continue
		if not _unique_blood_mats.has(shader_mat):
			if target_amount <= 0.001:
				continue
			var cloned := shader_mat.duplicate() as ShaderMaterial
			mesh_inst.set_surface_override_material(surf_idx, cloned)
			_unique_blood_mats[cloned] = true
			shader_mat = cloned
		shader_mat.set_shader_parameter("blood_amount", target_amount)


func _is_blood_surface(mesh_inst: MeshInstance3D, shader_mat: ShaderMaterial, include_skin: bool, is_face_mesh: bool) -> bool:
	var mat_id := "%s %s" % [String(shader_mat.resource_name), String(shader_mat.resource_path)]
	if is_face_mesh:
		return "Face_00_SKIN" in mat_id
	if "_HAIR" in mat_id:
		return false
	if include_skin:
		return true
	if "_SKIN" in mat_id:
		return String(mesh_inst.name) == "Body_BaseWhiteColored"
	return true
