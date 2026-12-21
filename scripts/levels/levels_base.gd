extends Node2D

@export var chapter_number: int = 1
@export var level_number: int = 1
@export var par_time_seconds: float = 45.0 # Target waktu untuk Bintang 3

var total_chips: int = 0
var collected_chips: int = 0
var elapsed_time: float = 0.0
var level_finished: bool = false

@onready var player = $Player
@onready var result_popup = $HUD/LevelCompletePopup

func _ready() -> void:
    player.add_to_group("player")
    player.player_died.connect(_on_player_died)

    # Hitung otomatis seluruh Bio-Chip yang dipasang di level ini
    var chips := get_tree().get_nodes_in_group("bio_chips")
    total_chips = chips.size()
    for chip in chips:
        chip.collected.connect(_on_chip_collected)

    $GoalPortal.body_entered.connect(_on_goal_reached)

func _process(delta: float) -> void:
    if not level_finished:
        elapsed_time += delta

func _on_chip_collected() -> void:
    collected_chips += 1

func _on_goal_reached(body: Node2D) -> void:
    if level_finished or not body.is_in_group("player"):
        return
    level_finished = true

    # Hitung Perolehan 1 - 3 Bintang
    var stars := 1 # Bintang 1 otomatis didapat saat mencapai Goal (Syarat Minimal Menang)

    var chip_ratio := 1.0 if total_chips == 0 else float(collected_chips) / float(total_chips)
    if chip_ratio >= 0.8:
        stars += 1 # Bintang 2: >= 80% Bio-Chip

    if elapsed_time <= par_time_seconds or not player.took_damage:
        stars += 1 # Bintang 3: Cepat atau Tanpa Damage

    GameManager.complete_level(chapter_number, level_number, stars)
    result_popup.show_result(chapter_number, level_number, stars, elapsed_time, collected_chips, total_chips)

func _on_player_died() -> void:
    # Gagal (0 bintang) -> restart level
    get_tree().reload_current_scene()