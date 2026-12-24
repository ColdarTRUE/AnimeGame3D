extends SkeletonModifier3D

@export var look_target: Node3D
@export var head_look_modifier: LookAtModifier3D
@export var head_bone: StringName = &"Head"
@export var left_eye_bone: StringName = &"LeftEye"
@export var right_eye_bone: StringName = &"RightEye"

@export_group("Zakres i płynność wzroku")
@export_range(0.0, 30.0, 0.5) var max_eye_yaw_deg: float = 10.0
@export_range(0.0, 25.0, 0.5) var max_eye_pitch_deg: float = 8.0
## Maksymalny dystans śledzenia (0 lub mniej oznacza brak limitu odległości).
@export var max_distance: float = 0.0
## Minimalna wirtualna odległość pozioma celu, aby uniknąć zeza z bardzo bliska.
@export var min_look_distance: float = 0.8
@export_range(0.0, 180.0, 1.0) var max_head_yaw_deg: float = 55.0
@export_range(0.0, 90.0, 1.0) var max_head_pitch_deg: float = 25.0
@export_range(1.0, 25.0, 0.5) var eye_smooth_speed: float = 10.0
@export_range(0.0, 1.0, 0.05) var sit_influence: float = 0.0
@export var sit_blend_speed: float = 5.0

var _head_idx: int = -1
var _left_eye_idx: int = -1
var _right_eye_idx: int = -1
var _current_yaw_rad: float = 0.0
var _current_pitch_rad: float = 0.0


func _ready() -> void:
	_resolve_target()
	_cache_bones(get_skeleton())


func _resolve_target() -> void:
	if look_target == null and head_look_modifier != null:
		look_target = head_look_modifier.get("look_target") as Node3D
	if look_target == null:
		var current_scene := get_tree().current_scene if get_tree() else null
		if current_scene:
			var player := current_scene.find_child("Player", true, false)
			if player:
				look_target = player.find_child("EyeTarget", true, false) as Node3D
				if look_target == null:
					look_target = player.find_child("Camera3D", true, false) as Node3D


func _cache_bones(skeleton: Skeleton3D) -> void:
	if skeleton == null:
		return
	_head_idx = skeleton.find_bone(head_bone)
	_left_eye_idx = skeleton.find_bone(left_eye_bone)
	_right_eye_idx = skeleton.find_bone(right_eye_bone)


func _process(delta: float) -> void:
	var skeleton := get_skeleton()
	var npc := skeleton.get_parent() if skeleton else null
	var npc_sitting := npc != null and bool(npc.get("is_sitting"))
	var npc_sit_transitioning := npc != null and bool(npc.get("_is_sit_transitioning"))
	var target_inf := 0.0 if npc_sit_transitioning else (sit_influence if npc_sitting else 1.0)
	var t := clampf(1.0 - exp(-sit_blend_speed * maxf(delta, 0.0001)), 0.0, 1.0)
	influence = lerpf(influence, target_inf, t)
	if absf(influence - target_inf) < 0.001:
		influence = target_inf


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return
	if _head_idx < 0 or (_left_eye_idx < 0 and _right_eye_idx < 0):
		_cache_bones(skeleton)
		if _head_idx < 0 or (_left_eye_idx < 0 and _right_eye_idx < 0):
			return

	if look_target == null or not is_instance_valid(look_target):
		_resolve_target()

	var head_gp := skeleton.get_bone_global_pose(_head_idx)
	var target_yaw_rad := 0.0
	var target_pitch_rad := 0.0

	var head_timed_out := (
		head_look_modifier != null
		and head_look_modifier.has_method("is_side_glance_timed_out")
		and bool(head_look_modifier.call("is_side_glance_timed_out"))
	)

	var npc := skeleton.get_parent()
	var npc_sitting := npc != null and bool(npc.get("is_sitting"))
	var npc_sit_transitioning := npc != null and bool(npc.get("_is_sit_transitioning"))
	if not npc_sit_transitioning and not head_timed_out and look_target != null and is_instance_valid(look_target):
		var mid_eye_origin := Vector3.ZERO
		var eye_count := 0
		if _left_eye_idx >= 0:
			mid_eye_origin += skeleton.get_bone_rest(_left_eye_idx).origin
			eye_count += 1
		if _right_eye_idx >= 0:
			mid_eye_origin += skeleton.get_bone_rest(_right_eye_idx).origin
			eye_count += 1
		if eye_count > 0:
			mid_eye_origin /= float(eye_count)

		var mid_eye_world := skeleton.to_global(head_gp * mid_eye_origin)
		var effective_target_pos := _compute_clamped_target_pos(skeleton, mid_eye_world)
		var yaw_cone := 35.0 if npc_sitting else max_head_yaw_deg
		var pitch_cone := 18.0 if npc_sitting else max_head_pitch_deg
		if _is_target_in_view(skeleton, mid_eye_world, effective_target_pos, yaw_cone, pitch_cone):
			var head_world_basis := (skeleton.global_transform.basis * head_gp.basis).orthonormalized()
			var local_dir := (head_world_basis.inverse() * (effective_target_pos - mid_eye_world)).normalized()
			if local_dir.z > 0.01:
				var yaw_limit := deg_to_rad(max_eye_yaw_deg)
				var pitch_limit := deg_to_rad(max_eye_pitch_deg)
				target_yaw_rad = clampf(atan2(local_dir.x, maxf(local_dir.z, 0.001)), -yaw_limit, yaw_limit)
				var horiz_len := Vector2(local_dir.x, local_dir.z).length()
				target_pitch_rad = clampf(atan2(-local_dir.y, maxf(horiz_len, 0.001)), -pitch_limit, pitch_limit)

	var t := clampf(1.0 - exp(-eye_smooth_speed * maxf(delta, 0.0001)), 0.0, 1.0)
	_current_yaw_rad = lerpf(_current_yaw_rad, target_yaw_rad, t)
	_current_pitch_rad = lerpf(_current_pitch_rad, target_pitch_rad, t)

	if absf(_current_yaw_rad) < 0.0005 and absf(_current_pitch_rad) < 0.0005 and is_zero_approx(target_yaw_rad) and is_zero_approx(target_pitch_rad):
		_current_yaw_rad = 0.0
		_current_pitch_rad = 0.0
		return

	var q_in_head := Quaternion(Vector3.UP, _current_yaw_rad) * Quaternion(Vector3.RIGHT, _current_pitch_rad)
	var offset_basis := Basis(q_in_head)

	for eye_idx in [_left_eye_idx, _right_eye_idx]:
		if eye_idx >= 0:
			var eye_rest := skeleton.get_bone_rest(eye_idx)
			var new_eye_basis := (head_gp.basis * offset_basis * eye_rest.basis).orthonormalized()
			var new_eye_origin := head_gp * eye_rest.origin
			skeleton.set_bone_global_pose(eye_idx, Transform3D(new_eye_basis, new_eye_origin))


func _compute_clamped_target_pos(skeleton: Skeleton3D, eye_world_pos: Vector3) -> Vector3:
	var raw_pos := look_target.global_position
	if min_look_distance <= 0.0:
		return raw_pos
	var to_target := raw_pos - eye_world_pos
	if to_target.length() >= min_look_distance:
		return raw_pos
	var horiz := Vector3(to_target.x, 0.0, to_target.z)
	var horiz_dir: Vector3
	if horiz.length_squared() > 0.00001:
		horiz_dir = horiz.normalized()
	else:
		var skel_fwd := skeleton.global_transform.basis.z
		var fallback_horiz := Vector3(skel_fwd.x, 0.0, skel_fwd.z)
		horiz_dir = fallback_horiz.normalized() if fallback_horiz.length_squared() > 0.00001 else Vector3.FORWARD
	return Vector3(
		eye_world_pos.x + horiz_dir.x * min_look_distance,
		raw_pos.y,
		eye_world_pos.z + horiz_dir.z * min_look_distance
	)


func _is_target_in_view(skeleton: Skeleton3D, eye_world_pos: Vector3, target_pos: Vector3, yaw_limit: float = -1.0, pitch_limit: float = -1.0) -> bool:
	var to_target := target_pos - eye_world_pos
	var dist := to_target.length()
	if (max_distance > 0.0 and dist > max_distance) or dist < 0.001:
		return false

	var skel_basis := skeleton.global_transform.basis.orthonormalized()
	var dir := to_target / dist
	var forward_dot := dir.dot(skel_basis.z)
	var right_dot := dir.dot(skel_basis.x)
	var up_dot := dir.dot(skel_basis.y)

	var yaw_deg := rad_to_deg(atan2(absf(right_dot), forward_dot))
	var horiz_len := Vector2(right_dot, forward_dot).length()
	var pitch_deg := rad_to_deg(atan2(absf(up_dot), horiz_len))
	var eff_yaw := max_head_yaw_deg if yaw_limit < 0.0 else yaw_limit
	var eff_pitch := max_head_pitch_deg if pitch_limit < 0.0 else pitch_limit
	return yaw_deg <= eff_yaw and pitch_deg <= eff_pitch
