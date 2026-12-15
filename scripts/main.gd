extends Node
## Switches between the menu and a match.

var _ui: CanvasLayer
var _menu: Control
var _match: Node3D

func _ready() -> void:
	_ui = CanvasLayer.new()
	add_child(_ui)
	_show_menu()

func _show_menu() -> void:
	if _match:
		_match.queue_free()
		_match = null
	_menu = Menu.new()
	_menu.play_pressed.connect(_start_match)
	_ui.add_child(_menu)

func _start_match() -> void:
	if _menu:
		_menu.queue_free()
		_menu = null
	_match = TennisMatch.new()
	_match.exit_requested.connect(_show_menu)
	add_child(_match)

func _notification(what: int) -> void:
	# Android back button
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if _match:
			_show_menu()
		else:
			get_tree().quit()
