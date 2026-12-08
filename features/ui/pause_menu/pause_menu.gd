extends CanvasLayer

const MAIN_MENU_SCENE := "res://features/ui/main_menu/main_menu.tscn"


func _ready() -> void:
	$Root/Layout/ResumeButton.pressed.connect(_on_resume_pressed)
	$Root/Layout/MainMenuButton.pressed.connect(_on_main_menu_pressed)
	visible = false


func open() -> void:
	visible = true


func close() -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("pause"):
		_on_resume_pressed()
		get_viewport().set_input_as_handled()


func _on_resume_pressed() -> void:
	get_tree().paused = false
	close()
	Events.game_paused.emit(false)


func _on_main_menu_pressed() -> void:
	get_tree().paused = false
	close()
	GameClock.stop()
	Router.goto(MAIN_MENU_SCENE)
