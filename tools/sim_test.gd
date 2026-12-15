extends Node
## Headless self-test: a bot plays the human side so we can check the rules/AI never get stuck.
## Run:  godot --headless --path . --fixed-fps 60 res://tools/sim_test.tscn

var m: TennisMatch
var frames := 0
var last_pts := ""
var tap_cd := 0
var log := []

func _ready() -> void:
	Config.games_to_win = 2
	m = TennisMatch.new()
	add_child(m)

func _physics_process(_delta: float) -> void:
	frames += 1
	var s := m.scoring
	var snap := "%s|%s|%s|%s" % [s.games, s.points, s.server, m.state]
	var p: Character = m.chars[0]
	var b := m.ball
	tap_cd -= 1
	match m.state:
		TennisMatch.State.SERVE_READY:
			if s.server == 0 and tap_cd <= 0 and frames % 40 == 0:
				m._on_swing_pressed(); tap_cd = 10
		TennisMatch.State.SERVE_TOSS:
			if s.server == 0 and b.position.y > 2.4 and b.velocity.y < 1.0:
				m._on_swing_pressed()
		TennisMatch.State.RALLY:
			# chase the ball (bot is slightly imperfect)
			var tx := clampf(b.position.x, -6.0, 6.0)
			var tz := clampf(b.position.z, 3.0, 13.5) if b.velocity.z > 0 else 12.5
			var d := Vector2(tx - p.position.x, tz - p.position.z)
			var step := 6.0 / 60.0
			if d.length() > step: d = d.normalized() * step
			p.position.x += d.x
			p.position.z += d.y
			if m._ball_in_reach(0) and m.last_hitter != 0 and not m.serve_in_play:
				m._on_swing_pressed()
		TennisMatch.State.MATCH_OVER:
			print("MATCH OVER. games=", s.games, " winner=", s.winner, " frames=", frames)
			get_tree().quit(0)
			return
	if snap != last_pts and (s.points != [0,0] or true):
		pass
	var cur := "%s %s" % [s.games, s.points]
	if cur != last_pts:
		last_pts = cur
		print("t=%5.1fs  games %s  points %s  server %d  msg=%s hits=%d" % [frames / 60.0, s.games, s.points, s.server, m._msg.text.replace("\n"," "), m.hits_this_point])
	if frames > 60 * 60 * 12:
		print("TIMEOUT - state=", m.state, " scoring=", s.games, s.points)
		get_tree().quit(1)
		return
