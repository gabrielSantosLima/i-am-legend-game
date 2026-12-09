extends Control
## Main menu: start a new run or continue the saved one.

const GAMEPLAY_SCENE := "res://features/tutorial/tutorial.tscn"

@onready var _version_label: Label = $Panel/Layout/VersionLabel


func _ready() -> void:
	$Panel/Layout/StartButton.pressed.connect(_on_start_pressed)
	$Panel/Layout/ContinueButton.pressed.connect(_on_continue_pressed)
	$Panel/Layout/ContinueButton.visible = SaveService.has_slot(1)
	var version: String = str(ProjectSettings.get_setting("application/config/version", "0.1.0"))
	_version_label.text = "v%s" % version


func _on_start_pressed() -> void:
	GameState.new_game()
	GameState.set_flag("in_run", true)
	GameClock.start(1)
	Router.goto(GAMEPLAY_SCENE)


func _on_continue_pressed() -> void:
	if not SaveService.load_game(1):
		return
	GameState.set_flag("in_run", true)
	GameClock.running = true
	Router.goto(GAMEPLAY_SCENE)
