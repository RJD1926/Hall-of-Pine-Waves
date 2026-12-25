extends Node
## Manages graphics, audio, display, and control settings with local persistence.

signal settings_changed

const SETTINGS_PATH := "user://settings.cfg"

var graphics_preset: String = "high" # low, medium, high
var fullscreen: bool = false
var master_volume: float = 0.85
var music_volume: float = 0.7
var sfx_volume: float = 0.9
var touch_sensitivity: float = 1.0
var resolution_scale: float = 1.0
var target_fps: int = 60

func _ready() -> void:
	graphics_preset = PlatformManager.get_recommended_graphics_preset()
	load_settings()
	apply_settings()

func apply_settings() -> void:
	if PlatformManager.is_desktop:
		if fullscreen:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

	match graphics_preset:
		"low":
			resolution_scale = 0.75
			target_fps = 30 if PlatformManager.is_mobile else 60
			get_viewport().scaling_3d_scale = resolution_scale
		"medium":
			resolution_scale = 0.9 if PlatformManager.is_mobile else 1.0
			target_fps = 60
			get_viewport().scaling_3d_scale = resolution_scale
		"high":
			resolution_scale = 1.0
			target_fps = 60
			get_viewport().scaling_3d_scale = resolution_scale

	Engine.max_fps = target_fps
	settings_changed.emit()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("graphics", "preset", graphics_preset)
	cfg.set_value("graphics", "fullscreen", fullscreen)
	cfg.set_value("audio", "master", master_volume)
	cfg.set_value("audio", "music", music_volume)
	cfg.set_value("audio", "sfx", sfx_volume)
	cfg.set_value("controls", "touch_sensitivity", touch_sensitivity)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	graphics_preset = str(cfg.get_value("graphics", "preset", graphics_preset))
	fullscreen = bool(cfg.get_value("graphics", "fullscreen", fullscreen))
	master_volume = float(cfg.get_value("audio", "master", master_volume))
	music_volume = float(cfg.get_value("audio", "music", music_volume))
	sfx_volume = float(cfg.get_value("audio", "sfx", sfx_volume))
	touch_sensitivity = float(cfg.get_value("controls", "touch_sensitivity", touch_sensitivity))
