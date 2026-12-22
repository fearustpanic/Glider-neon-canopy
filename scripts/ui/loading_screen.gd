extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal loading_finished

var progress_val: float = 0.0
var t: float = 0.0
var finishing: bool = false

var bg_canvas: LoadingSceneBG
var logo_box: VBoxContainer
var pip_runner: AnimatedSprite2D
var pip_particles: CPUParticles2D
var bar_fill: ColorRect
var bar_bg_pos: Vector2 = Vector2(115, 198)
var bar_width: float = 250.0
var pct_lbl: Label
var status_lbl: Label
var fade_rect: ColorRect

const STATUS_STEPS := [
    "Menyiapkan 5 Alam & Musim...",
    "Menumbuhkan Kanopi 2 Lantai...",
    "Menyalakan Lentera & Sungai...",
    "Memanggil Pip si Sugar Glider...",
    "Siap Terbang!"
]

class LoadingSceneBG extends Node2D:
    var t: float = 0.0
    var stars: Array = []
    var fireflies: Array = []

    func _ready() -> void:
        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(40):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 150.0), rng.randf_range(0.8, 2.4)))
        for i in range(18):
            fireflies.append({"x": rng.randf_range(20.0, 460.0), "y": rng.randf_range(70.0, 240.0), "ph": rng.randf_range(0.0, TAU), "r": rng.randf_range(8.0, 20.0)})

    func _draw() -> void:
        var top_col := Color(0.07, 0.13, 0.22)
        var mid_col := Color(0.12, 0.22, 0.30)
        var bot_col := Color(0.18, 0.32, 0.32)
        for i in range(14):
            var f: float = float(i) / 13.0
            var c: Color = top_col.lerp(mid_col, f * 2.0) if f < 0.5 else mid_col.lerp(bot_col, (f - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        # Bintang berkelip
        for s in stars:
            var v: Vector3 = s
            var alpha: float = 0.22 + 0.55 * absf(sin(t * v.z + v.x))
            draw_rect(Rect2(v.x, v.y, 2.0, 2.0), Color(0.88, 0.96, 0.86, alpha))

        # Bulan senja (selaras dengan Lobby)
        var pulse: float = sin(t * 2.0) * 3.0
        draw_circle(Vector2(388.0, 56.0), 32.0 + pulse, Color(0.92, 0.84, 0.62, 0.10))
        draw_circle(Vector2(388.0, 56.0), 20.0, Color(0.95, 0.90, 0.72, 0.24))
        draw_circle(Vector2(388.0, 56.0), 13.0, Color(0.96, 0.94, 0.82, 0.52))

        # Siluet bukit & pepohonan kanopi di bagian bawah
        for i in range(9):
            var hx: float = float(i) * 70.0 - 15.0
            var r: float = 46.0 + float((i * 17) % 24)
            draw_circle(Vector2(hx, 248.0), r, Color(0.09, 0.20, 0.24))

        for i in range(14):
            var tx: float = float(i) * 38.0 + 10.0
            var th: float = 28.0 + float((i * 23) % 24)
            var sway: float = sin(t * 2.0 + float(i)) * 1.8
            draw_rect(Rect2(tx - 2.0, 270.0 - th, 4.0, th), Color(0.14, 0.11, 0.10))
            var lc: Color = Color(0.58, 0.34, 0.45) if (i % 4 == 0) else Color(0.13, 0.31, 0.23)
            draw_circle(Vector2(tx + sway, 270.0 - th), 12.0, lc)

        # Kunang-kunang hangat
        for f in fireflies:
            var fx: float = float(f["x"]) + cos(t * 1.1 + float(f["ph"])) * float(f["r"])
            var fy: float = float(f["y"]) + sin(t * 1.5 + float(f["ph"])) * (float(f["r"]) * 0.5)
            var fa: float = 0.25 + 0.55 * absf(sin(t * 3.0 + float(f["ph"])))
            draw_circle(Vector2(fx, fy), 4.0, Color(0.86, 0.96, 0.54, fa * 0.25))
            draw_rect(Rect2(fx - 1.0, fy - 1.0, 2.0, 2.0), Color(0.94, 0.98, 0.66, fa))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

    bg_canvas = LoadingSceneBG.new()
    add_child(bg_canvas)

    # Logo Animasi sesuai Lobby
    logo_box = VBoxContainer.new()
    logo_box.position = Vector2(60, 44)
    logo_box.size = Vector2(360, 96)
    logo_box.alignment = BoxContainer.ALIGNMENT_CENTER
    logo_box.add_theme_constant_override("separation", 3)
    add_child(logo_box)

    var badge := Label.new()
    badge.text = "✦ PETUALANGAN SUGAR GLIDER 5 ALAM ✦"
    badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    badge.add_theme_font_size_override("font_size", 8)
    badge.add_theme_color_override("font_color", Color(0.94, 0.76, 0.82))
    logo_box.add_child(badge)

    var title_lbl := Label.new()
    title_lbl.text = "GLIDER OF THE\nWILD CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 22)
    title_lbl.add_theme_color_override("font_color", Color(0.84, 0.96, 0.86))
    title_lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.14, 0.12, 0.95))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    logo_box.add_child(title_lbl)

    var sub := Label.new()
    sub.text = "MEMUAT DUNIA ALAM..."
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 8)
    sub.add_theme_color_override("font_color", Color(0.94, 0.84, 0.44))
    logo_box.add_child(sub)

    # Bingkai Loading Bar bergaya Kayu & Lumut
    var frame := PanelContainer.new()
    frame.position = bar_bg_pos - Vector2(4, 4)
    frame.size = Vector2(bar_width + 8.0, 20.0)
    var fst := StyleBoxFlat.new()
    fst.bg_color = Color(0.11, 0.18, 0.17)
    fst.border_color = Color(0.42, 0.76, 0.54)
    fst.set_border_width_all(2)
    fst.set_corner_radius_all(5)
    frame.add_theme_stylebox_override("panel", fst)
    add_child(frame)

    bar_fill = ColorRect.new()
    bar_fill.position = bar_bg_pos
    bar_fill.size = Vector2(2.0, 12.0)
    bar_fill.color = Color(0.36, 0.84, 0.54)
    add_child(bar_fill)

    # Partikel & Animasi Pip meluncur di atas Loading Bar
    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 18
    pip_particles.lifetime = 0.5
    pip_particles.direction = Vector2(-1, 0.15)
    pip_particles.spread = 18.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 20.0
    pip_particles.initial_velocity_max = 45.0
    pip_particles.scale_amount_min = 1.5
    pip_particles.scale_amount_max = 2.6
    var glow_c: Color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.55, 0.90, 0.76))
    pip_particles.color = glow_c * Color(1, 1, 1, 0.85)
    add_child(pip_particles)

    pip_runner = AnimatedSprite2D.new()
    pip_runner.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_runner.play("glide")
    pip_runner.scale = Vector2(1.85, 1.85)
    pip_runner.position = Vector2(bar_bg_pos.x, bar_bg_pos.y - 18.0)
    add_child(pip_runner)

    status_lbl = Label.new()
    status_lbl.position = Vector2(60, 218)
    status_lbl.size = Vector2(360, 16)
    status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    status_lbl.add_theme_font_size_override("font_size", 9)
    status_lbl.add_theme_color_override("font_color", Color(0.84, 0.94, 0.88))
    add_child(status_lbl)

    pct_lbl = Label.new()
    pct_lbl.position = Vector2(60, 234)
    pct_lbl.size = Vector2(360, 14)
    pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    pct_lbl.add_theme_font_size_override("font_size", 8)
    pct_lbl.add_theme_color_override("font_color", Color(0.94, 0.84, 0.46))
    add_child(pct_lbl)

    fade_rect = ColorRect.new()
    fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    fade_rect.color = Color(0.05, 0.09, 0.14, 0.0)
    fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade_rect)

    # Pre-warm BGM menu saat loading berjalan
    AudioManager.play_bgm("menu")

func _process(delta: float) -> void:
    t += delta
    bg_canvas.t = t
    bg_canvas.queue_redraw()

    logo_box.position.y = 44.0 + sin(t * 2.2) * 3.0

    if not finishing:
        # Progres halus selama ~2.3 detik
        var speed_rate: float = 0.42 if progress_val < 0.72 else 0.52
        progress_val = minf(1.0, progress_val + delta * speed_rate)
        bar_fill.size.x = maxf(4.0, bar_width * progress_val)

        var pip_x: float = bar_bg_pos.x + bar_width * progress_val
        var pip_y: float = bar_bg_pos.y - 18.0 + sin(t * 6.0) * 3.5
        pip_runner.position = Vector2(pip_x, pip_y)
        pip_runner.rotation = cos(t * 6.0) * 0.10
        pip_particles.position = Vector2(pip_x - 10.0, pip_y + 2.0)

        var step_idx: int = mini(STATUS_STEPS.size() - 1, int(progress_val * float(STATUS_STEPS.size())))
        status_lbl.text = str(STATUS_STEPS[step_idx])
        pct_lbl.text = "%d%%" % int(round(progress_val * 100.0))

        if progress_val >= 1.0:
            finishing = true
            pip_runner.play("victory")
            AudioManager.play_sfx("chip")
            var tw := create_tween()
            tw.tween_interval(0.28)
            tw.tween_property(fade_rect, "color:a", 1.0, 0.30)
            tw.tween_callback(_emit_done)

func _emit_done() -> void:
    emit_signal("loading_finished")