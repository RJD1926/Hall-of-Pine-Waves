extends Node
## Handles local JSON save data for player profile, belt rank, and story progress.

const SAVE_PATH := "user://karate_arena_save.json"

var data: Dictionary = {}

func _ready() -> void:
	load_game()

func get_default_data() -> Dictionary:
	return {
		"username": "Kenji",
		"profile_initialized": false,
		"selected_character": "kenji_kuroda",
		"belt_rank": "White Belt",
		"belt_index": 0,
		"level": 1,
		"xp": 0,
		"wins": 0,
		"losses": 0,
		"story_chapter": 1,
		"unlocked_characters": ["kenji_kuroda", "ren_takahashi"],
		"gi_color": [0.95, 0.94, 0.91],
		"belt_color": [0.95, 0.94, 0.92],
		"kata_best_scores": {},
		"match_history": []
	}

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		data = get_default_data()
		save_game()
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		data = get_default_data()
		return
	var parsed = JSON.parse_string(file.get_as_text())
	file.close()
	if typeof(parsed) == TYPE_DICTIONARY:
		data = get_default_data()
		for k in parsed.keys():
			data[k] = parsed[k]
	else:
		data = get_default_data()

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: Could not open save file for writing.")
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()

func has_continue_save() -> bool:
	return int(data.get("story_chapter", 1)) >= 1
