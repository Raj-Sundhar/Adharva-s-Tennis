class_name TennisMatch
extends Node3D
## The match: builds the world, runs the rules, the computer opponent and the HUD.

signal exit_requested

enum State { SERVE_READY, SERVE_TOSS, RALLY, POINT_OVER, MATCH_OVER }

const BASE_Z := 12.7                 # how far behind the net players stand to serve/receive

var court: Court
var ball: Ball
var chars: Array = []                # [0] = player (near end, +Z), [1] = opponent (far end, -Z)
var camera: Camera3D
var controls: TouchControls
var scoring: Scoring

var state := State.SERVE_READY
var serve_number := 1
var last_hitter := -1
var bounce_count := 0
var hits_this_point := 0
var serve_in_play := false           # true from the serve until it lands in the service box
var _serve_box_sign := 1.0

var swing_timer := 0.0
var _toss_time := 0.0
var _ai_timer := 0.0
var _ai_hit_at := 0.65
var _ai_pred_err := Vector2.ZERO
var _ai_cd := 0.0
var _pause_timer := 0.0
var _after_pause := "next_point"
var _since_hit := 0.0
var _msg_timer := 0.0

# HUD
var _hud: CanvasLayer
var _cells: Array = []
var _msg: Label
var _hint: Label
var _sfx := {}

func _ready() -> void:
	court = Court.new()
	add_child(court)
	ball = Ball.new()
	add_child(ball)
	ball.bounced.connect(_on_ball_bounced)
	ball.hit_net.connect(_on_ball_hit_net)

	for i in 2:
		var c := Character.new()
		add_child(c)
		if i == 0:
			c.setup(Config.player_shirt, Config.player_shorts, Config.player_skin, Config.player_hair, Config.racket_color)
		else:
			c.setup(Config.opponent_shirt, Config.opponent_shorts, Config.opponent_skin, Config.opponent_hair, Config.racket_color)
			c.rotation.y = PI
		chars.append(c)

	camera = Camera3D.new()
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.fov = Config.camera_fov
	camera.near = 0.3
	camera.far = 150.0
	add_child(camera)
	camera.current = true

	_load_sounds()
	_build_hud()
	scoring = Scoring.new(0, Config.games_to_win)
	_update_hud()
	_update_camera(1.0)
	serve_number = 1
	_setup_serve()

# ------------------------------------------------------------------ setup
func _setup_serve() -> void:
	state = State.SERVE_READY
	last_hitter = -1
	bounce_count = 0
	hits_this_point = 0
	serve_in_play = false
	swing_timer = 0.0
	_ai_timer = 0.0
	var s := scoring.server
	var right := scoring.serving_from_right()
	var side := 1.0 if s == 0 else -1.0                    # which end the server stands at
	var sx := (1.0 if right else -1.0) * side * 1.8        # server's right = +X for the player, -X for the opponent
	var box_sign := -signf(sx)                             # serve goes cross-court
	chars[s].position = Vector3(sx, 0, side * BASE_Z)
	chars[1 - s].position = Vector3(box_sign * 2.0, 0, -side * BASE_Z)
	ball.hold_at(Vector3(sx, 1.0, side * BASE_Z - side * 0.3))
	if s == 0:
		_hint.text = "Tap right side to toss\nthen tap again to hit" if serve_number == 1 else "Second serve!\nTap to toss, tap again to hit"
	else:
		_hint.text = "Get ready to return!"
	_update_hud()

func _load_sounds() -> void:
	for n in ["hit", "bounce", "point", "fault", "net"]:
		var path := "res://audio/%s.wav" % n
		if ResourceLoader.exists(path):
			var p := AudioStreamPlayer.new()
			p.stream = load(path)
			add_child(p)
			_sfx[n] = p

func _play(n: String) -> void:
	if Config.sound_on and _sfx.has(n):
		_sfx[n].play()

func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 5
	add_child(_hud)

	controls = TouchControls.new()
	_hud.add_child(controls)
	controls.swing_pressed.connect(_on_swing_pressed)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0, 0, 0, 0.55)
	sb.set_corner_radius_all(14)
	sb.set_content_margin_all(14)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(20, 20)
	_hud.add_child(panel)
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 22)
	panel.add_child(grid)
	for i in 2:
		var row := []
		for j in 4:
			var l := Label.new()
			l.add_theme_font_size_override("font_size", 34)
			if j == 0:
				l.add_theme_color_override("font_color", Color(1, 0.9, 0.2))
			grid.add_child(l)
			row.append(l)
		_cells.append(row)

	_msg = Label.new()
	_msg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_msg.offset_bottom = -260
	_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_msg.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_msg.add_theme_font_size_override("font_size", 78)
	_msg.add_theme_color_override("font_color", Color(1, 0.95, 0.35))
	_msg.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_msg.add_theme_constant_override("outline_size", 14)
	_msg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_msg)

	_hint = Label.new()
	_hint.anchor_left = 0.0
	_hint.anchor_right = 1.0
	_hint.anchor_top = 0.60
	_hint.anchor_bottom = 0.70
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 34)
	_hint.add_theme_color_override("font_color", Color(1, 1, 1))
	_hint.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	_hint.add_theme_constant_override("outline_size", 8)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_hint)

	var menu_btn := Button.new()
	menu_btn.text = "Menu"
	menu_btn.add_theme_font_size_override("font_size", 30)
	menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	menu_btn.offset_left = -170
	menu_btn.offset_right = -20
	menu_btn.offset_top = 20
	menu_btn.offset_bottom = 90
	menu_btn.pressed.connect(func(): exit_requested.emit())
	_hud.add_child(menu_btn)

func _update_hud() -> void:
	var names := [Config.player_name, Config.opponent_name]
	for i in 2:
		_cells[i][0].text = "●" if scoring.server == i else " "
		_cells[i][1].text = names[i]
		_cells[i][2].text = str(scoring.games[i])
		_cells[i][3].text = scoring.point_text(i)

func _show_message(text: String, seconds: float) -> void:
	_msg.text = text
	_msg.visible = true
	_msg_timer = seconds

# ------------------------------------------------------------------ input
func _on_swing_pressed() -> void:
	if state == State.MATCH_OVER:
		exit_requested.emit()
		return
	if state == State.SERVE_READY and scoring.server == 0:
		_toss(0)
		return
	swing_timer = Config.swing_window
	var c: Character = chars[0]
	c.play_swing(ball.position.x >= c.position.x)

func _toss(idx: int) -> void:
	state = State.SERVE_TOSS
	_toss_time = 0.0
	var p := ball.position
	ball.launch(Vector3(p.x, 1.2, p.z), Vector3(0, 5.6, 0))
	swing_timer = 0.0
	if idx == 0:
		_hint.text = "Tap again to hit!"
	else:
		_hint.text = ""

# ------------------------------------------------------------------ main loop
func _process(delta: float) -> void:
	_update_camera(delta)
	if _msg_timer > 0.0:
		_msg_timer -= delta
		if _msg_timer <= 0.0:
			_msg.visible = false

func _update_camera(delta: float) -> void:
	var follow := Config.camera_follow
	var px: float = chars[0].position.x
	var cx := px * follow
	var pos := Config.camera_position + Vector3(cx, 0, 0)
	var look := Config.camera_look_at + Vector3(cx * 0.6, 0, 0)
	camera.look_at_from_position(pos, look)

func _physics_process(delta: float) -> void:
	ball.step(delta)
	_move_player(delta)
	_update_ai(delta)
	_player_actions(delta)

	if state == State.RALLY:
		_since_hit += delta
		if _since_hit > 9.0 and last_hitter >= 0:
			_award(last_hitter, "")
	elif state == State.POINT_OVER:
		_pause_timer -= delta
		if _pause_timer <= 0.0:
			_resume_after_pause()

func _resume_after_pause() -> void:
	_msg.visible = false
	match _after_pause:
		"second_serve":
			_setup_serve()
		"match_end":
			state = State.MATCH_OVER
			_hint.text = "Tap to go back to the menu"
		_:
			serve_number = 1
			_setup_serve()

func _move_player(delta: float) -> void:
	var p: Character = chars[0]
	var can_move := state == State.RALLY or ((state == State.SERVE_READY or state == State.SERVE_TOSS) and scoring.server != 0)
	var mv := controls.get_move()
	p.moving = can_move and mv.length() > 0.12
	if can_move:
		var v := Vector3(mv.x, 0, -mv.y) * Config.player_speed
		p.position += v * delta
		p.position.x = clampf(p.position.x, -6.5, 6.5)
		p.position.z = clampf(p.position.z, 2.5, 14.5)

func _player_actions(delta: float) -> void:
	# serving
	if state == State.SERVE_TOSS and scoring.server == 0:
		if swing_timer > 0.0 and ball.position.y >= 1.5:
			var q := 1.0 - clampf(absf(ball.position.y - 2.7) / 1.3, 0.0, 1.0)
			var mv := controls.get_move()
			var tx := mv.x * 3.6 if absf(mv.x) > 0.15 else _serve_box_default_x(0)
			_do_serve(0, q, tx, (mv.y + 1.0) * 0.5)
		elif ball.velocity.y < 0.0 and ball.position.y < 1.2:
			pass   # ball will bounce -> handled as a missed toss
	# rally
	elif state == State.RALLY and swing_timer > 0.0 and last_hitter != 0 and not serve_in_play:
		if _ball_in_reach(0):
			_rally_hit(0)
	swing_timer = maxf(0.0, swing_timer - delta)

func _serve_box_default_x(idx: int) -> float:
	var sx: float = chars[idx].position.x
	return -signf(sx) * 2.2

func _ball_in_reach(idx: int) -> bool:
	var c: Character = chars[idx]
	var side := 1.0 if idx == 0 else -1.0
	if ball.position.z * side < 0.0:
		return false                       # ball is on the other side of the net
	if ball.position.y < 0.15 or ball.position.y > 2.7:
		return false
	var d := Vector2(ball.position.x - c.position.x, ball.position.z - c.position.z).length()
	return d <= Config.player_reach

# ------------------------------------------------------------------ hitting
func _do_serve(idx: int, q: float, tx_in: float, depth01: float) -> void:
	var p0 := ball.position
	var side := 1.0 if idx == 0 else -1.0
	var sx: float = chars[idx].position.x
	_serve_box_sign = -signf(sx)
	var tx := tx_in
	if _serve_box_sign > 0.0:
		tx = clampf(tx, 0.6, 3.8)
	else:
		tx = clampf(tx, -3.8, -0.6)
	var tz := -side * lerpf(4.2, 5.8, depth01)
	var sigma := 0.2 + (1.0 - q) * 1.5
	if idx == 1:
		sigma *= Config.DIFFICULTIES[Config.difficulty]["error"]
	tx += randfn(0.0, sigma)
	tz += randfn(0.0, sigma * 0.9)
	var T := lerpf(0.95, 0.68, depth01) / Config.ball_speed_scale
	T *= lerpf(1.25, 1.0, q)
	var vel := Shot.velocity_clearing_net(p0, Vector3(tx, Config.ball_radius, tz), T)
	ball.launch(p0, vel)
	state = State.RALLY
	serve_in_play = true
	last_hitter = idx
	bounce_count = 0
	hits_this_point = 1
	_since_hit = 0.0
	swing_timer = 0.0
	_hint.text = ""
	var c: Character = chars[idx]
	c.play_swing(true)
	_play("hit")

func _rally_hit(idx: int) -> void:
	var c: Character = chars[idx]
	var p0 := ball.position
	var dist := Vector2(p0.x - c.position.x, p0.z - c.position.z).length()
	var q := 1.0 - clampf(dist / Config.player_reach, 0.0, 1.0) * 0.8
	q *= clampf(1.0 - absf(p0.y - 1.0) / 2.2, 0.45, 1.0)
	var dir_z := -1.0 if idx == 0 else 1.0
	var tx := 0.0
	var power01 := 0.5
	var depth := 9.0
	var sigma := 0.5
	if idx == 0:
		var mv := controls.get_move()
		tx = mv.x * 3.0 + randf_range(-0.8, 0.8) if absf(mv.x) > 0.35 else randf_range(-1.5, 1.5)
		power01 = (mv.y + 1.0) * 0.5
		depth = lerpf(7.0, 10.6, power01)
		sigma = 0.15 + (1.0 - q) * 2.0
	else:
		var d: Dictionary = Config.DIFFICULTIES[Config.difficulty]
		var pl: Vector3 = chars[0].position
		tx = clampf(-pl.x * 0.8 + randf_range(-1.4, 1.4), -3.6, 3.6)
		power01 = randf_range(0.3, 0.8)
		depth = lerpf(7.0, 10.3, power01)
		sigma = 0.1 + float(d["error"]) * (1.2 - q * 0.7) * 0.7
		_ai_cd = 0.4
	tx += randfn(0.0, sigma)
	depth += randfn(0.0, sigma * 0.8)
	var T := lerpf(1.30, 0.85, power01) / Config.ball_speed_scale
	T *= lerpf(1.30, 1.0, q)
	var vel := Shot.velocity_clearing_net(p0, Vector3(tx, Config.ball_radius, dir_z * depth), T)
	ball.launch(p0, vel)
	last_hitter = idx
	bounce_count = 0
	hits_this_point += 1
	_since_hit = 0.0
	if idx == 0:
		var d2: Dictionary = Config.DIFFICULTIES[Config.difficulty]
		_ai_pred_err = Vector2(randfn(0.0, d2["predict"]), randfn(0.0, d2["predict"]))
		if Config.swing_window - swing_timer > 0.12:
			c.play_swing(p0.x >= c.position.x)
		swing_timer = 0.0
	else:
		c.play_swing(p0.x <= c.position.x)
	_play("hit")

# ------------------------------------------------------------------ computer opponent
func _update_ai(delta: float) -> void:
	var ai: Character = chars[1]
	var d: Dictionary = Config.DIFFICULTIES[Config.difficulty]
	var cur := Vector2(ai.position.x, ai.position.z)
	var target := cur
	_ai_cd = maxf(0.0, _ai_cd - delta)

	match state:
		State.RALLY:
			if last_hitter == 0:
				target = _predict_ai_target()
			else:
				target = Vector2(ball.position.x * 0.3, -12.2)
		State.SERVE_READY:
			if scoring.server == 1:
				_ai_timer += delta
				if _ai_timer >= 1.3:
					_toss(1)
					_ai_hit_at = randf_range(0.60, 0.70)
		State.SERVE_TOSS:
			if scoring.server == 1:
				_toss_time += delta
				if _toss_time >= _ai_hit_at:
					var q := randf_range(0.6, 1.0)
					var depth := randf_range(0.3, 0.9)
					if serve_number == 2:
						q = maxf(q, 0.85)
						depth = 0.3
					var box_sign := -signf(ai.position.x)
					_do_serve(1, q, box_sign * randf_range(1.0, 3.4), depth)

	var diff := target - cur
	var step := float(d["speed"]) * delta
	if diff.length() > step:
		cur += diff.normalized() * step
		ai.moving = true
	else:
		cur = target
		ai.moving = false
	ai.position.x = clampf(cur.x, -6.5, 6.5)
	ai.position.z = clampf(cur.y, -14.5, -2.5)

	if state == State.RALLY and last_hitter != 1 and not serve_in_play and _ai_cd <= 0.0:
		if _ball_in_reach(1):
			_rally_hit(1)

func _predict_ai_target() -> Vector2:
	var g := Config.gravity
	var p := ball.position
	var v := ball.velocity
	var dt := 1.0 / 30.0
	var r := Config.ball_radius
	var bounced := bounce_count >= 1 and ball.position.z < 0.0
	for i in 150:
		v.y -= g * dt
		p += v * dt
		if p.y <= r and v.y < 0.0:
			p.y = r
			v.y = -v.y * Config.bounce_restitution
			v.x *= Config.bounce_friction
			v.z *= Config.bounce_friction
			bounced = true
		if p.z < -13.5:
			break
		if bounced and v.y < 0.0 and p.y < 1.3 and p.z < -3.0:
			break
	return Vector2(p.x, clampf(p.z, -14.0, -3.0)) + _ai_pred_err

# ------------------------------------------------------------------ rules
func _in_service_box(pos: Vector3, server_idx: int) -> bool:
	var r := Config.ball_radius
	var far_side := -1.0 if server_idx == 0 else 1.0       # service box is at the other end
	if pos.z * far_side < -r:
		return false
	if absf(pos.z) > Court.SERVICE_LINE + r:
		return false
	if absf(pos.x) > Court.HALF_W_SINGLES + r:
		return false
	return pos.x * _serve_box_sign > -r

func _on_ball_bounced(pos: Vector3) -> void:
	_play("bounce")
	if state == State.SERVE_TOSS:
		_serve_fault()                         # tossed the ball but never hit it
		return
	if state != State.RALLY:
		return
	bounce_count += 1
	var hitter := last_hitter
	var receiver := 1 - hitter
	var hitter_side := 1.0 if hitter == 0 else -1.0
	var r := Config.ball_radius
	if bounce_count == 1:
		if serve_in_play:
			if _in_service_box(pos, hitter):
				serve_in_play = false
			else:
				_serve_fault()
			return
		if signf(pos.z) == hitter_side:
			_award(receiver, "Short!")
		elif absf(pos.x) > Court.HALF_W_SINGLES + r or absf(pos.z) > Court.HALF_LEN + r:
			_award(receiver, "Out!")
	else:
		_award(hitter, "Ace!" if hits_this_point == 1 else "Winner!")

func _on_ball_hit_net() -> void:
	if state != State.RALLY:
		return
	_play("net")
	if serve_in_play:
		_serve_fault()
	else:
		_award(1 - last_hitter, "Net!")

func _serve_fault() -> void:
	if state == State.POINT_OVER or state == State.MATCH_OVER:
		return
	_play("fault")
	if serve_number == 1:
		serve_number = 2
		state = State.POINT_OVER
		_pause_timer = 1.5
		_after_pause = "second_serve"
		_show_message("FAULT", 1.4)
		_hint.text = ""
	else:
		_award(1 - scoring.server, "Double fault")

func _award(winner: int, text: String) -> void:
	if state == State.POINT_OVER or state == State.MATCH_OVER:
		return
	state = State.POINT_OVER
	var server_before := scoring.server
	var result := scoring.point_won(winner)
	_update_hud()
	_hint.text = ""
	var who := Config.player_name if winner == 0 else Config.opponent_name
	_play("point" if winner == 0 else "fault")
	_pause_timer = 2.2
	_after_pause = "next_point"
	match result:
		"point":
			_show_message((text + "\n" if text != "" else "") + who + " scores", 2.0)
		"game":
			_show_message("Game\n" + who, 2.4)
		"match":
			_show_message(who + "\nwins the match!", 4.0)
			_pause_timer = 4.0
			_after_pause = "match_end"
