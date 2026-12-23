extends MeshInstance3D
class_name PlanarMirror

## Płaskie lustro oparte na SubViewport i odbitej kamerze z rzutowaniem frustum w płaszczyźnie tafli.

@export var mirror_size: Vector2 = Vector2(0.78, 0.88)
@export var resolution_width: int = 512
@export var max_active_distance: float = 8.5
@export var far_clip: float = 35.0
@export var mirror_layer_mask: int = 8
@export var mirror_tint: Color = Color(1.06, 1.09, 1.12, 1.0)
@export var mirror_shader: Shader = preload("res://shaders/planar_mirror.gdshader")

var _viewport: SubViewport
var _mirror_cam: Camera3D
var _mirror_mat: ShaderMaterial


func _ready() -> void:
	# Wykonuj po _process gracza (head bob / ruch kamery), aby uniknąć drgań odbicia o 1 klatkę.
	process_priority = 100
	layers = mirror_layer_mask
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	if mesh == null:
		var qm := QuadMesh.new()
		qm.size = mirror_size
		mesh = qm
	elif mesh is QuadMesh:
		mirror_size = (mesh as QuadMesh).size

	_setup_mirror_viewport()
	_setup_mirror_material()


func _setup_mirror_viewport() -> void:
	var aspect := mirror_size.y / maxf(mirror_size.x, 0.01)
	var vp_w := maxi(resolution_width, 64)
	var vp_h := maxi(int(round(float(vp_w) * aspect)), 64)

	_viewport = get_node_or_null("MirrorViewport") as SubViewport
	if _viewport == null:
		_viewport = SubViewport.new()
		_viewport.name = "MirrorViewport"
		add_child(_viewport)
	_viewport.size = Vector2i(vp_w, vp_h)
	_viewport.own_world_3d = false
	_viewport.transparent_bg = false
	_viewport.gui_disable_input = true
	_viewport.use_occlusion_culling = false
	_viewport.msaa_3d = Viewport.MSAA_2X
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	_mirror_cam = _viewport.get_node_or_null("MirrorCamera") as Camera3D
	if _mirror_cam == null:
		_mirror_cam = Camera3D.new()
		_mirror_cam.name = "MirrorCamera"
		_viewport.add_child(_mirror_cam)
	_mirror_cam.keep_aspect = Camera3D.KEEP_HEIGHT
	_mirror_cam.cull_mask = 1048575 & ~mirror_layer_mask
	_mirror_cam.current = true
	_mirror_cam.make_current()


func _setup_mirror_material() -> void:
	if mirror_shader == null:
		mirror_shader = ResourceLoader.load("res://shaders/planar_mirror.gdshader") as Shader
	_mirror_mat = ShaderMaterial.new()
	_mirror_mat.shader = mirror_shader
	if _viewport:
		_mirror_mat.set_shader_parameter("mirror_tex", _viewport.get_texture())
	_mirror_mat.set_shader_parameter("mirror_tint", mirror_tint)
	material_override = _mirror_mat


func _process(_delta: float) -> void:
	if _viewport == null or _mirror_cam == null:
		return

	var root_vp := get_viewport()
	if root_vp == null:
		return
	var active_cam := root_vp.get_camera_3d()
	if active_cam == null or active_cam == _mirror_cam or not is_visible_in_tree():
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return

	var xf := global_transform
	var right := xf.basis.x.normalized()
	var up := xf.basis.y.normalized()
	var front_normal := xf.basis.z.normalized()

	var cam_pos := active_cam.global_position
	var to_cam := cam_pos - xf.origin
	var dist_to_plane := to_cam.dot(front_normal)
	if dist_to_plane <= 0.02 or cam_pos.distance_squared_to(xf.origin) > max_active_distance * max_active_distance:
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return

	var cam_forward := -active_cam.global_transform.basis.z.normalized()
	if cam_forward.dot(front_normal) > 0.80 and dist_to_plane > 1.2:
		_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
		return

	if not _mirror_cam.current:
		_mirror_cam.make_current()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS

	var cam_ref := cam_pos - 2.0 * dist_to_plane * front_normal
	var x_cam := -right
	var y_cam := up
	var z_cam := -front_normal
	_mirror_cam.global_transform = Transform3D(Basis(x_cam, y_cam, z_cam), cam_ref)

	var rel := xf.origin - cam_ref
	var off_x := rel.dot(x_cam)
	var off_y := rel.dot(y_cam)
	var safe_near := maxf(dist_to_plane, 0.04)
	var scale_ratio := safe_near / dist_to_plane
	_mirror_cam.set_frustum(
		mirror_size.y * scale_ratio,
		Vector2(off_x * scale_ratio, off_y * scale_ratio),
		safe_near,
		far_clip
	)
