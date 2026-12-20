extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal start_pressed
signal settings_pressed
signal quit_pressed

var t: float = 0.0
var bg_canvas: TitleNeonBG
var pip_sprite: AnimatedSprite2D
var pip_particles: CPUParticles2D
var title_lbl: Label

class TitleNeonBG extends Node2D:
    var scroll: float = 0.0
    var towers: Array = []
    var stars: Array = []

    func _ready() -> void:
        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(42):
            stars.append(Vector3(rng.randf_range(0, 480), rng.randf_range(6, 130), rng.randf_range(0.4, 1.0)))
        for i in range(26):
            towers.append({
                "x": i * 32.0,
                "w": rng.randf_range(16.0, 32.0),
                "h": rng.randf_range(45.0, 145.0),
                "cyan": rng.randf() > 0.45
            })

    func _draw() -> void:
        var top_col := Color(0.03, 0.04, 0.12)
        var bot_col := Color(0.11, 0.10, 0.28)
        for i in range(12):
            draw_rect(Rect2(0, i * 24, 480, 25), top_col.lerp(bot_col, float(i) / 11.0))

        # Bintang berkelip
        for s in stars:
            var v: Vector3 = s
            var alpha: float = 0.35 + 0.55 * absf(sin(scroll * 0.05 + v.x))
            draw_rect(Rect2(v.x, v.y, 2, 2), Color(0.7, 0.95, 1.0, alpha))

        # Bulan neon raksasa
        draw_circle(Vector2(378, 66), 36, Color(1.0, 0.2, 0.6, 0.16))
        draw_circle(Vector2(378, 66), 24, Color(0.0, 0.95, 1.0, 0.28))

        # Gedung & kanopi parallax bergerak otomatis
        for b in towers:
            var bx: float = float(b["x"])
            var bw: float = float(b["w"])
            var bh: float = float(b["h"])
            var px: float = fposmod(bx - scroll * 18.0, 620.0) - 60.0
            var py: float = 270.0 - bh
            draw_rect(Rect2(px, py, bw, bh), Color(0.04, 0.05, 0.14))
            var col: Color = Color(0.0, 0.95, 1.0, 0.65) if bool(b["cyan"]) else Color(1.0, 0.22, 0.62, 0.65)
            draw_rect(Rect2(px + 3, py + 4, bw - 6, 2), col)
            draw_rect(Rect2(px + 5, py + 12, 3, 3), col)
            draw_rect(Rect2(px + bw - 8, py + 18, 3, 3), col)

        # Lapis depan neon
        for i in range(14):
            var px: float = fposmod(i * 64.0 - scroll * 42.0, 700.0) - 80.0
            var h: float = 34.0 + float((i * 29) % 36)
            draw_rect(Rect2(px, 270.0 - h, 28, h), Color(0.02, 0.02, 0.08))
            draw_rect(Rect2(px, 270.0 - h, 28, 2), Color(0.0, 0.95, 1.0, 0.85))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_canvas = TitleNeonBG.new()
    add_child(bg_canvas)

    # Animasi Pip si Sugar Glider meluncur di latar judul
    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 24
    pip_particles.lifetime = 0.6
    pip_particles.direction = Vector2(-1, 0.1)
    pip_particles.spread = 15.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 25.0
    pip_particles.initial_velocity_max = 55.0
    pip_particles.scale_amount_min = 1.5
    pip_particles.scale_amount_max = 3.0
    pip_particles.color = Color(0.1, 1.0, 1.0, 0.85)
    add_child(pip_particles)

    pip_sprite = AnimatedSprite2D.new()
    pip_sprite.sprite_frames = PixelArtLib.create_player_frames()
    pip_sprite.play("glide")
    pip_sprite.scale = Vector2(2.2, 2.2)
    add_child(pip_sprite)

    # Layout UI Tengah
    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 6)
    center.add_child(vbox)

    var badge := Label.new()
    badge.text = "— PIXEL SIDE-SCROLLER ADVENTURE —"
    badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    badge.add_theme_font_size_override("font_size", 8)
    badge.add_theme_color_override("font_color", Color(1.0, 0.35, 0.72))
    vbox.add_child(badge)

    title_lbl = Label.new()
    title_lbl.text = "GLIDER OF THE\nNEON CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 22)
    title_lbl.add_theme_color_override("font_color", Color(0.1, 0.98, 1.0))
    title_lbl.add_theme_color_override("font_shadow_color", Color(1.0, 0.15, 0.55, 0.9))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    vbox.add_child(title_lbl)

    var info := Label.new()
    info.text = "5 Chapters • 100 Levels • ★ %d / 300" % GameManager.get_total_stars()
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size", 9)
    info.add_theme_color_override("font_color", Color(1.0, 0.9, 0.3))
    vbox.add_child(info)

    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(0, 6)
    vbox.add_child(spacer)

    var start_btn := _create_menu_btn("▶  START GAME", Color(0.0, 0.95, 1.0), Color(0.06, 0.18, 0.30))
    start_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("start_pressed")
    )
    vbox.add_child(start_btn)

    var settings_btn := _create_menu_btn("⚙  SETTINGS", Color(1.0, 0.35, 0.72), Color(0.16, 0.08, 0.22))
    settings_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("settings_pressed")
    )
    vbox.add_child(settings_btn)

    var quit_btn := _create_menu_btn("✖  QUIT", Color(0.6, 0.65, 0.8), Color(0.08, 0.08, 0.14))
    quit_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("quit_pressed")
    )
    vbox.add_child(quit_btn)

func _create_menu_btn(label_text: String, border_col: Color, bg_col: Color) -> Button:
    var btn := Button.new()
    btn.text = label_text
    btn.custom_minimum_size = Vector2(156, 26)
    btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    btn.add_theme_font_size_override("font_size", 11)
    btn.add_theme_color_override("font_color", Color.WHITE)

    var normal := StyleBoxFlat.new()
    normal.bg_color = bg_col
    normal.border_color = border_col
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(5)

    var hover := normal.duplicate()
    hover.bg_color = bg_col.lightened(0.18)
    hover.border_color = Color.WHITE

    btn.add_theme_stylebox_override("normal", normal)
    btn.add_theme_stylebox_override("hover", hover)
    btn.add_theme_stylebox_override("pressed", hover)
    return btn

func _process(delta: float) -> void:
    t += delta
    bg_canvas.scroll = t
    bg_canvas.queue_redraw()

    var pip_pos := Vector2(88.0 + sin(t * 0.9) * 14.0, 128.0 + sin(t * 2.4) * 16.0)
    pip_sprite.position = pip_pos
    pip_sprite.rotation = cos(t * 2.4) * 0.12
    pip_particles.position = pip_pos + Vector2(-12.0, 2.0)