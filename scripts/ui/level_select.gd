class_name LevelSelectUI
extends Control

signal level_selected(chapter: int, level: int)

var selected_chapter: int = 1
var bg_rect: ColorRect
var title_lbl: Label
var sub_lbl: Label
var chapter_tabs: HBoxContainer
var level_grid: GridContainer

func _ready() -> void:
    set_anchors_preset(Control.PRESET_FULL_RECT)
    size = Vector2(480, 270)

    bg_rect = ColorRect.new()
    bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    bg_rect.size = Vector2(480, 270)
    add_child(bg_rect)

    var margin := MarginContainer.new()
    margin.set_anchors_preset(Control.PRESET_FULL_RECT)
    margin.size = Vector2(480, 270)
    margin.add_theme_constant_override("margin_left", 14)
    margin.add_theme_constant_override("margin_right", 14)
    margin.add_theme_constant_override("margin_top", 8)
    margin.add_theme_constant_override("margin_bottom", 8)
    add_child(margin)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 6)
    margin.add_child(vbox)

    # Header Judul + Total Bintang
    var head := HBoxContainer.new()
    title_lbl = Label.new()
    title_lbl.text = "GLIDER OF THE NEON CANOPY"
    title_lbl.add_theme_font_size_override("font_size", 14)
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(title_lbl)

    var total_lbl := Label.new()
    total_lbl.text = "Total ★ %d / 300" % GameManager.get_total_stars()
    total_lbl.add_theme_font_size_override("font_size", 11)
    total_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25))
    head.add_child(total_lbl)
    vbox.add_child(head)

    # 5 Tab Chapter
    chapter_tabs = HBoxContainer.new()
    chapter_tabs.add_theme_constant_override("separation", 4)
    vbox.add_child(chapter_tabs)

    # Nama & Musim Chapter Aktif
    sub_lbl = Label.new()
    sub_lbl.add_theme_font_size_override("font_size", 10)
    vbox.add_child(sub_lbl)

    # Grid 5x4 = 20 Level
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
    sub_lbl.text = "Chapter %d: %s  —  %s  (%d/60 ★)" % [chapter, t["name"], t["season"], GameManager.get_chapter_stars(chapter)]
    sub_lbl.add_theme_color_override("font_color", t["accent"])

    for c in chapter_tabs.get_children():
        c.queue_free()
    for ch in range(1, GameManager.TOTAL_CHAPTERS + 1):
        var ct: Dictionary = GameManager.CHAPTER_THEMES[ch]
        var btn := Button.new()
        btn.text = "Ch.%d (%d★)" % [ch, GameManager.get_chapter_stars(ch)]
        btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        btn.add_theme_font_size_override("font_size", 9)
        var active := (ch == chapter)
        btn.add_theme_stylebox_override("normal", _make_btn_style(ct["neon"], ct["sky_bot"] if active else Color(0.06, 0.06, 0.12)))
        btn.pressed.connect(_render_chapter.bind(ch))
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
            var stars := int(data["stars"])
            var star_txt := "★".repeat(stars) + "☆".repeat(3 - stars)
            var tag := "BOSS" if (chapter == 5 and lv == 20) else ("Lv %02d" % lv)
            btn.text = "%s\n%s" % [tag, star_txt]
            btn.add_theme_stylebox_override("normal", _make_btn_style(t["neon"], t["sky_bot"]))
            btn.add_theme_color_override("font_color", Color(1.0, 0.92, 0.4) if stars > 0 else Color.WHITE)
            btn.pressed.connect(func(): emit_signal("level_selected", chapter, lv))
        else:
            btn.text = "Lv %02d\n[TERKUNCI]" % lv
            btn.disabled = true
            btn.add_theme_stylebox_override("disabled", _make_btn_style(Color(0.22, 0.22, 0.3), Color(0.05, 0.05, 0.1)))
        level_grid.add_child(btn)