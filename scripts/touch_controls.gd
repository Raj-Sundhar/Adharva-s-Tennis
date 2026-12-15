class_name TouchControls
extends Control
## Simple controls:
##  - LEFT side of the screen: touch and drag = virtual joystick (move + aim)
##  - RIGHT side of the screen: tap anywhere = SWING
## Keyboard (for testing on a computer): arrow keys / WASD to move, Space to swing.

signal swing_pressed

const JOY_RADIUS := 110.0
const JOY_ZONE := 0.55            # left 55 % of the screen is the joystick zone

var move_vector := Vector2.ZERO   # x: -1 left .. 1 right,  y: -1 back .. 1 forward
var _joy_id := -1
var _joy_origin := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _swing_id := -1
var _swing_flash := 0.0

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func get_move() -> Vector2:
	var v := move_vector
	if _joy_id == -1:
		var k := Vector2(
			Input.get_axis("ui_left", "ui_right"),
			Input.get_axis("ui_down", "ui_up"))
		if Input.is_key_pressed(KEY_A): k.x -= 1.0
		if Input.is_key_pressed(KEY_D): k.x += 1.0
		if Input.is_key_pressed(KEY_W): k.y += 1.0
		if Input.is_key_pressed(KEY_S): k.y -= 1.0
		if k != Vector2.ZERO:
			v = k.limit_length(1.0)
	return v

func _input(event: InputEvent) -> void:
	var w := get_viewport().get_visible_rect().size.x
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.y < 110.0:
				return                      # top strip is for the Menu button
			if event.position.x < w * JOY_ZONE:
				if _joy_id == -1:
					_joy_id = event.index
					_joy_origin = event.position
					_joy_pos = event.position
					move_vector = Vector2.ZERO
			else:
				_swing_id = event.index
				_swing_flash = 1.0
				swing_pressed.emit()
		else:
			if event.index == _joy_id:
				_joy_id = -1
				move_vector = Vector2.ZERO
			if event.index == _swing_id:
				_swing_id = -1
	elif event is InputEventScreenDrag:
		if event.index == _joy_id:
			_joy_pos = event.position
			var d := _joy_pos - _joy_origin
			if d.length() > JOY_RADIUS:
				_joy_origin = _joy_pos - d.normalized() * JOY_RADIUS   # floating base follows the thumb
				d = _joy_pos - _joy_origin
			move_vector = Vector2(d.x, -d.y) / JOY_RADIUS
	elif event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		_swing_flash = 1.0
		swing_pressed.emit()
	queue_redraw()

func _process(delta: float) -> void:
	if _swing_flash > 0.0:
		_swing_flash = maxf(0.0, _swing_flash - delta * 4.0)
		queue_redraw()

func _draw() -> void:
	var vs := get_viewport().get_visible_rect().size
	var font := ThemeDB.fallback_font
	# joystick
	var base := _joy_origin if _joy_id != -1 else Vector2(150, vs.y - 190)
	var knob := _joy_pos if _joy_id != -1 else base
	var a := 0.35 if _joy_id != -1 else 0.18
	draw_circle(base, JOY_RADIUS, Color(1, 1, 1, a * 0.5))
	draw_arc(base, JOY_RADIUS, 0, TAU, 48, Color(1, 1, 1, a + 0.15), 4.0)
	draw_circle(knob, 48.0, Color(1, 1, 1, a + 0.25))
	# swing button
	var c := Vector2(vs.x - 150, vs.y - 190)
	draw_circle(c, 105.0, Color(1.0, 0.85, 0.15, 0.25 + 0.4 * _swing_flash))
	draw_arc(c, 105.0, 0, TAU, 48, Color(1, 1, 1, 0.6), 5.0)
	draw_string(font, c + Vector2(-62, 14), "SWING", HORIZONTAL_ALIGNMENT_CENTER, 124, 36, Color(1, 1, 1, 0.95))
