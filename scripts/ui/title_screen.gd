extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal start_pressed
signal customize_pressed
signal settings_pressed
signal quit_pressed

var t: float = 0.0
var bg_canvas: TitleNatureBG
var pip_sprite: AnimatedSprite2D
var pip_particles: CPUParticles2D

class TitleNatureBG extends Node2D:
    var scroll: float = 0.0
    var stars: Array = []

    func _ready() -> void:
        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(38):
            stars.append(Vector3(rng.randf_range(0, 480), rng.randf_range(6, 115), rng.randf_range(0.4, 1.0)))

    func _draw() -> void:
        var top_col := Color(0.07, 0.16, 0.30)
        var bot_col := Color(0.20, 0.42, 0.44)
        for i in range(12):
            draw_rect(Rect2(0, i * 24, 480, 25), top_col.lerp(bot_col, float(i) / 11.0))

        # Bintang & kunang-kunang langit senja
        for s in stars:
            var v: Vector3 = s
            var alpha: float = 0.35 + 0.55 * absf(sin(scroll * 1.4 + v.x))
            draw_rect(Rect2(v.x, v.y, 2, 2), Color(0.85, 1.0, 0.78, alpha))

        # Bulan lembut di atas taman
        draw_circle(Vector2(382, 58), 32, Color(1.0, 0.78, 0.88, 0.18))
        draw_circle(Vector2(382, 58), 20, Color(0.95, 1.0, 0.85, 0.42))

        # Pegunungan jauh (parallax lambat)
        for i in range(10):
            var hx: float = fposmod(i * 74.0 - scroll * 10.0, 660.0) - 80.0
            var r: float = 52.0 + float((i * 23) % 28)
            draw_circle(Vector2(hx, 232.0), r, Color(0.10, 0.24, 0.30))

        # Pepohonan Taman Botani & Bunga Sakura (parallax sedang)
        for i in range(16):
            var tx: float = fposmod(i * 46.0 - scroll * 24.0, 720.0) - 60.0
            var th: float = 48.0 + float((i * 19) % 34)
            draw_rect(Rect2(tx - 3, 270.0 - th, 6, th), Color(0.18, 0.12, 0.09))
            var leaf_col: Color = Color(0.92, 0.56, 0.74) if (i % 3 == 0) else Color(0.14, 0.40, 0.28)
            draw_circle(Vector2(tx, 270.0 - th), 16.0, leaf_col)
            draw_circle(Vector2(tx + 9, 270.0 - th + 6), 11.0, leaf_col.lightened(0.12))

        # Semak rumput & bunga di bagian depan (parallax cepat)
        for i in range(18):
            var bx: float = fposmod(i * 42.0 - scroll * 42.0, 720.0) - 60.0
            draw_circle(Vector2(bx, 266.0), 18.0, Color(0.08, 0.24, 0.16))
            draw_rect(Rect2(bx - 2, 254.0, 3, 3), Color(1.0, 0.88, 0.38))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_canvas = TitleNatureBG.new()
    add_child(bg_canvas)

    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 22
    pip_particles.lifetime = 0.6
    pip_particles.direction = Vector2(-1, 0.1)
    pip_particles.spread = 15.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 25.0
    pip_particles.initial_velocity_max = 52.0
    pip_particles.scale_amount_min = 1.5
    pip_particles.scale_amount_max = 2.8
    pip_particles.color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.55, 0.98, 0.72))
    add_child(pip_particles)

    pip_sprite = AnimatedSprite2D.new()
    pip_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_sprite.play("glide")
    pip_sprite.scale = Vector2(2.3, 2.3)
    add_child(pip_sprite)

    var center := CenterContainer.new()
    center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(center)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 5)
    center.add_child(vbox)

    var badge := Label.new()
    badge.text = "— PETUALANGAN SUGAR GLIDER 5 ALAM —"
    badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    badge.add_theme_font_size_override("font_size", 8)
    badge.add_theme_color_override("font_color", Color(1.0, 0.76, 0.86))
    vbox.add_child(badge)

    var title_lbl := Label.new()
    title_lbl.text = "GLIDER OF THE\nWILD CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 21)
    title_lbl.add_theme_color_override("font_color", Color(0.68, 1.0, 0.78))
    title_lbl.add_theme_color_override("font_shadow_color", Color(0.08, 0.22, 0.16, 0.95))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    vbox.add_child(title_lbl)

    var info := Label.new()
    info.text = "5 Alam & Musim • 100 Level • ★ %d / 300" % GameManager.get_total_stars()
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size", 9)
    info.add_theme_color_override("font_color", Color(1.0, 0.92, 0.42))
    vbox.add_child(info)

    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(0, 4)
    vbox.add_child(spacer)

    var start_btn := _create_menu_btn("▶  START GAME", Color(0.48, 0.98, 0.65), Color(0.08, 0.28, 0.22))
    start_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("start_pressed")
    )
    vbox.add_child(start_btn)

    var custom_btn := _create_menu_btn("🎨  CUSTOMIZE PIP", Color(1.0, 0.85, 0.40), Color(0.24, 0.20, 0.10))
    custom_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("customize_pressed")
    )
    vbox.add_child(custom_btn)

    var settings_btn := _create_menu_btn("⚙  SETTINGS", Color(1.0, 0.62, 0.78), Color(0.22, 0.12, 0.22))
    settings_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("settings_pressed")
    )
    vbox.add_child(settings_btn)

    var quit_btn := _create_menu_btn("✖  QUIT", Color(0.7, 0.78, 0.85), Color(0.08, 0.12, 0.18))
    quit_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("quit_pressed")
    )
    vbox.add_child(quit_btn)

func _create_menu_btn(label_text: String, border_col: Color, bg_col: Color) -> Button:
    var btn := Button.new()
    btn.text = label_text
    btn.custom_minimum_size = Vector2(162, 24)
    btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    btn.add_theme_font_size_override("font_size", 10)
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

    var pip_pos := Vector2(78.0 + sin(t * 0.9) * 14.0, 128.0 + sin(t * 2.4) * 14.0)
    pip_sprite.position = pip_pos
    pip_sprite.rotation = cos(t * 2.4) * 0.11
    pip_particles.position = pip_pos + Vector2(-14.0, 2.0)