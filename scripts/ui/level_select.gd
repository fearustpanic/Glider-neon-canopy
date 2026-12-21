class_name LevelSelectUI
extends Control

signal level_selected(chapter: int, level: int)
signal story_replay_requested(chapter: int)
signal back_to_title
signal open_customize
signal open_settings

var selected_chapter: int = 1
var bg_rect: ColorRect
var title_lbl: Label
var sub_lbl: Label
var chapter_tabs: HBoxContainer
var level_grid: GridContainer

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_rect = ColorRect.new()
    bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg_rect)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 12)
    margin.add_theme_constant_override("margin_right", 12)
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    add_child(margin)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 5)
    margin.add_child(vbox)

    var head := HBoxContainer.new()
    head.add_theme_constant_override("separation", 5)

    var back_btn := Button.new()
    back_btn.text = "◀ Title"
    back_btn.add_theme_font_size_override("font_size", 8)
    back_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("back_to_title")
    )
    head.add_child(back_btn)

    title_lbl = Label.new()
    title_lbl.text = "PILIH ALAM & LEVEL"
    title_lbl.add_theme_font_size_override("font_size", 11)
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(title_lbl)

    var total_lbl := Label.new()
    total_lbl.text = "★ %d/300" % GameManager.get_total_stars()
    total_lbl.add_theme_font_size_override("font_size", 9)
    total_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25))
    head.add_child(total_lbl)

    var cust_btn := Button.new()
    cust_btn.text = "🎨 Pip"
    cust_btn.add_theme_font_size_override("font_size", 8)
    cust_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("open_customize")
    )
    head.add_child(cust_btn)

    var set_btn := Button.new()
    set_btn.text = "⚙"
    set_btn.add_theme_font_size_override("font_size", 8)
    set_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("open_settings")
    )
    head.add_child(set_btn)
    vbox.add_child(head)

    chapter_tabs = HBoxContainer.new()
    chapter_tabs.add_theme_constant_override("separation", 4)
    vbox.add_child(chapter_tabs)

    var sub_row := HBoxContainer.new()
    sub_lbl = Label.new()
    sub_lbl.add_theme_font_size_override("font_size", 9)
    sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sub_row.add_child(sub_lbl)

    var story_btn := Button.new()
    story_btn.text = "📖 Cerita Chapter"
    story_btn.add_theme_font_size_override("font_size", 8)
    story_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("story_replay_requested", selected_chapter)
    )
    sub_row.add_child(story_btn)
    vbox.add_child(sub_row)

    level_grid = GridContainer.new()
    level_grid.columns = 5
    level_grid.add_theme_constant_override("h_separation", 6)
    level_grid.add_theme_constant_override("v_separation", 6)
    level_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    vbox.add_child(level_grid)

    _render_chapter(selected_chapter)

func _make_btn_style(border_col: Color, bg_col: Color) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg_col
    s.border_color = border_col
    s.set_border_width_all(1)
    s.set_corner_radius_all(4)
    return s

func _render_chapter(chapter: int) -> void:
    selected_chapter = chapter
    var t: Dictionary = GameManager.CHAPTER_THEMES[chapter]
    bg_rect.color = t["sky_top"]
    title_lbl.add_theme_color_override("font_color", t["neon"])
    sub_lbl.text = "Ch.%d: %s (%s) — %d/60 ★" % [chapter, t["name"], t["season"], GameManager.get_chapter_stars(chapter)]
    sub_lbl.add_theme_color_override("font_color", t["accent"])

    for c in chapter_tabs.get_children():
        c.queue_free()
    for ch in range(1, GameManager.TOTAL_CHAPTERS + 1):
        var ct: Dictionary = GameManager.CHAPTER_THEMES[ch]
        var btn := Button.new()
        btn.text = "Ch.%d (%d★)" % [ch, GameManager.get_chapter_stars(ch)]
        btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        btn.add_theme_font_size_override("font_size", 9)
        var active: bool = (ch == chapter)
        btn.add_theme_stylebox_override("normal", _make_btn_style(ct["neon"], ct["sky_bot"] if active else Color(0.06, 0.08, 0.12)))
        btn.pressed.connect(func():
            AudioManager.play_sfx("click")
            _render_chapter(ch)
        )
        chapter_tabs.add_child(btn)

    for c in level_grid.get_children():
        c.queue_free()
    for lv in range(1, GameManager.LEVELS_PER_CHAPTER + 1):
        var data := GameManager.get_level_data(chapter, lv)
        var btn := Button.new()
        btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
        btn.add_theme_font_size_override("font_size", 9)

        if data["unlocked"]:
            var stars: int = int(data["stars"])
            var star_txt: String = "★".repeat(stars) + "☆".repeat(3 - stars)
            var tag: String = "BOSS" if (chapter == 5 and lv == 20) else ("Lv %02d" % lv)
            btn.text = "%s\n%s" % [tag, star_txt]
            btn.add_theme_stylebox_override("normal", _make_btn_style(t["neon"], t["sky_bot"]))
            btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.4) if stars > 0 else Color.WHITE)
            btn.pressed.connect(func():
                AudioManager.play_sfx("click")
                emit_signal("level_selected", chapter, lv)
            )
        else:
            btn.text = "Lv %02d\n[TERKUNCI]" % lv
            btn.disabled = true
            btn.add_theme_stylebox_override("disabled", _make_btn_style(Color(0.22, 0.25, 0.30), Color(0.05, 0.07, 0.10)))
        level_grid.add_child(btn)