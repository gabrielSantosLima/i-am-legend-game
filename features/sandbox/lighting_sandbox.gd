extends Node2D
## M0 lighting sandbox: proves dynamic light, normal mapping, shadows, ambient
## darkness and pixel-art import settings before real art exists.

const MAIN_MENU_SCENE := "res://features/ui/main_menu/main_menu.tscn"

var _elapsed := 0.0
var _base_energy := 1.0

@onready var _warm_light: PointLight2D = $WarmLight


func _ready() -> void:
	_base_energy = _warm_light.energy


func _process(delta: float) -> void:
	_elapsed += delta
	_warm_light.energy = _base_energy + sin(_elapsed * 6.0) * 0.10 + sin(_elapsed * 13.0) * 0.04


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		Router.goto(MAIN_MENU_SCENE)
		get_viewport().set_input_as_handled()
