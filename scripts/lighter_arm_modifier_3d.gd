extends SkeletonModifier3D

## Proste 2-kościowe IK dla prawej ręki gracza, żeby w FPP podnosiła prawdziwą dłoń z zapalniczką.

@export var target_node: Node3D
@export var pole_ref_node: Node3D
@export var elbow_pole_local: Vector3 = Vector3(0.45, -0.85, 0.30)
@export var shoulder_bone: StringName = &"RightShoulder"
@export var upper_arm_bone: StringName = &"RightUpperArm"
@export var lower_arm_bone: StringName = &"RightLowerArm"
@export var hand_bone: StringName = &"RightHand"
@export_range(0.0, 1.0, 0.05) var hand_lock_weight: float = 1.0
@export_range(0.0, 45.0, 1.0) var hand_max_tilt_deg: float = 10.0

var _shoulder_idx: int = -1
var _upper_idx: int = -1
var _lower_idx: int = -1
var _hand_idx: int = -1
var _finger_indices: Array[int] = []
var _idle_finger_rots: Array[Quaternion] = []
var _has_idle_pose: bool = false
var _idle_shoulder_rot: Quaternion = Quaternion.IDENTITY
var _idle_upper_rot: Quaternion = Quaternion.IDENTITY
var _idle_lower_rot: Quaternion = Quaternion.IDENTITY
var _idle_hand_rot: Quaternion = Quaternion.IDENTITY
var _idle_hand_player_rot: Quaternion = Quaternion.IDENTITY


func capture_idle_pose(skel: Skeleton3D = null) -> void:
	var s := skel if skel != null else get_skeleton()
	if s == null:
		return
	_ensure_indices(s)
	if _shoulder_idx >= 0:
		_idle_shoulder_rot = s.get_bone_pose_rotation(_shoulder_idx)
	if _upper_idx >= 0:
		_idle_upper_rot = s.get_bone_pose_rotation(_upper_idx)
	if _lower_idx >= 0:
		_idle_lower_rot = s.get_bone_pose_rotation(_lower_idx)
	if _hand_idx >= 0:
		_idle_hand_rot = s.get_bone_pose_rotation(_hand_idx)
		var ref_basis := pole_ref_node.global_transform.basis if (pole_ref_node != null and is_instance_valid(pole_ref_node)) else s.global_transform.basis
		var hand_world_basis := s.global_transform.basis * s.get_bone_global_pose(_hand_idx).basis
		_idle_hand_player_rot = (ref_basis.inverse() * hand_world_basis).orthonormalized().get_rotation_quaternion()
	_idle_finger_rots.resize(_finger_indices.size())
	for i in range(_finger_indices.size()):
		_idle_finger_rots[i] = s.get_bone_pose_rotation(_finger_indices[i])
	_has_idle_pose = true


func _ensure_indices(skel: Skeleton3D) -> void:
	if _upper_idx >= 0:
		return
	_shoulder_idx = skel.find_bone(shoulder_bone)
	_upper_idx = skel.find_bone(upper_arm_bone)
	_lower_idx = skel.find_bone(lower_arm_bone)
	_hand_idx = skel.find_bone(hand_bone)
	_finger_indices.clear()
	if _hand_idx >= 0:
		# Zbierz automatycznie wszystkie kości będące potomkami RightHand (kciuk i 4 palce).
		for b_idx in range(skel.get_bone_count()):
			var cur := skel.get_bone_parent(b_idx)
			while cur >= 0:
				if cur == _hand_idx:
					_finger_indices.append(b_idx)
					break
				cur = skel.get_bone_parent(cur)


func _process_modification_with_delta(_delta: float) -> void:
	if target_node == null or not is_instance_valid(target_node) or influence <= 0.001:
		return
	var skel := get_skeleton()
	if skel == null:
		return
	_ensure_indices(skel)
	if _upper_idx < 0 or _lower_idx < 0 or _hand_idx < 0:
		return

	var w := clampf(influence, 0.0, 1.0)
	# Zablokuj cały łańcuch prawej ręki na pozie z idle (nadpisuje chód, bieg i kucanie).
	if _has_idle_pose:
		if _shoulder_idx >= 0:
			skel.set_bone_pose_rotation(_shoulder_idx, skel.get_bone_pose_rotation(_shoulder_idx).slerp(_idle_shoulder_rot, w))
		skel.set_bone_pose_rotation(_upper_idx, skel.get_bone_pose_rotation(_upper_idx).slerp(_idle_upper_rot, w))
		skel.set_bone_pose_rotation(_lower_idx, skel.get_bone_pose_rotation(_lower_idx).slerp(_idle_lower_rot, w))
		skel.set_bone_pose_rotation(_hand_idx, skel.get_bone_pose_rotation(_hand_idx).slerp(_idle_hand_rot, w))
		for i in range(mini(_finger_indices.size(), _idle_finger_rots.size())):
			var fi := _finger_indices[i]
			skel.set_bone_pose_rotation(fi, skel.get_bone_pose_rotation(fi).slerp(_idle_finger_rots[i], w))
		# Odśwież macierze potomków po nadpisaniu barku/ramienia, żeby IK nie czytało starych danych.
		if _shoulder_idx >= 0:
			skel.force_update_bone_child_transform(_shoulder_idx)
		else:
			skel.force_update_bone_child_transform(_upper_idx)

	var sh_g := skel.get_bone_global_pose(_upper_idx)
	var el_g := skel.get_bone_global_pose(_lower_idx)
	var ha_g := skel.get_bone_global_pose(_hand_idx)

	var p_sh := sh_g.origin
	var p_el := el_g.origin
	var p_ha := ha_g.origin
	var target_s := skel.to_local(target_node.global_position)

	var len_u := maxf(p_sh.distance_to(p_el), 0.05)
	var len_l := maxf(p_el.distance_to(p_ha), 0.05)
	var to_t := target_s - p_sh
	var dist := clampf(to_t.length(), absf(len_u - len_l) + 0.01, len_u + len_l - 0.01)
	var dir_t := to_t.normalized() if to_t.length_squared() > 0.0001 else Vector3.FORWARD

	# Prawo cosinusów dla pozycji łokcia; wektor pole stabilny względem Player.global_basis (nie pochylonej klatki).
	var cos_a := clampf((len_u * len_u + dist * dist - len_l * len_l) / (2.0 * len_u * dist), -1.0, 1.0)
	var sin_a := sqrt(maxf(0.0, 1.0 - cos_a * cos_a))
	var ref_basis := pole_ref_node.global_transform.basis if (pole_ref_node != null and is_instance_valid(pole_ref_node)) else skel.global_transform.basis
	var pole_world := ref_basis.x.normalized() * elbow_pole_local.x + Vector3.UP * elbow_pole_local.y + ref_basis.z.normalized() * elbow_pole_local.z
	if pole_world.length_squared() < 0.0001:
		pole_world = Vector3.DOWN
	var hint_s := skel.global_transform.basis.inverse() * pole_world
	var bend_dir := (hint_s - dir_t * hint_s.dot(dir_t))
	if bend_dir.length_squared() < 0.0001:
		bend_dir = Vector3.DOWN
	else:
		bend_dir = bend_dir.normalized()

	var desired_el := p_sh + (dir_t * cos_a + bend_dir * sin_a) * len_u
	var desired_ha := p_sh + dir_t * dist

	# 1. Obrót ramienia (UpperArm).
	var cur_u_dir := (p_el - p_sh).normalized()
	var dst_u_dir := (desired_el - p_sh).normalized()
	var rot_u := Quaternion(cur_u_dir, dst_u_dir)
	var new_sh_basis := Basis(rot_u) * sh_g.basis
	_set_bone_global_basis_blended(skel, _upper_idx, new_sh_basis, w)
	skel.force_update_bone_child_transform(_upper_idx)

	# 2. Obrót przedramienia (LowerArm) po zaktualizowaniu ramienia.
	var el_g2 := skel.get_bone_global_pose(_lower_idx)
	var ha_g2 := skel.get_bone_global_pose(_hand_idx)
	var cur_l_dir := (ha_g2.origin - el_g2.origin).normalized()
	var dst_l_dir := (desired_ha - el_g2.origin).normalized()
	var rot_l := Quaternion(cur_l_dir, dst_l_dir)
	var new_el_basis := Basis(rot_l) * el_g2.basis
	_set_bone_global_basis_blended(skel, _lower_idx, new_el_basis, w)
	skel.force_update_bone_child_transform(_lower_idx)

	# 3. Zablokuj/ogranicz globalną rotację dłoni (RightHand) względem Player.global_basis,
	#    żeby pochylony w kucaniu tułów i wygięte przedramię nie skręcały zapalniczki w świecie.
	if _has_idle_pose and hand_lock_weight > 0.001:
		var skel_basis := skel.global_transform.basis
		var target_world_basis := ref_basis * Basis(_idle_hand_player_rot)
		var idle_hand_skel_q := (skel_basis.inverse() * target_world_basis).orthonormalized().get_rotation_quaternion()
		var cur_hand_skel_q := skel.get_bone_global_pose(_hand_idx).basis.orthonormalized().get_rotation_quaternion()
		var dq := idle_hand_skel_q.inverse() * cur_hand_skel_q
		if dq.w < 0.0:
			dq = -dq
		var angle := dq.get_angle()
		var max_rad := deg_to_rad(maxf(hand_max_tilt_deg, 0.0))
		var target_hand_skel_q := cur_hand_skel_q
		if angle > max_rad:
			var axis := dq.get_axis()
			var clamped_dq := Quaternion(axis, max_rad) if (max_rad > 0.0001 and axis.length_squared() > 0.0001) else Quaternion.IDENTITY
			target_hand_skel_q = idle_hand_skel_q * clamped_dq
		var lock_w := w * clampf(hand_lock_weight, 0.0, 1.0)
		var final_hand_skel_q := cur_hand_skel_q.slerp(target_hand_skel_q, lock_w)
		_set_bone_global_basis_blended(skel, _hand_idx, Basis(final_hand_skel_q), 1.0)
		skel.force_update_bone_child_transform(_hand_idx)


func _set_bone_global_basis_blended(skel: Skeleton3D, bone_idx: int, target_g_basis: Basis, weight: float) -> void:
	var parent_idx := skel.get_bone_parent(bone_idx)
	var parent_g_basis := skel.get_bone_global_pose(parent_idx).basis if parent_idx >= 0 else Basis.IDENTITY
	var cur_local_q := skel.get_bone_pose_rotation(bone_idx)
	var dst_local_q := (parent_g_basis.inverse() * target_g_basis).orthonormalized().get_rotation_quaternion()
	skel.set_bone_pose_rotation(bone_idx, cur_local_q.slerp(dst_local_q, clampf(weight, 0.0, 1.0)))
