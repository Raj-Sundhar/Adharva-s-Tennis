class_name Scoring
extends RefCounted
## Tennis scoring: points -> games -> match. Side 0 = player, 1 = opponent.

var points := [0, 0]
var games := [0, 0]
var server := 0
var games_to_win := 3
var match_over := false
var winner := -1

func _init(first_server := 0, games_needed := 3) -> void:
	server = first_server
	games_to_win = games_needed

## Returns "game" if this point finished a game, "match" if it finished the match, else "point".
func point_won(side: int) -> String:
	var other := 1 - side
	points[side] += 1
	if points[side] >= 4 and points[side] - points[other] >= 2:
		games[side] += 1
		points = [0, 0]
		server = 1 - server
		if games[side] >= games_to_win:
			match_over = true
			winner = side
			return "match"
		return "game"
	return "point"

func point_text(side: int) -> String:
	var other := 1 - side
	if points[side] >= 3 and points[other] >= 3:
		if points[side] == points[other]:
			return "40"
		return "AD" if points[side] > points[other] else "40"
	return ["0", "15", "30", "40"][mini(points[side], 3)]

func is_deuce() -> bool:
	return points[0] >= 3 and points[0] == points[1]

## Serve from the right-hand (deuce) court when the points played so far is even.
func serving_from_right() -> bool:
	return (points[0] + points[1]) % 2 == 0
