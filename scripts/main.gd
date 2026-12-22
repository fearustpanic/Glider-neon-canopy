extends Node

const LoadingScreenScript = preload("res://scripts/ui/loading_screen.gd")
const TitleScreenScript = preload("res://scripts/ui/title_screen.gd")
const CustomizeScreenScript = preload("res://scripts/ui/customize_screen.gd")
const SettingsScreenScript = preload("res://scripts/ui/settings_screen.gd")
const StoryScreenScript = preload("res://scripts/ui/story_screen.gd")
const TutorialScreenScript = preload("res://scripts/ui/tutorial_screen.gd")
const LevelSelectScript = preload("res://scripts/ui/level_select.gd")
const LevelSceneScript = preload("res://scripts/levels/level_scene.gd")

var current_view: Node = null
var last_chapter: int = 1
var return_target: String = "title"
var pending_story_action: String = "menu"
var pending_story_chapter: int = 1

func _ready() -> void:
    show_loading()

func _clear_view() -> void:
    if current_view and is_instance_valid(current_view):
        current_view.queue_free()
        current_view = null

func show_loading() -> void:
    _clear_view()
    var ld = LoadingScreenScript.new()
    ld.loading_finished.connect(show_title)
    add_child(ld)
    current_view = ld

func show_title() -> void:
    _clear_view()
    var title = TitleScreenScript.new()
    title.start_pressed.connect(_on_title_start)
    title.customize_pressed.connect(_on_title_customize)
    title.settings_pressed.connect(_on_title_settings)
    title.quit_pressed.connect(_on_title_quit)
    add_child(title)
    current_view = title

func _on_title_start() -> void:
    show_menu(last_chapter)

func _on_title_customize() -> void:
    show_customize("title")

func _on_title_settings() -> void:
    show_settings("title")

func _on_title_quit() -> void:
    get_tree().quit()

func show_customize(from_screen: String = "title") -> void:
    return_target = from_screen
    _clear_view()
    var cust = CustomizeScreenScript.new()
    cust.back_pressed.connect(_on_subscreen_back)
    add_child(cust)
    current_view = cust

func show_settings(from_screen: String = "title") -> void:
    return_target = from_screen
    _clear_view()
    var settings = SettingsScreenScript.new()
    settings.back_pressed.connect(_on_subscreen_back)
    add_child(settings)
    current_view = settings

func _on_subscreen_back() -> void:
    if return_target == "menu":
        show_menu(last_chapter)
    else:
        show_title()

func show_menu(chapter: int = 1) -> void:
    last_chapter = chapter
    _clear_view()
    var menu = LevelSelectScript.new()
    menu.selected_chapter = chapter
    menu.level_selected.connect(on_level_picked)
    menu.story_replay_requested.connect(_on_story_replay)
    menu.back_to_title.connect(show_title)
    menu.open_customize.connect(_on_menu_customize)
    menu.open_settings.connect(_on_menu_settings)
    add_child(menu)
    current_view = menu

func _on_menu_customize() -> void:
    show_customize("menu")

func _on_menu_settings() -> void:
    show_settings("menu")

func _on_story_replay(ch: int) -> void:
    pending_story_action = "menu"
    pending_story_chapter = ch
    show_story(ch, false)

func on_level_picked(chapter: int, level: int) -> void:
    last_chapter = chapter
    if level == 1:
        pending_story_action = "start_level_1"
        pending_story_chapter = chapter
        show_story(chapter, false)
    else:
        start_level(chapter, level)

func show_story(chapter: int, is_outro: bool) -> void:
    _clear_view()
    var st = StoryScreenScript.new()
    st.chapter_num = chapter
    st.is_outro = is_outro
    st.story_finished.connect(_on_story_finished)
    add_child(st)
    current_view = st

func show_tutorial() -> void:
    _clear_view()
    var tut = TutorialScreenScript.new()
    tut.tutorial_done.connect(_on_tutorial_done)
    add_child(tut)
    current_view = tut

func _on_tutorial_done() -> void:
    start_level(1, 1)

func _on_story_finished() -> void:
    if pending_story_action == "start_level_1":
        if pending_story_chapter == 1:
            show_tutorial()
        else:
            start_level(pending_story_chapter, 1)
    elif pending_story_action == "after_outro":
        if pending_story_chapter < GameManager.TOTAL_CHAPTERS:
            pending_story_chapter += 1
            pending_story_action = "start_level_1"
            show_story(pending_story_chapter, false)
        else:
            show_title()
    else:
        show_menu(pending_story_chapter)

func start_level(chapter: int, level: int) -> void:
    last_chapter = chapter
    _clear_view()
    var lv = LevelSceneScript.new()
    lv.chapter_num = chapter
    lv.level_num = level
    lv.request_menu.connect(show_menu)
    lv.request_level.connect(start_level)
    lv.request_chapter_outro.connect(_on_chapter_completed)
    add_child(lv)
    current_view = lv

func _on_chapter_completed(chapter: int) -> void:
    pending_story_action = "after_outro"
    pending_story_chapter = chapter
    show_story(chapter, true)