extends Node

## Progress + settings that survive scene changes and app restarts.

signal settings_changed

const SAVE_PATH := "user://save.cfg"
const DEFAULT_SETTINGS := {
	"music": 0.65,
	"sfx": 0.8,
	"muted": false,
	"extra_ink": false,
	"reduced_motion": false,
	"text_scale": 1.0,
}

var best_stars: int = 0
var clears: int = 0
var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_data()


func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		settings = DEFAULT_SETTINGS.duplicate(true)
		return
	best_stars = int(cfg.get_value("progress", "best_stars", 0))
	clears = int(cfg.get_value("progress", "clears", 0))
	for key in DEFAULT_SETTINGS.keys():
		settings[key] = cfg.get_value("settings", key, DEFAULT_SETTINGS[key])
	var ts := float(settings.get("text_scale", 1.0))
	if ts >= 1.25:
		settings["text_scale"] = 1.3
	elif ts >= 1.08:
		settings["text_scale"] = 1.15
	else:
		settings["text_scale"] = 1.0
	settings_changed.emit()


func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "best_stars", best_stars)
	cfg.set_value("progress", "clears", clears)
	for key in settings.keys():
		cfg.set_value("settings", key, settings[key])
	cfg.save(SAVE_PATH)


func get_setting(key: String, fallback: Variant = null) -> Variant:
	return settings.get(key, fallback)


func set_setting(key: String, value: Variant, persist: bool = true) -> void:
	settings[key] = value
	settings_changed.emit()
	if persist:
		save_data()


func record_result(stars: int) -> void:
	best_stars = max(best_stars, stars)
	clears += 1
	save_data()


func reset_progress() -> void:
	best_stars = 0
	clears = 0
	save_data()
