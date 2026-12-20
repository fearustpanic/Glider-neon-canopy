extends Node

const TOTAL_CHAPTERS := 5
const LEVELS_PER_CHAPTER := 20
const SAVE_PATH := "user://glider_save_data.json"

const CHAPTER_FOLDERS := {
	1: "ch01_biolume",
	2: "ch02_acid_rain",
	3: "ch03_solar_cable",
	4: "ch04_spore_mist",
	5: "ch05_cryo_tower"
}

const CHAPTER_NAMES := {
	1: "Ch.1 - Biolume Lab",
	2: "Ch.2 - Acid Rain District",
	3: "Ch.3 - Solar Cable Jungle",
	4: "Ch.4 - Spore Mist Canopy",
	5: "Ch.5 - Cryo Tower Summit"
}

# Struktur data: progress["1"]["1"] = {"unlocked": true, "stars": 0}
var progress: Dictionary = {}
var current_chapter: int = 1
var current_level: int = 1

func _ready() -> void:
	init_default_progress()
	load_game()

func init_default_progress() -> void:
	progress.clear()
	for ch in range(1, TOTAL_CHAPTERS + 1):
		var ch_key := str(ch)
		progress[ch_key] = {}
		for lv in range(1, LEVELS_PER_CHAPTER + 1):
			var lv_key := str(lv)
			progress[ch_key][lv_key] = {
				"unlocked": (ch == 1 and lv == 1),
				"stars": 0
			}

func complete_level(chapter: int, level: int, stars_earned: int) -> bool:
	# Syarat minimal menang: 1 bintang
	if stars_earned < 1:
		return false

	var ch_key := str(chapter)
	var lv_key := str(level)
	var old_stars: int = progress[ch_key][lv_key]["stars"]
	progress[ch_key][lv_key]["stars"] = clampi(maxi(old_stars, stars_earned), 1, 3)

	# Buka level berikutnya atau chapter berikutnya
	if level < LEVELS_PER_CHAPTER:
		progress[ch_key][str(level + 1)]["unlocked"] = true
	elif chapter < TOTAL_CHAPTERS:
		progress[str(chapter + 1)]["1"]["unlocked"] = true

	save_game()
	return true

func get_level_data(chapter: int, level: int) -> Dictionary:
	return progress[str(chapter)][str(level)]

func get_chapter_stars(chapter: int) -> int:
	var total := 0
	for lv in range(1, LEVELS_PER_CHAPTER + 1):
		total += int(progress[str(chapter)][str(lv)]["stars"])
	return total # Maksimal 60 bintang per chapter (300 bintang total)

func get_level_scene_path(chapter: int, level: int) -> String:
	var folder: String = CHAPTER_FOLDERS[chapter]
	return "res://scenes/levels/%s/level_%02d.tscn" % [folder, level]

func load_level(chapter: int, level: int) -> void:
	current_chapter = chapter
	current_level = level
	var path := get_level_scene_path(chapter, level)
	if ResourceLoader.exists(path):
		get_tree().change_scene_to_file(path)
	else:
		push_warning("Level belum dibuat: " + path)

func save_game() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(progress, "\t"))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file:
		var parsed = JSON.parse_string(file.get_as_text())
		if typeof(parsed) == TYPE_DICTIONARY:
			progress = parsed