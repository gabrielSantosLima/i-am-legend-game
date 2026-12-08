extends Node
## Entry scene. Gives autoloads one frame to settle, then shows the menu.

const MAIN_MENU_SCENE := "res://features/ui/main_menu/main_menu.tscn"


func _ready() -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	Router.goto(MAIN_MENU_SCENE)
