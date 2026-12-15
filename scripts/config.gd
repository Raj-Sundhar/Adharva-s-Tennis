extends Node
## ============================================================
##  Adharva's Tennis - SETTINGS (autoload "Config")
##  Change values here to customise the game. No other file
##  needs to be touched for most tweaks.
## ============================================================

# ---------- Match rules ----------
var games_to_win := 3            # first to this many games wins the match
var difficulty := 1              # 0 = Easy, 1 = Medium, 2 = Hard

# Computer opponent per difficulty: speed (m/s), aim error (m), prediction error (m)
const DIFFICULTIES := [
	{"name": "Easy",   "speed": 4.4, "error": 1.7, "predict": 1.6},
	{"name": "Medium", "speed": 5.6, "error": 1.0, "predict": 0.8},
	{"name": "Hard",   "speed": 6.8, "error": 0.55, "predict": 0.3},
]

# ---------- Names ----------
var player_name := "Adharva"
var opponent_name := "CPU"

# ---------- Player ----------
var player_speed := 7.5          # how fast you run (m/s)
var player_reach := 2.0          # how far you can reach the ball (m)
var swing_window := 0.30         # seconds a tap keeps the racket "live"

# ---------- Ball / physics ----------
var gravity := 9.8
var bounce_restitution := 0.72   # 1.0 = super bouncy
var bounce_friction := 0.86      # horizontal speed kept after a bounce
var ball_speed_scale := 1.0      # >1 = faster game, <1 = slower game
var ball_radius := 0.11          # real ball is 0.033 - bigger is easier to see

# ---------- Camera ----------
var camera_position := Vector3(0.0, 7.5, 19.5)
var camera_look_at := Vector3(0.0, 0.0, -2.0)
var camera_fov := 50.0           # horizontal field of view
var camera_follow := 0.35        # 0 = fixed camera, 1 = fully follows player sideways

# ---------- Look & colours ----------
var player_shirt := Color(0.95, 0.95, 0.95)
var player_shorts := Color(0.95, 0.95, 0.95)
var player_skin := Color(0.62, 0.42, 0.30)
var player_hair := Color(0.08, 0.06, 0.05)
var opponent_shirt := Color(0.85, 0.2, 0.2)
var opponent_shorts := Color(0.15, 0.15, 0.2)
var opponent_skin := Color(0.85, 0.65, 0.5)
var opponent_hair := Color(0.35, 0.2, 0.1)
var racket_color := Color(0.1, 0.1, 0.12)
var ball_color := Color(0.82, 0.95, 0.15)

var court_color := Color(0.16, 0.38, 0.72)       # playing area
var apron_color := Color(0.10, 0.45, 0.28)       # area around the court
var line_color := Color(1, 1, 1)
var backdrop_color := Color(0.08, 0.25, 0.18)    # fence / windscreen
var sky_top := Color(0.35, 0.60, 0.90)
var sky_horizon := Color(0.80, 0.90, 1.0)

# ---------- Sounds (set false to mute) ----------
var sound_on := true
