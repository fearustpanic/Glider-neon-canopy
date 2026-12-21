extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal start_pressed
signal customize_pressed
signal settings_pressed
signal quit_pressed

var t: float = 0.0
var bg_canvas: LobbyAnimatedBG
var pip_sprite: AnimatedSprite2D
var pip_particles: CPUParticles2D
var title_box: VBoxContainer
var start_btn: Button
var menu_buttons: Array[Button] = []

class LobbyAnimatedBG extends Node2D:
    var t: float = 0.0
    var stars: Array = []
    var clouds: Array = []
    var fireflies: Array = []
    var petals: Array = []
    var butterflies: Array = []

    func _ready() -> void:
        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(42):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 118.0), rng.randf_range(0.5, 2.2)))
        for i in range(7):
            clouds.append({"x": float(i) * 86.0, "y": rng.randf_range(22.0, 74.0), "w": rng.randf_range(34.0, 58.0), "spd": rng.randf_range(4.0, 9.0)})
        for i in range(20):
            fireflies.append({"x": rng.randf_range(10.0, 470.0), "y": rng.randf_range(95.0, 245.0), "ph": rng.randf_range(0.0, TAU), "r": rng.randf_range(10.0, 24.0)})
        for i in range(22):
            petals.append({"x": rng.randf_range(0.0, 480.0), "y": rng.randf_range(0.0, 270.0), "spd": rng.randf_range(14.0, 26.0), "ph": rng.randf_range(0.0, TAU)})
        var b_cols: Array = [Color(0.95, 0.72, 0.32), Color(0.92, 0.56, 0.76), Color(0.50, 0.88, 0.86), Color(0.76, 0.90, 0.48)]
        for i in range(5):
            butterflies.append({
                "x": rng.randf_range(30.0, 450.0),
                "y": rng.randf_range(70.0, 200.0),
                "spd": rng.randf_range(16.0, 28.0),
                "ph": rng.randf_range(0.0, TAU),
                "col": b_cols[i % b_cols.size()]
            })

    func _draw() -> void:
        # Langit senja adem (tidak silau)
        var top_col := Color(0.08, 0.14, 0.24)
        var mid_col := Color(0.14, 0.25, 0.34)
        var bot_col := Color(0.24, 0.38, 0.38)
        for i in range(14):
            var f: float = float(i) / 13.0
            var c: Color = top_col.lerp(mid_col, f * 2.0) if f < 0.5 else mid_col.lerp(bot_col, (f - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        # Bintang berkelip lembut
        for s in stars:
            var v: Vector3 = s
            var alpha: float = 0.25 + 0.55 * absf(sin(t * v.z + v.x))
            draw_rect(Rect2(v.x, v.y, 2.0, 2.0), Color(0.88, 0.95, 0.85, alpha))

        # Bulan senja hangat berdenyut pelan
        var pulse: float = sin(t * 1.4) * 2.5
        draw_circle(Vector2(388.0, 56.0), 34.0 + pulse, Color(0.92, 0.84, 0.62, 0.10))
        draw_circle(Vector2(388.0, 56.0), 22.0, Color(0.95, 0.90, 0.72, 0.24))
        draw_circle(Vector2(388.0, 56.0), 14.0, Color(0.96, 0.94, 0.82, 0.55))

        # Awan bergerak lembut
        var cloud_c := Color(0.32, 0.44, 0.50, 0.32)
        for cl in clouds:
            var cx: float = fposmod(float(cl["x"]) - t * float(cl["spd"]), 580.0) - 55.0
            var cy: float = float(cl["y"])
            var cw: float = float(cl["w"])
            draw_circle(Vector2(cx, cy), cw * 0.24, cloud_c)
            draw_circle(Vector2(cx + cw * 0.22, cy - 3.0), cw * 0.28, cloud_c)
            draw_circle(Vector2(cx + cw * 0.46, cy), cw * 0.22, cloud_c)

        # Pegunungan lapis belakang (parallax lambat)
        for i in range(10):
            var hx: float = fposmod(float(i) * 74.0 - t * 6.0, 660.0) - 80.0
            var r: float = 52.0 + float((i * 23) % 28)
            draw_circle(Vector2(hx, 232.0), r, Color(0.10, 0.21, 0.26))

        # Pepohonan Taman Botani & Sakura bergoyang tertiup angin
        for i in range(15):
            var tx: float = fposmod(float(i) * 48.0 - t * 14.0, 720.0) - 60.0
            var th: float = 48.0 + float((i * 19) % 34)
            var sway: float = sin(t * 1.8 + float(i) * 0.7) * 2.5
            draw_rect(Rect2(tx - 3.0, 270.0 - th, 6.0, th), Color(0.16, 0.12, 0.10))
            var leaf_col: Color = Color(0.66, 0.38, 0.50) if (i % 3 == 0) else Color(0.14, 0.34, 0.25)
            draw_circle(Vector2(tx + sway, 270.0 - th), 16.0, leaf_col)
            draw_circle(Vector2(tx + 9.0 + sway, 270.0 - th + 6.0), 11.0, leaf_col.lightened(0.10))

        # Kupu-kupu mengepakkan sayap
        for b in butterflies:
            var bx: float = fposmod(float(b["x"]) + t * float(b["spd"]), 520.0) - 20.0
            var by: float = float(b["y"]) + sin(t * 2.4 + float(b["ph"])) * 16.0
            var flap: float = 2.0 + absf(sin(t * 11.0 + float(b["ph"]))) * 3.0
            var bc: Color = b["col"]
            draw_rect(Rect2(bx - flap, by - 2.0, flap, 3.0), bc)
            draw_rect(Rect2(bx + 1.0, by - 2.0, flap, 3.0), bc)
            draw_rect(Rect2(bx, by - 1.0, 1.0, 3.0), Color(0.15, 0.12, 0.10))

        # Semak rumput & bunga kecil bergoyang di depan
        for i in range(18):
            var bx: float = fposmod(float(i) * 42.0 - t * 24.0, 720.0) - 60.0
            var bsway: float = sin(t * 2.5 + float(i)) * 1.5
            draw_circle(Vector2(bx, 267.0), 18.0, Color(0.08, 0.21, 0.16))
            draw_rect(Rect2(bx - 2.0 + bsway, 255.0, 3.0, 3.0), Color(0.92, 0.80, 0.42))

        # Kelopak sakura gugur perlahan
        for p in petals:
            var py: float = fposmod(float(p["y"]) + t * float(p["spd"]), 280.0) - 5.0
            var px: float = fposmod(float(p["x"]) - t * 14.0 + sin(t * 2.0 + float(p["ph"])) * 10.0, 490.0) - 5.0
            draw_rect(Rect2(px, py, 2.5, 2.0), Color(0.94, 0.66, 0.78, 0.65))

        # Kunang-kunang hangat berpendar lembut
        for f in fireflies:
            var fx: float = float(f["x"]) + cos(t * 0.9 + float(f["ph"])) * float(f["r"])
            var fy: float = float(f["y"]) + sin(t * 1.3 + float(f["ph"])) * (float(f["r"]) * 0.6)
            var fa: float = 0.25 + 0.55 * absf(sin(t * 2.6 + float(f["ph"])))
            draw_circle(Vector2(fx, fy), 4.0, Color(0.88, 0.96, 0.52, fa * 0.25))
            draw_rect(Rect2(fx - 1.0, fy - 1.0, 2.0, 2.0), Color(0.94, 0.98, 0.64, fa))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_canvas = LobbyAnimatedBG.new()
    add_child(bg_canvas)

    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 20
    pip_particles.lifetime = 0.65
    pip_particles.direction = Vector2(-1, 0.1)
    pip_particles.spread = 16.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 24.0
    pip_particles.initial_velocity_max = 50.0
    pip_particles.scale_amount_min = 1.5
    pip_particles.scale_amount_max = 2.6
    var glow_c: Color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.55, 0.90, 0.76))
    pip_particles.color = glow_c * Color(1, 1, 1, 0.78)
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

    title_box = VBoxContainer.new()
    title_box.alignment = BoxContainer.ALIGNMENT_CENTER
    title_box.add_theme_constant_override("separation", 2)
    vbox.add_child(title_box)

    var badge := Label.new()
    badge.text = "✦ PETUALANGAN SUGAR GLIDER 5 ALAM ✦"
    badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    badge.add_theme_font_size_override("font_size", 8)
    badge.add_theme_color_override("font_color", Color(0.94, 0.76, 0.82))
    title_box.add_child(badge)

    var title_lbl := Label.new()
    title_lbl.text = "GLIDER OF THE\nWILD CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 21)
    title_lbl.add_theme_color_override("font_color", Color(0.84, 0.96, 0.86))
    title_lbl.add_theme_color_override("font_shadow_color", Color(0.06, 0.14, 0.12, 0.95))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    title_box.add_child(title_lbl)

    var info := Label.new()
    info.text = "5 Alam & Musim • 100 Level • ★ %d / 300" % GameManager.get_total_stars()
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size", 9)
    info.add_theme_color_override("font_color", Color(0.94, 0.84, 0.44))
    title_box.add_child(info)

    var spacer := Control.new()
    spacer.custom_minimum_size = Vector2(0, 5)
    vbox.add_child(spacer)

    start_btn = _create_menu_btn("▶  START GAME", Color(0.42, 0.82, 0.58), Color(0.14, 0.34, 0.25))
    start_btn.pressed.connect(_on_start)
    vbox.add_child(start_btn)

    var custom_btn := _create_menu_btn("🎨  WARNAI PIP", Color(0.88, 0.72, 0.36), Color(0.28, 0.22, 0.13))
    custom_btn.pressed.connect(_on_customize)
    vbox.add_child(custom_btn)

    var settings_btn := _create_menu_btn("⚙  SETTINGS", Color(0.76, 0.52, 0.66), Color(0.25, 0.16, 0.24))
    settings_btn.pressed.connect(_on_settings)
    vbox.add_child(settings_btn)

    var quit_btn := _create_menu_btn("✖  QUIT", Color(0.52, 0.62, 0.70), Color(0.13, 0.17, 0.22))
    quit_btn.pressed.connect(_on_quit)
    vbox.add_child(quit_btn)

    menu_buttons = [start_btn, custom_btn, settings_btn, quit_btn]
    _animate_entrance()

func _animate_entrance() -> void:
    for i in range(menu_buttons.size()):
        var btn: Button = menu_buttons[i]
        btn.modulate.a = 0.0
        btn.pivot_offset = btn.custom_minimum_size * 0.5
        btn.scale = Vector2(0.85, 0.85)
        var tw := create_tween()
        tw.tween_interval(0.08 * float(i))
        tw.set_parallel(true)
        tw.tween_property(btn, "modulate:a", 1.0, 0.28)
        tw.tween_property(btn, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _create_menu_btn(label_text: String, border_col: Color, bg_col: Color) -> Button:
    var btn := Button.new()
    btn.text = label_text
    btn.custom_minimum_size = Vector2(166, 25)
    btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
    btn.pivot_offset = Vector2(83, 12.5)
    btn.add_theme_font_size_override("font_size", 10)
    btn.add_theme_color_override("font_color", Color(0.95, 0.97, 0.94))
    btn.add_theme_color_override("font_hover_color", Color.WHITE)

    var normal := StyleBoxFlat.new()
    normal.bg_color = bg_col
    normal.border_color = border_col
    normal.set_border_width_all(2)
    normal.set_corner_radius_all(6)

    var hover := normal.duplicate()
    hover.bg_color = bg_col.lightened(0.14)
    hover.border_color = Color(0.95, 0.96, 0.88)

    btn.add_theme_stylebox_override("normal", normal)
    btn.add_theme_stylebox_override("hover", hover)
    btn.add_theme_stylebox_override("pressed", hover)
    btn.mouse_entered.connect(_on_btn_hover.bind(btn, true))
    btn.mouse_exited.connect(_on_btn_hover.bind(btn, false))
    return btn

func _on_btn_hover(btn: Button, entered: bool) -> void:
    var tw := create_tween()
    var target: Vector2 = Vector2(1.06, 1.06) if entered else Vector2.ONE
    tw.tween_property(btn, "scale", target, 0.12)

func _on_start() -> void:
    AudioManager.play_sfx("click")
    emit_signal("start_pressed")

func _on_customize() -> void:
    AudioManager.play_sfx("click")
    emit_signal("customize_pressed")

func _on_settings() -> void:
    AudioManager.play_sfx("click")
    emit_signal("settings_pressed")

func _on_quit() -> void:
    AudioManager.play_sfx("click")
    emit_signal("quit_pressed")

func _process(delta: float) -> void:
    t += delta
    bg_canvas.t = t
    bg_canvas.queue_redraw()

    # Pip terbang meluncur halus menyapu kiri lobby
    var px: float = 76.0 + sin(t * 0.95) * 20.0
    var py: float = 126.0 + sin(t * 2.1) * 18.0
    var vy: float = cos(t * 2.1)
    pip_sprite.position = Vector2(px, py)
    pip_sprite.rotation = vy * 0.14
    pip_particles.position = Vector2(px - 14.0, py + 2.0)

    # Judul mengambang pelan & tombol START berdenyut lembut
    if title_box:
        title_box.position.y = sin(t * 1.9) * 2.2
    if start_btn and t > 0.6 and not start_btn.is_hovered():
        var s: float = 1.0 + sin(t * 3.2) * 0.025
        start_btn.scale = Vector2(s, s)