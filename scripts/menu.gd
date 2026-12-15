class_name Menu
extends Control
## Start screen: logo, title, Play, difficulty, match length.

signal play_pressed

var _diff_btn: Button
var _games_btn: Button

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.07, 0.30, 0.20)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 60
	box.offset_right = -60
	box.offset_top = 90
	box.offset_bottom = -60
	box.add_theme_constant_override("separation", 26)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(box)

	var logo_tex: Texture2D = null
	if ResourceLoader.exists("res://icons/logo.png"):
		logo_tex = load("res://icons/logo.png")
	if logo_tex:
		var logo := TextureRect.new()
		logo.texture = logo_tex
		logo.custom_minimum_size = Vector2(380, 380)
		logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		box.add_child(logo)

	var title := Label.new()
	title.text = "Adharva's Tennis"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 64)
	title.add_theme_color_override("font_color", Color(1, 0.95, 0.4))
	box.add_child(title)

	var sub := Label.new()
	sub.text = "Drag left side to move  -  Tap right side to swing"
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 28)
	sub.add_theme_color_override("font_color", Color(1, 1, 1, 0.85))
	box.add_child(sub)

	var play := _button("PLAY", 56)
	play.pressed.connect(func(): play_pressed.emit())
	box.add_child(play)

	_diff_btn = _button("", 34)
	_diff_btn.pressed.connect(_cycle_difficulty)
	box.add_child(_diff_btn)

	_games_btn = _button("", 34)
	_games_btn.pressed.connect(_cycle_games)
	box.add_child(_games_btn)
	_refresh()

func _button(text: String, size: int) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(0, size * 2)
	b.add_theme_font_size_override("font_size", size)
	return b

func _cycle_difficulty() -> void:
	Config.difficulty = (Config.difficulty + 1) % Config.DIFFICULTIES.size()
	_refresh()

func _cycle_games() -> void:
	var options := [1, 3, 5]
	var i := options.find(Config.games_to_win)
	Config.games_to_win = options[(i + 1) % options.size()]
	_refresh()

func _refresh() -> void:
	_diff_btn.text = "Opponent: " + String(Config.DIFFICULTIES[Config.difficulty]["name"])
	_games_btn.text = "First to %d game%s" % [Config.games_to_win, "" if Config.games_to_win == 1 else "s"]
