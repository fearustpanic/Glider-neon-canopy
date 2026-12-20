extends Node

const TitleScreenScript = preload("res://scripts/ui/title_screen.gd")
const SettingsScreenScript = preload("res://scripts/ui/settings_screen.gd")
const LevelSelectScript = preload("res://scripts/ui/level_select.gd")
const LevelSceneScript = preload("res://scripts/levels/level_scene.gd")

var current_view: Node = null
var last_chapter: int = 1
var settings_return_target: String = "title"

func _ready() -> void:
    show_title()

func _clear_view() -> void:
    if current_view and is_instance_valid(current_view):
        current_view.queue_free()
        current_view = null

func show_title() -> void:
    _clear_view()
    var title = TitleScreenScript.new()
    title.start_pressed.connect(func(): show_menu(last_chapter))
    title.settings_pressed.connect(func(): show_settings("title"))
    title.quit_pressed.connect(func(): get_tree().quit())
    add_child(title)
    current_view = title

func show_settings(return_to: String = "title") -> void:
    settings_return_target = return_to
    _clear_view()
    var settings = SettingsScreenScript.new()
    settings.back_pressed.connect(func():
        if settings_return_target == "menu":
            show_menu(last_chapter)
        else:
            show_title()
    )
    add_child(settings)
    current_view = settings

func show_menu(chapter: int = 1) -> void:
    last_chapter = chapter
    _clear_view()
    var menu = LevelSelectScript.new()
    menu.selected_chapter = chapter
    menu.level_selected.connect(start_level)
    menu.back_to_title.connect(show_title)
    menu.open_settings.connect(func(): show_settings("menu"))
    add_child(menu)
    current_view = menu

func start_level(chapter: int, level: int) -> void:
    last_chapter = chapter
    _clear_view()
    var lv = LevelSceneScript.new()
    lv.chapter_num = chapter
    lv.level_num = level
    lv.request_menu.connect(show_menu)
    lv.request_level.connect(start_level)
    add_child(lv)
    current_view = lv