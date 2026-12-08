class_name LightingProfile
extends Resource
## Ambient values for one moment of the cycle, applied by a LightingController.

@export var ambient_color: Color = Color(0.25, 0.28, 0.4, 1.0)
@export var interior_light_energy: float = 1.0
@export var moonlight_energy: float = 0.35
@export var fog_density: float = 0.0
