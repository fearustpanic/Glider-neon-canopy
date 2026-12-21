extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal story_finished

var chapter_num: int = 1
var is_outro: bool = false

var lines: Array = []
var line_idx: int = 0
var shown_chars: float = 0.0
var last_int_chars: int = 0
var t: float = 0.0

var title_lbl: Label
var dialog_lbl: Label
var page_lbl: Label
var next_btn: Button
var pip_portrait: AnimatedSprite2D
var scene_bg: StoryNatureBG

class StoryNatureBG extends Node2D:
    var theme: Dictionary = {}
    var t: float = 0.0

    func _draw() -> void:
        var top_col: Color = theme["sky_top"]
        var mid_col_sky: Color = theme["sky_mid"]
        var bot_col: Color = theme["sky_bot"]
        var far_col: Color = theme["hill_far"]
        var mid_col: Color = theme["hill_mid"]
        var neon_col: Color = theme["neon"]
        var acc_col: Color = theme["accent"]

        for i in range(14):
            var f: float = float(i) / 13.0
            var c: Color = top_col.lerp(mid_col_sky, f * 2.0) if f < 0.5 else mid_col_sky.lerp(bot_col, (f - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        draw_circle(Vector2(385, 52), 26, acc_col * Color(1, 1, 1, 0.25))
        draw_circle(Vector2(385, 52), 16, Color(1.0, 0.98, 0.88, 0.72))

        for i in range(9):
            var hx: float = float(i) * 64.0 - 16.0
            var r: float = 54.0 + float((i * 19) % 24)
            draw_circle(Vector2(hx, 210.0), r, far_col)

        for i in range(16):
            var tx: float = float(i) * 34.0 + 8.0
            var th: float = 42.0 + float((i * 23) % 32)
            draw_rect(Rect2(tx - 3.0, 215.0 - th * 0.5, 6.0, th * 0.6), Color(0.36, 0.24, 0.16))
            draw_circle(Vector2(tx, 215.0 - th * 0.65), 16.0, mid_col)
            draw_circle(Vector2(tx + 5.0, 215.0 - th * 0.55), 11.0, mid_col.lightened(0.14))

        for i in range(12):
            var fx: float = fposmod(float(i * 41) + sin(t + float(i)) * 14.0, 480.0)
            var fy: float = 36.0 + fposmod(float(i * 29) + cos(t * 0.8 + float(i)) * 12.0, 100.0)
            draw_rect(Rect2(fx, fy, 2, 2), neon_col * Color(1, 1, 1, 0.78))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    var theme: Dictionary = GameManager.CHAPTER_THEMES[chapter_num]
    var story_data: Dictionary = GameManager.CHAPTER_STORIES[chapter_num]
    lines = story_data["outro"] if is_outro else story_data["intro"]

    AudioManager.play_bgm("ch" + str(chapter_num))

    scene_bg = StoryNatureBG.new()
    scene_bg.theme = theme
    add_child(scene_bg)

    pip_portrait = AnimatedSprite2D.new()
    pip_portrait.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_portrait.play("glide" if is_outro else "idle")
    pip_portrait.position = Vector2(92, 92)
    pip_portrait.scale = Vector2(3.6, 3.6)
    add_child(pip_portrait)

    var panel := PanelContainer.new()
    panel.position = Vector2(18, 144)
    panel.size = Vector2(444, 114)
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.99, 0.99, 0.96, 0.96)
    st.border_color = theme["ui_header"]
    st.set_border_width_all(3)
    st.set_corner_radius_all(8)
    st.set_content_margin_all(10)
    panel.add_theme_stylebox_override("panel", st)
    add_child(panel)

    var vbox := VBoxContainer.new()
    vbox.add_theme_constant_override("separation", 5)
    panel.add_child(vbox)

    var top_row := HBoxContainer.new()
    title_lbl = Label.new()
    title_lbl.text = str(story_data["outro_title"] if is_outro else story_data["intro_title"])
    title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    title_lbl.add_theme_font_size_override("font_size", 10)
    title_lbl.add_theme_color_override("font_color", theme["ui_header"])
    top_row.add_child(title_lbl)

    page_lbl = Label.new()
    page_lbl.add_theme_font_size_override("font_size", 9)
    page_lbl.add_theme_color_override("font_color", theme["ui_border"])
    top_row.add_child(page_lbl)
    vbox.add_child(top_row)

    dialog_lbl = Label.new()
    dialog_lbl.size_flags_vertical = Control.SIZE_EXPAND_FILL
    dialog_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
    dialog_lbl.add_theme_font_size_override("font_size", 10)
    dialog_lbl.add_theme_color_override("font_color", Color(0.14, 0.22, 0.22))
    vbox.add_child(dialog_lbl)

    var btn_row := HBoxContainer.new()
    btn_row.alignment = BoxContainer.ALIGNMENT_END
    btn_row.add_theme_constant_override("separation", 8)

    var skip_btn := Button.new()
    skip_btn.text = "Lewati ⏭"
    skip_btn.custom_minimum_size = Vector2(76, 22)
    skip_btn.add_theme_font_size_override("font_size", 9)
    skip_btn.pressed.connect(_on_skip)
    btn_row.add_child(skip_btn)

    next_btn = Button.new()
    next_btn.text = "Lanjut ▶"
    next_btn.custom_minimum_size = Vector2(88, 22)
    next_btn.add_theme_font_size_override("font_size", 9)
    next_btn.pressed.connect(_on_advance)
    btn_row.add_child(next_btn)
    vbox.add_child(btn_row)

    _show_current_line()

func _on_skip() -> void:
    AudioManager.play_sfx("click")
    emit_signal("story_finished")

func _show_current_line() -> void:
    shown_chars = 0.0
    last_int_chars = 0
    page_lbl.text = "%d / %d" % [line_idx + 1, lines.size()]
    dialog_lbl.text = ""
    next_btn.text = ("Mulai!" if not is_outro else "Lanjutkan ▶") if line_idx == lines.size() - 1 else "Lanjut ▶"

func _process(delta: float) -> void:
    t += delta
    scene_bg.t = t
    scene_bg.queue_redraw()
    pip_portrait.position.y = 90.0 + sin(t * 2.6) * 5.0

    var full_text: String = str(lines[line_idx])
    if int(shown_chars) < full_text.length():
        shown_chars += delta * 42.0
        var cur_len: int = mini(full_text.length(), int(shown_chars))
        dialog_lbl.text = full_text.substr(0, cur_len)
        if cur_len > last_int_chars and cur_len % 3 == 0:
            AudioManager.play_sfx("talk")
        last_int_chars = cur_len

    if Input.is_action_just_pressed("jump"):
        _on_advance()

func _on_advance() -> void:
    var full_text: String = str(lines[line_idx])
    if int(shown_chars) < full_text.length():
        shown_chars = float(full_text.length())
        dialog_lbl.text = full_text
        return
    AudioManager.play_sfx("click")
    line_idx += 1
    if line_idx >= lines.size():
        emit_signal("story_finished")
    else:
        _show_current_line()