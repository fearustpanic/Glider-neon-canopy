class_name LevelSelectUI
extends Control

signal level_selected(chapter: int, level: int)
signal story_replay_requested(chapter: int)
signal back_to_title
signal open_customize
signal open_settings

var selected_chapter: int = 1
var bg_rect: ColorRect
var ambient_fx: CPUParticles2D
var header_panel: PanelContainer
var title_lbl: Label
var total_lbl: Label
var sub_lbl: Label
var chapter_tabs: HBoxContainer
var level_grid: GridContainer

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_rect = ColorRect.new()
    bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(bg_rect)

    ambient_fx = CPUParticles2D.new()
    ambient_fx.position = Vector2(240, 140)
    ambient_fx.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    ambient_fx.emission_rect_extents = Vector2(240, 130)
    ambient_fx.amount = 18
    ambient_fx.lifetime = 4.0
    ambient_fx.gravity = Vector2.ZERO
    ambient_fx.direction = Vector2(0.2, -0.4)
    ambient_fx.spread = 180.0
    ambient_fx.initial_velocity_min = 4.0
    ambient_fx.initial_velocity_max = 12.0
    ambient_fx.scale_amount_min = 1.4
    ambient_fx.scale_amount_max = 2.4
    add_child(ambient_fx)

    var margin := MarginContainer.new()
    margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    margin.add_theme_constant_override("margin_left", 10)
    margin.add_theme_constant_override("margin_right", 10)
    margin.add_theme_constant_override("margin_top", 7)
    margin.add_theme_constant_override("margin_bottom", 8)
    add_child(margin)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 5)
    margin.add_child(vbox)

    header_panel = PanelContainer.new()
    vbox.add_child(header_panel)

    var head := HBoxContainer.new()
    head.add_theme_constant_override("separation", 6)
    header_panel.add_child(head)

    var back_btn := _make_pill_btn("◀ Lobby", Color(0.20, 0.30, 0.30), Color(0.90, 0.96, 0.92), Color(0.40, 0.62, 0.54))
    back_btn.pressed.connect(_on_back_pressed)
    head.add_child(back_btn)

    title_lbl = Label.new()
    title_lbl.text = "PILIH ALAM & LEVEL"
    title_lbl.add_theme_font_size_override("font_size", 11)
    title_lbl.add_theme_color_override("font_color", Color(0.92, 0.96, 0.92))
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    head.add_child(title_lbl)

    total_lbl = Label.new()
    total_lbl.text = "★ %d/300" % GameManager.get_total_stars()
    total_lbl.add_theme_font_size_override("font_size", 10)
    total_lbl.add_theme_color_override("font_color", Color(0.95, 0.82, 0.38))
    head.add_child(total_lbl)

    var cust_btn := _make_pill_btn("🎨 MOMO", Color(0.32, 0.25, 0.15), Color(0.96, 0.90, 0.74), Color(0.76, 0.60, 0.32))
    cust_btn.pressed.connect(_on_cust_pressed)
    head.add_child(cust_btn)

    var set_btn := _make_pill_btn("⚙", Color(0.22, 0.26, 0.34), Color(0.90, 0.94, 0.98), Color(0.45, 0.56, 0.70))
    set_btn.custom_minimum_size = Vector2(24, 20)
    set_btn.pressed.connect(_on_settings_pressed)
    head.add_child(set_btn)

    chapter_tabs = HBoxContainer.new()
    chapter_tabs.add_theme_constant_override("separation", 4)
    vbox.add_child(chapter_tabs)

    var sub_row := HBoxContainer.new()
    sub_lbl = Label.new()
    sub_lbl.add_theme_font_size_override("font_size", 10)
    sub_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    sub_row.add_child(sub_lbl)

    var story_btn := _make_pill_btn("📖 Cerita", Color(0.20, 0.28, 0.30), Color(0.90, 0.95, 0.94), Color(0.44, 0.64, 0.60))
    story_btn.pressed.connect(_on_story_pressed)
    sub_row.add_child(story_btn)
    vbox.add_child(sub_row)

    level_grid = GridContainer.new()
    level_grid.columns = 5
    level_grid.add_theme_constant_override("h_separation", 6)
    level_grid.add_theme_constant_override("v_separation", 6)
    level_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
    vbox.add_child(level_grid)

    _render_chapter(selected_chapter)

func _make_pill_btn(txt: String, bg: Color, fg: Color, bd: Color) -> Button:
    var b := Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(0, 20)
    b.add_theme_font_size_override("font_size", 8)
    b.add_theme_color_override("font_color", fg)
    b.add_theme_color_override("font_hover_color", Color.WHITE)
    var st := StyleBoxFlat.new()
    st.bg_color = bg
    st.border_color = bd
    st.set_border_width_all(1)
    st.set_corner_radius_all(5)
    st.set_content_margin_all(3)
    var hv := st.duplicate()
    hv.bg_color = bg.lightened(0.14)
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", hv)
    b.add_theme_stylebox_override("pressed", hv)
    return b

func _make_btn_style(border_col: Color, bg_col: Color, bw: int = 2) -> StyleBoxFlat:
    var s := StyleBoxFlat.new()
    s.bg_color = bg_col
    s.border_color = border_col
    s.set_border_width_all(bw)
    s.set_corner_radius_all(6)
    return s

func _on_back_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("back_to_title")

func _on_cust_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("open_customize")

func _on_settings_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("open_settings")

func _on_story_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("story_replay_requested", selected_chapter)

func _on_chapter_tab_pressed(ch: int) -> void:
    AudioManager.play_sfx("click")
    _render_chapter(ch)

func _on_level_btn_pressed(ch: int, lv: int) -> void:
    AudioManager.play_sfx("click")
    emit_signal("level_selected", ch, lv)

func _render_chapter(chapter: int) -> void:
    selected_chapter = chapter
    var t: Dictionary = GameManager.CHAPTER_THEMES[chapter]
    var ui_bg: Color = t["ui_bg"]
    var ui_header: Color = t["ui_header"]
    var ui_card: Color = t["ui_card"]
    var ui_locked: Color = t["ui_card_locked"]
    var ui_border: Color = t["ui_border"]
    var ui_text: Color = t["ui_text"]
    var ui_sub: Color = t["ui_sub"]

    bg_rect.color = ui_bg
    ambient_fx.color = t["neon"] * Color(1, 1, 1, 0.32)

    var hst := StyleBoxFlat.new()
    hst.bg_color = ui_header
    hst.border_color = ui_border * Color(1, 1, 1, 0.55)
    hst.set_border_width_all(1)
    hst.set_corner_radius_all(6)
    hst.set_content_margin_all(4)
    header_panel.add_theme_stylebox_override("panel", hst)

    sub_lbl.text = "Ch.%d: %s (%s) — %d/60 ★" % [chapter, str(t["name"]), str(t["season"]), GameManager.get_chapter_stars(chapter)]
    sub_lbl.add_theme_color_override("font_color", ui_sub)

    for c in chapter_tabs.get_children():
        c.queue_free()
    for ch in range(1, GameManager.TOTAL_CHAPTERS + 1):
        var ct: Dictionary = GameManager.CHAPTER_THEMES[ch]
        var ch_card: Color = ct["ui_card"]
        var ch_border: Color = ct["ui_border"]
        var ch_text: Color = ct["ui_text"]
        var btn := Button.new()
        btn.text = "Ch.%d (%d★)" % [ch, GameManager.get_chapter_stars(ch)]
        btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        btn.custom_minimum_size = Vector2(0, 21)
        btn.add_theme_font_size_override("font_size", 8)
        var active: bool = (ch == chapter)
        if active:
            btn.add_theme_stylebox_override("normal", _make_btn_style(ch_border.lightened(0.2), ch_border.darkened(0.32), 2))
            btn.add_theme_stylebox_override("hover", _make_btn_style(ch_border.lightened(0.25), ch_border.darkened(0.25), 2))
            btn.add_theme_color_override("font_color", Color(0.98, 0.98, 0.95))
        else:
            btn.add_theme_stylebox_override("normal", _make_btn_style(ch_border * Color(1, 1, 1, 0.5), ch_card.darkened(0.18), 1))
            btn.add_theme_stylebox_override("hover", _make_btn_style(ch_border, ch_card, 1))
            btn.add_theme_color_override("font_color", ch_text * Color(1, 1, 1, 0.78))
        btn.pressed.connect(_on_chapter_tab_pressed.bind(ch))
        chapter_tabs.add_child(btn)

    for c in level_grid.get_children():
        c.queue_free()
    for lv in range(1, GameManager.LEVELS_PER_CHAPTER + 1):
        var data := GameManager.get_level_data(chapter, lv)
        var btn := Button.new()
        btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        btn.size_flags_vertical = Control.SIZE_EXPAND_FILL
        btn.add_theme_font_size_override("font_size", 9)

        if bool(data["unlocked"]):
            var stars: int = int(data["stars"])
            var star_txt: String = "★".repeat(stars) + "☆".repeat(3 - stars)
            var tag: String = "BOSS" if (chapter == 5 and lv == 20) else ("Lv %02d" % lv)
            btn.text = "%s\n%s" % [tag, star_txt]
            var is_gold: bool = (stars == 3)
            var card_bg: Color = Color(0.28, 0.23, 0.13) if is_gold else ui_card
            var card_bd: Color = Color(0.86, 0.68, 0.24) if is_gold else ui_border
            var card_hv: Color = card_bg.lightened(0.12)
            btn.add_theme_stylebox_override("normal", _make_btn_style(card_bd, card_bg, 2))
            btn.add_theme_stylebox_override("hover", _make_btn_style(card_bd.lightened(0.2), card_hv, 2))
            btn.add_theme_stylebox_override("pressed", _make_btn_style(card_bd.lightened(0.2), card_hv, 2))
            btn.add_theme_color_override("font_color", Color(0.96, 0.84, 0.42) if is_gold else ui_text)
            btn.add_theme_color_override("font_hover_color", Color.WHITE)
            btn.pressed.connect(_on_level_btn_pressed.bind(chapter, lv))
        else:
            btn.text = "Lv %02d\n🔒" % lv
            btn.disabled = true
            btn.add_theme_stylebox_override("disabled", _make_btn_style(ui_locked.lightened(0.10), ui_locked, 1))
            btn.add_theme_color_override("font_disabled_color", ui_text * Color(1, 1, 1, 0.34))
        level_grid.add_child(btn)