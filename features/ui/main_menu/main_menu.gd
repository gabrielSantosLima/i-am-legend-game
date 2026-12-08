extends Control
## Main menu. The only place that decides between a new run and the sandbox.

const GAMEPLAY_SCENE := "res://features/tutorial/tutorial.tscn"
const SANDBOX_SCENE := "res://features/sandbox/lighting_sandbox.tscn"

@onready var _version_label: Label = $Layout/VersionLabel


func _ready() -> void:
	$Layout/StartButton.pressed.connect(_on_start_pressed)
	$Layout/ContinueButton.pressed.connect(_on_continue_pressed)
	$Layout/SandboxButton.pressed.connect(_on_sandbox_pressed)
	$Layout/QuitButton.pressed.connect(_on_quit_pressed)
	$Layout/ContinueButton.visible = SaveService.has_slot(1)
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


func _on_sandbox_pressed() -> void:
	Router.goto(SANDBOX_SCENE)


func _on_quit_pressed() -> void:
	get_tree().quit()
