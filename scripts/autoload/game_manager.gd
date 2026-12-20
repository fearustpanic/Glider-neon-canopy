extends Node

const TOTAL_CHAPTERS := 5
const LEVELS_PER_CHAPTER := 20
const SAVE_PATH := "user://glider_save_data.json"

const CHAPTER_THEMES := {
    1: {
        "name": "Biolume Lab",
        "season": "Musim Semi Sintetis",
        "sky_top": Color(0.04, 0.05, 0.14),
        "sky_bot": Color(0.08, 0.14, 0.28),
        "neon": Color(0.0, 0.95, 1.0),
        "accent": Color(1.0, 0.2, 0.6),
        "tile_base": Color(0.12, 0.16, 0.28),
        "tile_edge": Color(0.0, 0.9, 1.0),
        "weather": "fireflies",
        "crosswind": 0.0
    },
    2: {
        "name": "Acid Rain District",
        "season": "Musim Hujan Neon",
        "sky_top": Color(0.07, 0.03, 0.14),
        "sky_bot": Color(0.12, 0.22, 0.18),
        "neon": Color(0.25, 1.0, 0.45),
        "accent": Color(0.75, 0.2, 1.0),
        "tile_base": Color(0.14, 0.12, 0.24),
        "tile_edge": Color(0.25, 1.0, 0.45),
        "weather": "rain",
        "crosswind": -38.0
    },
    3: {
        "name": "Solar Cable Jungle",
        "season": "Musim Panas Elektrik",
        "sky_top": Color(0.16, 0.05, 0.14),
        "sky_bot": Color(0.32, 0.12, 0.16),
        "neon": Color(1.0, 0.65, 0.1),
        "accent": Color(1.0, 0.15, 0.55),
        "tile_base": Color(0.22, 0.12, 0.18),
        "tile_edge": Color(1.0, 0.65, 0.1),
        "weather": "sparks",
        "crosswind": 0.0
    },
    4: {
        "name": "Spore Mist Canopy",
        "season": "Musim Gugur Berkabut",
        "sky_top": Color(0.12, 0.04, 0.08),
        "sky_bot": Color(0.24, 0.14, 0.10),
        "neon": Color(1.0, 0.85, 0.25),
        "accent": Color(0.95, 0.35, 0.25),
        "tile_base": Color(0.20, 0.11, 0.12),
        "tile_edge": Color(1.0, 0.85, 0.25),
        "weather": "spores",
        "crosswind": 22.0
    },
    5: {
        "name": "Cryo Tower Summit",
        "season": "Musim Dingin Badai",
        "sky_top": Color(0.03, 0.08, 0.18),
        "sky_bot": Color(0.12, 0.24, 0.38),
        "neon": Color(0.55, 0.92, 1.0),
        "accent": Color(0.95, 0.98, 1.0),
        "tile_base": Color(0.14, 0.24, 0.36),
        "tile_edge": Color(0.7, 0.96, 1.0),
        "weather": "snow",
        "crosswind": -45.0
    }
}

var progress: Dictionary = {}
var current_chapter: int = 1
var current_level: int = 1

func _ready() -> void:
    _setup_inputs()
    init_default_progress()
    load_game()

func _setup_inputs() -> void:
    _add_key_action("move_left", [KEY_LEFT, KEY_A])
    _add_key_action("move_right", [KEY_RIGHT, KEY_D])
    _add_key_action("jump", [KEY_SPACE, KEY_W, KEY_UP, KEY_Z])
    _add_key_action("restart_level", [KEY_R])
    _add_key_action("back_menu", [KEY_ESCAPE])

func _add_key_action(action_name: String, keys: Array) -> void:
    if InputMap.has_action(action_name):
        return
    InputMap.add_action(action_name)
    for k in keys:
        var ev := InputEventKey.new()
        ev.physical_keycode = int(k)
        InputMap.action_add_event(action_name, ev)

func init_default_progress() -> void:
    progress.clear()
    for ch in range(1, TOTAL_CHAPTERS + 1):
        var ck: String = str(ch)
        progress[ck] = {}
        for lv in range(1, LEVELS_PER_CHAPTER + 1):
            progress[ck][str(lv)] = {
                "unlocked": (ch == 1 and lv == 1),
                "stars": 0
            }

func reset_progress() -> void:
    init_default_progress()
    save_game()

func complete_level(chapter: int, level: int, stars_earned: int) -> bool:
    if stars_earned < 1:
        return false
    var ck: String = str(chapter)
    var lk: String = str(level)
    var old_stars: int = int(progress[ck][lk]["stars"])
    progress[ck][lk]["stars"] = clampi(maxi(old_stars, stars_earned), 1, 3)

    if level < LEVELS_PER_CHAPTER:
        progress[ck][str(level + 1)]["unlocked"] = true
    elif chapter < TOTAL_CHAPTERS:
        progress[str(chapter + 1)]["1"]["unlocked"] = true

    save_game()
    return true

func get_level_data(chapter: int, level: int) -> Dictionary:
    return progress[str(chapter)][str(level)]

func get_chapter_stars(chapter: int) -> int:
    var total: int = 0
    for lv in range(1, LEVELS_PER_CHAPTER + 1):
        total += int(progress[str(chapter)][str(lv)]["stars"])
    return total

func get_total_stars() -> int:
    var total: int = 0
    for ch in range(1, TOTAL_CHAPTERS + 1):
        total += get_chapter_stars(ch)
    return total

func save_game() -> void:
    var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if file:
        file.store_string(JSON.stringify(progress, "\t"))

func load_game() -> void:
    if not FileAccess.file_exists(SAVE_PATH):
        return
    var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
    if not file:
        return
    var parsed = JSON.parse_string(file.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    for ch in range(1, TOTAL_CHAPTERS + 1):
        var ck: String = str(ch)
        if parsed.has(ck) and typeof(parsed[ck]) == TYPE_DICTIONARY:
            for lv in range(1, LEVELS_PER_CHAPTER + 1):
                var lk: String = str(lv)
                if parsed[ck].has(lk) and typeof(parsed[ck][lk]) == TYPE_DICTIONARY:
                    progress[ck][lk]["unlocked"] = bool(parsed[ck][lk].get("unlocked", ch == 1 and lv == 1))
                    progress[ck][lk]["stars"] = int(parsed[ck][lk].get("stars", 0))