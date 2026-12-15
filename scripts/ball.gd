class_name Ball
extends Node3D
## The tennis ball. Simple custom physics so shots are easy to control.

signal bounced(pos: Vector3)
signal hit_net

var velocity := Vector3.ZERO
var active := false          # physics running?
var _net_dead := false
var _shadow: MeshInstance3D

func _ready() -> void:
	var mi := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = Config.ball_radius
	mesh.height = Config.ball_radius * 2.0
	mesh.radial_segments = 16
	mesh.rings = 8
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = Config.ball_color
	m.emission_enabled = true
	m.emission = Config.ball_color
	m.emission_energy_multiplier = 0.35
	mi.material_override = m
	add_child(mi)
	# blob shadow on the ground
	_shadow = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.16
	cm.bottom_radius = 0.16
	cm.height = 0.005
	cm.radial_segments = 12
	_shadow.mesh = cm
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0, 0, 0, 0.45)
	sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_shadow.material_override = sm
	_shadow.top_level = true
	add_child(_shadow)
	_update_shadow()

func launch(pos: Vector3, vel: Vector3) -> void:
	position = pos
	velocity = vel
	active = true
	_net_dead = false

func hold_at(pos: Vector3) -> void:
	position = pos
	velocity = Vector3.ZERO
	active = false
	_net_dead = false
	_update_shadow()

func step(delta: float) -> void:
	if not active:
		return
	var prev := position
	velocity.y -= Config.gravity * delta
	position += velocity * delta
	var r := Config.ball_radius

	# --- net ---
	if not _net_dead and ((prev.z > 0.0 and position.z <= 0.0) or (prev.z < 0.0 and position.z >= 0.0)):
		var t := (0.0 - prev.z) / (position.z - prev.z)
		var x_at := lerpf(prev.x, position.x, t)
		var y_at := lerpf(prev.y, position.y, t)
		if absf(x_at) <= Court.NET_HALF_W and y_at < Court.net_height_at(x_at) + r:
			_net_dead = true
			position = Vector3(x_at, maxf(y_at, r), signf(prev.z) * 0.06)
			velocity = Vector3(velocity.x * 0.1, 0.0, -signf(prev.z) * 0.6)
			hit_net.emit()

	# --- ground ---
	if position.y <= r and velocity.y < 0.0:
		position.y = r
		velocity.y = -velocity.y * Config.bounce_restitution
		velocity.x *= Config.bounce_friction
		velocity.z *= Config.bounce_friction
		if velocity.y < 0.9:
			velocity.y = 0.0
		bounced.emit(position)
	_update_shadow()

func _update_shadow() -> void:
	if _shadow == null:
		return
	_shadow.global_position = Vector3(position.x, 0.015, position.z)
	var s := clampf(1.0 - position.y * 0.12, 0.35, 1.0)
	_shadow.scale = Vector3(s, 1, s)
