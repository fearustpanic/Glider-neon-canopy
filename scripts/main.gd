extends Node

const LevelSelectScript = preload("res://scripts/ui/level_select.gd")
const LevelSceneScript = preload("res://scripts/levels/level_scene.gd")

var current_view: Node = null

func _ready() -> void:
    show_menu(1)

func _clear_view() -> void:
    if current_view and is_instance_valid(current_view):
        current_view.queue_free()
        current_view = null

func show_menu(chapter: int = 1) -> void:
    _clear_view()
    var menu = LevelSelectScript.new()
    menu.selected_chapter = chapter
    menu.level_selected.connect(start_level)
    add_child(menu)
    current_view = menu

func start_level(chapter: int, level: int) -> void:
    _clear_view()
    var lv = LevelSceneScript.new()
    lv.chapter_num = chapter
    lv.level_num = level
    lv.request_menu.connect(show_menu)
    lv.request_level.connect(start_level)
    add_child(lv)
    current_view = lv