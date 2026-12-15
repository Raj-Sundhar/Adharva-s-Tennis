class_name Character
extends Node3D
## A simple low-poly tennis player built from basic shapes.
## Faces -Z by default (towards the far end of the court).

var _arm: Node3D
var _body: Node3D
var _swing_tween: Tween
var _bob_time := 0.0
var moving := false

func setup(shirt: Color, shorts: Color, skin: Color, hair: Color, racket: Color) -> void:
	_body = Node3D.new()
	add_child(_body)
	# legs
	for s in [-1, 1]:
		_part(CylinderMesh.new(), Vector3(0.11, 0.7, 0.11), Vector3(s * 0.1, 0.35, 0), skin, _body, true)
		_part(CylinderMesh.new(), Vector3(0.17, 0.32, 0.17), Vector3(s * 0.1, 0.62, 0), shorts, _body, true)
	# torso + head + hair
	_part(CapsuleMesh.new(), Vector3(0.38, 0.62, 0.26), Vector3(0, 1.08, 0), shirt, _body, true)
	_part(SphereMesh.new(), Vector3(0.32, 0.34, 0.32), Vector3(0, 1.63, 0), skin, _body, true)
	_part(SphereMesh.new(), Vector3(0.34, 0.20, 0.34), Vector3(0, 1.73, 0.01), hair, _body, true)
	# left arm (just hangs)
	_part(CylinderMesh.new(), Vector3(0.09, 0.55, 0.09), Vector3(-0.27, 1.12, 0), skin, _body, true)
	# right arm + racket on a pivot at the shoulder
	_arm = Node3D.new()
	_arm.position = Vector3(0.27, 1.32, 0)
	_body.add_child(_arm)
	var arm_mesh := _part(CylinderMesh.new(), Vector3(0.09, 0.5, 0.09), Vector3(0, 0, -0.25), skin, _arm, true)
	arm_mesh.rotation_degrees = Vector3(90, 0, 0)
	var handle := _part(CylinderMesh.new(), Vector3(0.04, 0.3, 0.04), Vector3(0, 0, -0.62), racket, _arm, true)
	handle.rotation_degrees = Vector3(90, 0, 0)
	var head := _part(CylinderMesh.new(), Vector3(0.34, 0.03, 0.44), Vector3(0, 0, -0.95), racket.lightened(0.25), _arm, true)
	head.rotation_degrees = Vector3(0, 0, 90)
	_arm.rotation_degrees = Vector3(0, -25, 0)

func _part(mesh: PrimitiveMesh, size: Vector3, pos: Vector3, color: Color, parent: Node3D, scale_mode := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	# unit-ish meshes scaled to the wanted size
	if mesh is CylinderMesh:
		mesh.top_radius = 0.5
		mesh.bottom_radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 10
	elif mesh is SphereMesh:
		mesh.radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 12
		mesh.rings = 6
	elif mesh is CapsuleMesh:
		mesh.radius = 0.5
		mesh.height = 1.0
		mesh.radial_segments = 10
		mesh.rings = 4
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.9
	mi.material_override = m
	mi.scale = size
	mi.position = pos
	parent.add_child(mi)
	return mi

func _process(delta: float) -> void:
	if _body == null:
		return
	if moving:
		_bob_time += delta * 12.0
		_body.position.y = absf(sin(_bob_time)) * 0.06
	else:
		_body.position.y = lerpf(_body.position.y, 0.0, 10.0 * delta)

## Play a racket swing. forehand = ball on the racket-hand side.
func play_swing(forehand: bool) -> void:
	if _arm == null:
		return
	if _swing_tween and _swing_tween.is_valid():
		_swing_tween.kill()
	var a0 := -85.0 if forehand else 80.0
	var a1 := 45.0 if forehand else -45.0
	_arm.rotation_degrees = Vector3(0, a0, 0)
	_swing_tween = create_tween()
	_swing_tween.tween_property(_arm, "rotation_degrees:y", a1, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_swing_tween.tween_interval(0.12)
	_swing_tween.tween_property(_arm, "rotation_degrees:y", -25.0, 0.25)
