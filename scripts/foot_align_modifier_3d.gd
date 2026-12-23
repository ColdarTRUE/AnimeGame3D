extends SkeletonModifier3D

@export var left_foot_ray: RayCast3D
@export var right_foot_ray: RayCast3D
@export var left_foot_bone: StringName = &"LeftFoot"
@export var right_foot_bone: StringName = &"RightFoot"
@export var left_lower_leg_bone: StringName = &"LeftLowerLeg"
@export var right_lower_leg_bone: StringName = &"RightLowerLeg"
@export var left_toes_bone: StringName = &"LeftToes"
@export var right_toes_bone: StringName = &"RightToes"
@export var death_pose_mode: bool = false

@export_group("Dopasowanie stóp")
## Stała korekta pochylenia palców (ujemna opuszcza palce w dół, dodatnia unosi w górę).
@export_range(-45.0, 45.0, 0.5) var foot_pitch_offset_deg: float = 0.0
@export_range(0.0, 1.0, 0.05) var foot_align_strength: float = 1.0
@export_range(0.0, 60.0, 1.0) var max_foot_angle_deg: float = 35.0
@export_range(0.10, 0.50, 0.01) var foot_ground_max_height: float = 0.28
@export_range(1.0, 30.0, 0.5) var foot_smooth_speed: float = 18.0

# Domyślne osie wynikające z bind pose siatki Body względem kości LeftFoot/RightFoot w GeneralSkeleton
const DEFAULT_SOLE_UP_LOCAL := Vector3(0.0, -0.5324667, 0.8464511)
const DEFAULT_SOLE_FWD_LOCAL := Vector3(0.0, 0.8464510, 0.5324668)
const DEFAULT_PITCH_AXIS_LOCAL := Vector3(1.0, 0.0, 0.0)

var _left_smooth_weight: float = 0.0
var _right_smooth_weight: float = 0.0
var _left_smooth_normal: Vector3 = Vector3.UP
var _right_smooth_normal: Vector3 = Vector3.UP

var _left_sole_up_local: Vector3 = DEFAULT_SOLE_UP_LOCAL
var _right_sole_up_local: Vector3 = DEFAULT_SOLE_UP_LOCAL
var _left_sole_fwd_local: Vector3 = DEFAULT_SOLE_FWD_LOCAL
var _right_sole_fwd_local: Vector3 = DEFAULT_SOLE_FWD_LOCAL
var _left_pitch_axis_local: Vector3 = DEFAULT_PITCH_AXIS_LOCAL
var _right_pitch_axis_local: Vector3 = DEFAULT_PITCH_AXIS_LOCAL

var _left_visual_pitch_deg: float = 0.0
var _right_visual_pitch_deg: float = 0.0


func _ready() -> void:
	if left_foot_ray == null:
		left_foot_ray = get_node_or_null("../../../FootRayLeft") as RayCast3D
	if right_foot_ray == null:
		right_foot_ray = get_node_or_null("../../../FootRayRight") as RayCast3D
	_detect_foot_skin_axes()


func reset_smoothing() -> void:
	_left_smooth_weight = 0.0
	_right_smooth_weight = 0.0
	_left_smooth_normal = Vector3.UP
	_right_smooth_normal = Vector3.UP


func get_visual_pitch_angles_deg() -> Vector2:
	return Vector2(_left_visual_pitch_deg, _right_visual_pitch_deg)


func _detect_foot_skin_axes() -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return

	var skin: Skin = null
	for child in skeleton.get_children():
		if child is MeshInstance3D:
			var mesh_inst := child as MeshInstance3D
			if mesh_inst.skin != null:
				skin = mesh_inst.skin
				if mesh_inst.name == &"Body":
					break
	if skin == null:
		return

	for i in range(skin.get_bind_count()):
		var bname := skin.get_bind_name(i)
		if bname == left_foot_bone:
			var b := skin.get_bind_pose(i).basis.orthonormalized()
			_left_sole_up_local = b.y.normalized()
			_left_sole_fwd_local = b.z.normalized()
			_left_pitch_axis_local = (-b.x).normalized()
		elif bname == right_foot_bone:
			var b := skin.get_bind_pose(i).basis.orthonormalized()
			_right_sole_up_local = b.y.normalized()
			_right_sole_fwd_local = b.z.normalized()
			_right_pitch_axis_local = (-b.x).normalized()


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	if skeleton == null:
		return

	var safe_delta := clampf(delta, 0.001, 0.1)
	var left_idx := skeleton.find_bone(left_foot_bone)
	var right_idx := skeleton.find_bone(right_foot_bone)

	if death_pose_mode:
		_left_visual_pitch_deg = _apply_death_foot_pose(
			skeleton,
			skeleton.find_bone(left_lower_leg_bone),
			left_idx,
			skeleton.find_bone(left_toes_bone),
			_left_sole_up_local,
			_left_sole_fwd_local
		)
		_right_visual_pitch_deg = _apply_death_foot_pose(
			skeleton,
			skeleton.find_bone(right_lower_leg_bone),
			right_idx,
			skeleton.find_bone(right_toes_bone),
			_right_sole_up_local,
			_right_sole_fwd_local
		)
		return

	if left_idx >= 0:
		var left_res := _align_foot_bone(
			skeleton, left_idx, left_foot_ray,
			_left_sole_up_local, _left_sole_fwd_local, _left_pitch_axis_local,
			_left_smooth_weight, _left_smooth_normal, safe_delta
		)
		_left_smooth_weight = left_res[0]
		_left_smooth_normal = left_res[1]
		_left_visual_pitch_deg = left_res[2]

	if right_idx >= 0:
		var right_res := _align_foot_bone(
			skeleton, right_idx, right_foot_ray,
			_right_sole_up_local, _right_sole_fwd_local, _right_pitch_axis_local,
			_right_smooth_weight, _right_smooth_normal, safe_delta
		)
		_right_smooth_weight = right_res[0]
		_right_smooth_normal = right_res[1]
		_right_visual_pitch_deg = right_res[2]


func _apply_death_foot_pose(
	skeleton: Skeleton3D,
	leg_idx: int,
	foot_idx: int,
	toes_idx: int,
	sole_up_local: Vector3,
	sole_fwd_local: Vector3
) -> float:
	if leg_idx < 0 or foot_idx < 0:
		return 0.0

	var leg_gp := skeleton.get_bone_global_pose(leg_idx)
	var foot_gp := skeleton.get_bone_global_pose(foot_idx)
	var su := sole_up_local.normalized()
	var sf := sole_fwd_local.normalized()

	# Kość LowerLeg w GeneralSkeleton: -Y wskazuje w górę wzdłuż piszczeli, -Z przód goleni, +X w lewo.
	var shin_up := (-leg_gp.basis.y).normalized()
	var shin_fwd := (-leg_gp.basis.z).normalized()
	var shin_left := leg_gp.basis.x.normalized()

	# Neutralna pozycja stopy podczas śmierci/ragdolla (~100° od piszczeli), aby usunąć
	# domyślne zadarcie palców (~32° z bind pose VRoid) oraz skręcenia z animacji Mixamo.
	var relaxed_pitch := deg_to_rad(-10.0)
	var target_sole_up := (shin_up * cos(relaxed_pitch) - shin_fwd * sin(relaxed_pitch)).normalized()
	var target_sole_fwd := (shin_fwd * cos(relaxed_pitch) + shin_up * sin(relaxed_pitch)).normalized()
	var target_sole_right := target_sole_fwd.cross(target_sole_up).normalized()
	target_sole_up = target_sole_right.cross(target_sole_fwd).normalized()

	var local_right := sf.cross(su).normalized()
	var local_fwd := sf
	var local_up := local_right.cross(local_fwd).normalized()
	var local_frame := Basis(local_right, local_up, local_fwd)
	var target_frame := Basis(target_sole_right, target_sole_up, target_sole_fwd)
	var neutral_foot_b := (target_frame * local_frame.inverse()).orthonormalized()

	var cur_sf := (foot_gp.basis * sf).normalized()
	var cur_ang_deg := rad_to_deg(acos(clampf(cur_sf.dot(shin_up), -1.0, 1.0)))
	var final_foot_b := neutral_foot_b
	if cur_ang_deg > 98.0 and shin_left.length_squared() > 0.0001:
		var extra_pitch := clampf(deg_to_rad(cur_ang_deg - 100.0), 0.0, deg_to_rad(18.0))
		final_foot_b = (Basis(shin_left.normalized(), -extra_pitch) * neutral_foot_b).orthonormalized()

	var new_foot_gp := Transform3D(final_foot_b, foot_gp.origin)
	skeleton.set_bone_global_pose(foot_idx, new_foot_gp)
	if toes_idx >= 0:
		skeleton.set_bone_global_pose(toes_idx, new_foot_gp * skeleton.get_bone_rest(toes_idx))

	var sole_fwd_skel := (final_foot_b * sf).normalized()
	return rad_to_deg(asin(clampf(sole_fwd_skel.y, -1.0, 1.0)))


func _align_foot_bone(
	skeleton: Skeleton3D,
	foot_idx: int,
	ray: RayCast3D,
	sole_up_local: Vector3,
	sole_fwd_local: Vector3,
	pitch_axis_local: Vector3,
	prev_weight: float,
	prev_normal: Vector3,
	delta: float
) -> Array:
	var parent_idx := skeleton.get_bone_parent(foot_idx)
	if parent_idx < 0:
		return [prev_weight, prev_normal, 0.0]

	var anim_global_basis := skeleton.get_bone_global_pose(foot_idx).basis.orthonormalized()

	var target_weight := 0.0
	var target_skel_normal := Vector3.UP
	if ray != null and ray.enabled and ray.is_colliding():
		var hit_y := ray.get_collision_point().y
		var foot_world_y := skeleton.to_global(skeleton.get_bone_global_pose(foot_idx).origin).y
		var height_above_floor := foot_world_y - hit_y
		if height_above_floor <= foot_ground_max_height:
			# Kość stopy w spoczynku leży ~0.10 m nad podeszwą buta
			var full_contact_height := 0.145
			var height_factor := clampf(
				(foot_ground_max_height - height_above_floor) / maxf(foot_ground_max_height - full_contact_height, 0.02),
				0.0,
				1.0
			)
			target_weight = foot_align_strength * height_factor

			var world_normal := ray.get_collision_normal().normalized()
			var skel_normal := (skeleton.global_transform.basis.inverse() * world_normal).normalized()
			target_skel_normal = _clamp_normal_angle(skel_normal, Vector3.UP, deg_to_rad(max_foot_angle_deg))

	var t := clampf(foot_smooth_speed * delta, 0.0, 1.0)
	var smooth_weight := lerpf(prev_weight, target_weight, t)
	var smooth_normal := _smooth_direction(prev_normal, target_skel_normal, t)

	var final_basis := anim_global_basis
	if smooth_weight > 0.001:
		var cur_sole_up := anim_global_basis * sole_up_local
		# Dozwól pełne wyrównanie także offsetu bind pose (~32°), zachowując limit nachylenia podłoża
		var max_corr_rad := deg_to_rad(max_foot_angle_deg + 45.0)
		var align_quat := _clamped_shortest_arc(cur_sole_up, smooth_normal, max_corr_rad)
		var aligned_basis := (Basis(align_quat) * anim_global_basis).orthonormalized()
		var anim_quat := anim_global_basis.get_rotation_quaternion()
		var aligned_quat := aligned_basis.get_rotation_quaternion()
		final_basis = Basis(anim_quat.slerp(aligned_quat, smooth_weight)).orthonormalized()

	var pitch_rad := deg_to_rad(foot_pitch_offset_deg)
	if absf(pitch_rad) > 0.0001:
		var pitch_axis := final_basis * pitch_axis_local
		if pitch_axis.length_squared() > 0.0001:
			final_basis = (Basis(pitch_axis.normalized(), pitch_rad) * final_basis).orthonormalized()

	var parent_global_basis := skeleton.get_bone_global_pose(parent_idx).basis.orthonormalized()
	var local_rot := (parent_global_basis.inverse() * final_basis).orthonormalized().get_rotation_quaternion()
	skeleton.set_bone_pose_rotation(foot_idx, local_rot)

	var sole_fwd_skel := (final_basis * sole_fwd_local).normalized()
	var sole_pitch_deg := rad_to_deg(asin(clampf(sole_fwd_skel.y, -1.0, 1.0)))
	return [smooth_weight, smooth_normal, sole_pitch_deg]


func _smooth_direction(from_vec: Vector3, to_vec: Vector3, weight: float) -> Vector3:
	var a := from_vec.normalized() if from_vec.length_squared() > 0.0001 else Vector3.UP
	var b := to_vec.normalized() if to_vec.length_squared() > 0.0001 else Vector3.UP
	var w := clampf(weight, 0.0, 1.0)
	var angle := a.angle_to(b)
	if angle < 0.0001:
		return b
	var axis := a.cross(b)
	if axis.length_squared() > 0.0001:
		var rotated := Quaternion(axis.normalized(), angle * w) * a
		if rotated.length_squared() > 0.0001:
			return rotated.normalized()
	var blended := a.lerp(b, w)
	return blended.normalized() if blended.length_squared() > 0.0001 else b


func _clamp_normal_angle(normal: Vector3, up_ref: Vector3, max_rad: float) -> Vector3:
	if normal.length_squared() < 0.0001:
		return up_ref.normalized() if up_ref.length_squared() > 0.0001 else Vector3.UP
	var n := normal.normalized()
	var safe_up := up_ref.normalized() if up_ref.length_squared() > 0.0001 else Vector3.UP
	var angle := safe_up.angle_to(n)
	if angle <= max_rad or angle < 0.0001:
		return n
	return _smooth_direction(safe_up, n, max_rad / angle)


func _clamped_shortest_arc(from_vec: Vector3, to_vec: Vector3, max_rad: float) -> Quaternion:
	if from_vec.length_squared() < 0.0001 or to_vec.length_squared() < 0.0001:
		return Quaternion.IDENTITY
	var a := from_vec.normalized()
	var b := to_vec.normalized()
	var angle := a.angle_to(b)
	if angle < 0.0001:
		return Quaternion.IDENTITY
	var rot_angle := minf(angle, max_rad)
	var axis := a.cross(b)
	if axis.length_squared() > 0.0001:
		return Quaternion(axis.normalized(), rot_angle)
	var fallback_axis := a.cross(Vector3.RIGHT)
	if fallback_axis.length_squared() < 0.0001:
		fallback_axis = a.cross(Vector3.FORWARD)
	if fallback_axis.length_squared() > 0.0001:
		return Quaternion(fallback_axis.normalized(), rot_angle)
	return Quaternion.IDENTITY
