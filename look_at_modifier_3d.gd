extends LookAtModifier3D

@export var look_target: Node3D
## Maksymalny dystans śledzenia (0 lub mniej oznacza brak limitu odległości).
@export var max_distance: float = 0.0
## Minimalna wirtualna odległość pozioma od głowy przy podejściu bardzo blisko.
@export var min_look_distance: float = 0.8
@export_range(0.0, 180.0, 1.0) var max_horizontal_angle_deg: float = 55.0
@export_range(0.0, 90.0, 1.0) var max_vertical_angle_deg: float = 25.0
@export_range(0.0, 1.0, 0.05) var sit_influence: float = 0.9
@export_range(0.0, 180.0, 1.0) var sit_max_horizontal_angle_deg: float = 75.0
@export_range(0.0, 90.0, 1.0) var sit_max_vertical_angle_deg: float = 18.0
@export var blend_speed: float = 4.0
## Po jakim czasie (w sekundach) patrzenia w skrajnym kącie bocznym Magician wraca głową do pozycji neutralnej.
@export var side_glance_timeout: float = 2.0
@export_range(0.0, 180.0, 1.0) var side_glance_angle_deg: float = 42.0
@export_range(0.0, 90.0, 1.0) var side_glance_resume_angle_deg: float = 35.0

var _clamped_target: Node3D
var _side_glance_timer: float = 0.0
var _side_glance_timed_out: bool = false

func _ready() -> void:
	_resolve_target()
	_clamped_target = Node3D.new()
	_clamped_target.name = "LookAtClampedTarget"
	_clamped_target.top_level = true
	add_child(_clamped_target)
	if look_target != null and is_instance_valid(look_target):
		_clamped_target.global_position = _compute_clamped_target_position()
	set_target_node(get_path_to(_clamped_target))


func _resolve_target() -> void:
	if look_target == null and target_node != NodePath():
		var candidate := get_node_or_null(target_node) as Node3D
		if candidate != null and candidate != _clamped_target:
			look_target = candidate

	if look_target == null:
		var current_scene := get_tree().current_scene if get_tree() else null
		if current_scene:
			var player := current_scene.find_child("Player", true, false)
			if player:
				look_target = player.find_child("EyeTarget", true, false) as Node3D
				if look_target == null:
					look_target = player.find_child("Camera3D", true, false) as Node3D


func _process(delta: float) -> void:
	var t := clampf(1.0 - exp(-blend_speed * maxf(delta, 0.0001)), 0.0, 1.0)
	if look_target == null or not is_instance_valid(look_target):
		_resolve_target()
	if look_target == null or not is_instance_valid(look_target):
		_reset_side_glance_state()
		influence = lerpf(influence, 0.0, t)
		if influence < 0.001:
			influence = 0.0
		return

	var clamped_pos := _compute_clamped_target_position()
	if _clamped_target != null:
		_clamped_target.global_position = clamped_pos

	var angles := _compute_target_angles(clamped_pos)
	var skel := get_skeleton()
	var npc := skel.get_parent() if skel else null
	var npc_sitting := npc != null and bool(npc.get("is_sitting"))
	var npc_sit_transitioning := npc != null and bool(npc.get("_is_sit_transitioning"))
	var talk_area := npc.get_node_or_null("TalkArea") if npc else null
	var npc_talking := talk_area != null and bool(talk_area.get("is_talking"))
	var yaw_lim := sit_max_horizontal_angle_deg if npc_sitting else max_horizontal_angle_deg
	var pitch_lim := sit_max_vertical_angle_deg if npc_sitting else max_vertical_angle_deg
	# Na kanapie gracz siedzi dokładnie z boku (~90°); nie zeruj influence, bo kość i tak ogranicza primary_limit_angle.
	var view_yaw_lim := (yaw_lim + 25.0) if npc_sitting else yaw_lim
	var in_view := _is_angles_in_view(angles, view_yaw_lim, pitch_lim)
	if npc_talking:
		_reset_side_glance_state()
	else:
		_update_side_glance_timeout(delta, angles.x, in_view, yaw_lim)

	var target_inf := sit_influence if npc_sitting else 1.0
	var desired_influence := target_inf if (not npc_sit_transitioning and in_view and not _side_glance_timed_out) else 0.0
	influence = lerpf(influence, desired_influence, t)
	if absf(influence - desired_influence) < 0.001:
		influence = desired_influence


func is_side_glance_timed_out() -> bool:
	return _side_glance_timed_out


func _reset_side_glance_state() -> void:
	_side_glance_timer = 0.0
	_side_glance_timed_out = false


func _update_side_glance_timeout(delta: float, yaw_deg: float, in_view: bool, yaw_limit: float = -1.0) -> void:
	var eff_yaw_limit := max_horizontal_angle_deg if yaw_limit < 0.0 else yaw_limit
	if yaw_deg > eff_yaw_limit + 15.0:
		_reset_side_glance_state()
		return
	if _side_glance_timed_out:
		if yaw_deg <= side_glance_resume_angle_deg:
			_reset_side_glance_state()
		return
	if in_view and side_glance_timeout > 0.0 and yaw_deg >= side_glance_angle_deg:
		_side_glance_timer += delta
		if _side_glance_timer >= side_glance_timeout:
			_side_glance_timed_out = true
	else:
		_side_glance_timer = maxf(0.0, _side_glance_timer - delta)


func _compute_clamped_target_position() -> Vector3:
	var raw_pos := look_target.global_position
	if min_look_distance <= 0.0:
		return raw_pos

	var skeleton := get_skeleton()
	var head_global_pos := global_position
	if skeleton != null and bone >= 0:
		head_global_pos = skeleton.to_global(skeleton.get_bone_global_pose(bone).origin)

	var to_target := raw_pos - head_global_pos
	if to_target.length() >= min_look_distance:
		return raw_pos

	var horiz := Vector3(to_target.x, 0.0, to_target.z)
	var horiz_dir: Vector3
	if horiz.length_squared() > 0.00001:
		horiz_dir = horiz.normalized()
	elif skeleton != null:
		var skel_fwd := skeleton.global_transform.basis.z
		var fallback_horiz := Vector3(skel_fwd.x, 0.0, skel_fwd.z)
		horiz_dir = fallback_horiz.normalized() if fallback_horiz.length_squared() > 0.00001 else Vector3.FORWARD
	else:
		horiz_dir = Vector3.FORWARD

	return Vector3(
		head_global_pos.x + horiz_dir.x * min_look_distance,
		raw_pos.y,
		head_global_pos.z + horiz_dir.z * min_look_distance
	)


func _compute_target_angles(target_world_pos: Vector3) -> Vector3:
	var skeleton := get_skeleton()
	if skeleton == null or bone < 0:
		var fallback_dist := global_position.distance_to(target_world_pos)
		return Vector3(0.0, 0.0, fallback_dist)

	var head_global_pos := skeleton.to_global(skeleton.get_bone_global_pose(bone).origin)
	var to_target := target_world_pos - head_global_pos
	var dist := to_target.length()
	if dist < 0.001:
		return Vector3(180.0, 90.0, dist)

	# Przód postaci w przestrzeni globalnej to skeleton.global_transform.basis.z
	var skel_basis := skeleton.global_transform.basis.orthonormalized()
	var face_forward := skel_basis.z
	var face_up := skel_basis.y
	var face_right := skel_basis.x

	var dir := to_target / dist
	var forward_dot := dir.dot(face_forward)
	var right_dot := dir.dot(face_right)
	var up_dot := dir.dot(face_up)

	# Kąt poziomy (yaw) względem przodu twarzy: 0° z przodu, 180° za plecami
	var yaw_deg := rad_to_deg(atan2(absf(right_dot), forward_dot))
	var horiz_len := Vector2(right_dot, forward_dot).length()
	var pitch_deg := rad_to_deg(atan2(absf(up_dot), horiz_len))
	return Vector3(yaw_deg, pitch_deg, dist)


func _is_angles_in_view(angles: Vector3, yaw_limit: float = -1.0, pitch_limit: float = -1.0) -> bool:
	var dist := angles.z
	if (max_distance > 0.0 and dist > max_distance) or dist < 0.001:
		return false
	var eff_yaw := max_horizontal_angle_deg if yaw_limit < 0.0 else yaw_limit
	var eff_pitch := max_vertical_angle_deg if pitch_limit < 0.0 else pitch_limit
	return angles.x <= eff_yaw and angles.y <= eff_pitch
