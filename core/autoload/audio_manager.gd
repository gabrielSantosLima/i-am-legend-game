extends Node
## Plays the day and night music and the short effects tied to game events.
## Music and effects are CC0 files listed in docs/design/ASSET_LICENSES.md.

const MENU_SCENE := "res://features/ui/main_menu/main_menu.tscn"
const MUSIC_VOLUME_DB := -14.0
const EFFECT_VOLUME_DB := -6.0
const MUSIC := {
	"day": preload("res://assets/audio/music_day.ogg"),
	"night": preload("res://assets/audio/music_night.ogg"),
}
const EFFECTS := {
	"dawn": preload("res://assets/audio/sfx_dawn.ogg"),
	"night": preload("res://assets/audio/sfx_night.ogg"),
	"pickup": preload("res://assets/audio/sfx_pickup.ogg"),
	"repair": preload("res://assets/audio/sfx_repair.ogg"),
}

var _music := AudioStreamPlayer.new()
var _effects := AudioStreamPlayer.new()


func _ready() -> void:
	for stream: AudioStreamOggVorbis in MUSIC.values():
		stream.loop = true
	_music.volume_db = MUSIC_VOLUME_DB
	_effects.volume_db = EFFECT_VOLUME_DB
	add_child(_music)
	add_child(_effects)
	Events.phase_changed.connect(_on_phase_changed)
	Events.night_survived.connect(_on_night_survived)
	Events.fortification_changed.connect(_on_fortification_changed)
	Events.scene_changed.connect(_on_scene_changed)


func play_effect(effect_id: String) -> void:
	if EFFECTS.has(effect_id):
		_effects.stream = EFFECTS[effect_id]
		_effects.play()


func _play_music(track_id: String) -> void:
	var stream: AudioStream = MUSIC[track_id]
	if _music.stream != stream:
		_music.stream = stream
		_music.play()


func _on_phase_changed(phase: int) -> void:
	if phase == DayCycle.Phase.NIGHT:
		_play_music("night")
		play_effect("night")
	else:
		_play_music("day")


func _on_night_survived(_day: int) -> void:
	play_effect("dawn")


func _on_fortification_changed(_opening_id: String, _tier: int) -> void:
	play_effect("repair")


func _on_scene_changed(scene_path: String) -> void:
	if scene_path == MENU_SCENE:
		_music.stop()
		_music.stream = null
	elif GameClock.running:
		_play_music("night" if GameClock.is_night() else "day")
