class_name Court
extends Node3D
## Builds the tennis court, net, fences and sky from simple shapes.
## Dimensions are real tennis dimensions in metres.

const HALF_LEN := 11.885          # baseline distance from net
const HALF_W_SINGLES := 4.115
const HALF_W_DOUBLES := 5.485
const SERVICE_LINE := 6.40
const NET_CENTER_H := 0.914
const NET_POST_H := 1.07
const NET_HALF_W := 6.40

static func net_height_at(x: float) -> float:
	return NET_CENTER_H + (absf(x) / NET_HALF_W) * (NET_POST_H - NET_CENTER_H)

func _ready() -> void:
	_build_environment()
	_build_ground()
	_build_lines()
	_build_net()
	_build_fences()
	_add_light()

func _mat(color: Color, alpha := 1.0, unshaded := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r, color.g, color.b, alpha)
	m.roughness = 1.0
	if alpha < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if unshaded:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

func _box(size: Vector3, pos: Vector3, color: Color, alpha := 1.0, unshaded := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mi.mesh = mesh
	mi.material_override = _mat(color, alpha, unshaded)
	mi.position = pos
	add_child(mi)
	return mi

func _build_environment() -> void:
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Config.sky_top
	sky_mat.sky_horizon_color = Config.sky_horizon
	sky_mat.ground_horizon_color = Config.apron_color
	sky_mat.ground_bottom_color = Config.apron_color.darkened(0.3)
	var sky := Sky.new()
	sky.sky_material = sky_mat
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.88, 0.95)
	env.ambient_light_energy = 0.6
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _add_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-55, -25, 0)
	sun.light_energy = 0.9
	sun.shadow_enabled = false   # blob shadows are used instead (faster on phones)
	add_child(sun)

func _build_ground() -> void:
	# big apron around the court
	_box(Vector3(34, 0.2, 60), Vector3(0, -0.1, 0), Config.apron_color)
	# the court itself (doubles size + a little run-off)
	_box(Vector3(HALF_W_DOUBLES * 2 + 3.0, 0.2, HALF_LEN * 2 + 6.0), Vector3(0, -0.1 + 0.001, 0), Config.court_color)

func _line(x: float, z: float, w: float, l: float) -> void:
	_box(Vector3(w, 0.01, l), Vector3(x, 0.006, z), Config.line_color, 1.0, true)

func _build_lines() -> void:
	var t := 0.08
	# baselines
	for s in [-1, 1]:
		_line(0, s * HALF_LEN, HALF_W_DOUBLES * 2, t)
	# doubles + singles sidelines
	for s in [-1, 1]:
		_line(s * HALF_W_DOUBLES, 0, t, HALF_LEN * 2)
		_line(s * HALF_W_SINGLES, 0, t, HALF_LEN * 2)
	# service lines
	for s in [-1, 1]:
		_line(0, s * SERVICE_LINE, HALF_W_SINGLES * 2, t)
	# centre service line
	_line(0, 0, t, SERVICE_LINE * 2)
	# centre marks
	for s in [-1, 1]:
		_line(0, s * (HALF_LEN - 0.1), t, 0.2)

func _build_net() -> void:
	# net mesh (see-through) + white tape + posts
	_box(Vector3(NET_HALF_W * 2, 0.95, 0.03), Vector3(0, 0.50, 0), Color(0.12, 0.12, 0.14), 0.55)
	_box(Vector3(NET_HALF_W * 2, 0.07, 0.05), Vector3(0, 0.93, 0), Color(1, 1, 1))
	for s in [-1, 1]:
		_box(Vector3(0.1, NET_POST_H, 0.1), Vector3(s * NET_HALF_W, NET_POST_H / 2.0, 0), Color(0.2, 0.2, 0.22))

func _build_fences() -> void:
	var c := Config.backdrop_color
	# far wall (behind the opponent) and side walls; the near end stays open for the camera
	_box(Vector3(30, 4.5, 0.3), Vector3(0, 2.25, -HALF_LEN - 6.5), c)
	for s in [-1, 1]:
		_box(Vector3(0.3, 4.5, 50), Vector3(s * 12.5, 2.25, -2), c)
	# a coloured banner strip on the far wall
	_box(Vector3(30, 0.9, 0.32), Vector3(0, 1.0, -HALF_LEN - 6.48), Config.court_color.lightened(0.15))
