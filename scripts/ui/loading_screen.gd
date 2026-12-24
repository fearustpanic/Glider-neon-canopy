extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal loading_finished

var progress_val: float = 0.0
var t: float = 0.0
var finishing: bool = false

var bg_layer: LoadingTreesBG
var fg_layer: LoadingTreesFG
var logo_box: VBoxContainer
var pip_runner: AnimatedSprite2D
var pip_particles: CPUParticles2D
var bar_fill: ColorRect
var bar_bg_pos: Vector2 = Vector2(115, 224)
var bar_width: float = 250.0
var status_lbl: Label
var pct_lbl: Label
var fade_rect: ColorRect
var flying_insects: Array = []

const STATUS_STEPS := [
    "Menyiapkan 5 Alam & Musim...",
    "Menumbuhkan Hutan 2 Lantai...",
    "Memanggil Serangga & Penjaga Alam...",
    "MOMO Sedang Terbang Menuju Lobby...",
    "Siap Bermain!"
]

class LoadingTreesBG extends Node2D:
    var t: float = 0.0
    var stars: Array = []
    var trees_far: Array = []
    var trees_mid: Array = []
    var tex_oak: ImageTexture
    var tex_tall: ImageTexture
    var tex_aut: ImageTexture
    var tex_pine: ImageTexture

    func _ready() -> void:
        tex_oak = PixelArtLib.create_tree_texture("oak", Color(0.24, 0.56, 0.34), Color(0.46, 0.78, 0.44), Color(0.13, 0.34, 0.24), Color(0.44, 0.28, 0.18))
        tex_tall = PixelArtLib.create_tree_texture("tall_canopy", Color(0.20, 0.48, 0.36), Color(0.38, 0.68, 0.48), Color(0.11, 0.28, 0.24), Color(0.40, 0.26, 0.17))
        tex_aut = PixelArtLib.create_tree_texture("autumn", Color(0.76, 0.42, 0.24), Color(0.92, 0.66, 0.32), Color(0.46, 0.22, 0.18), Color(0.42, 0.26, 0.18))
        tex_pine = PixelArtLib.create_tree_texture("pine", Color(0.18, 0.46, 0.36), Color(0.36, 0.68, 0.50), Color(0.10, 0.26, 0.24), Color(0.38, 0.24, 0.18))

        var rng := RandomNumberGenerator.new()
        rng.seed = 909
        for i in range(36):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 120.0), rng.randf_range(1.0, 2.5)))
        for i in range(12):
            trees_far.append({"x": float(i) * 52.0, "y": rng.randf_range(122.0, 154.0), "sc": rng.randf_range(1.45, 1.85), "k": i % 4})
        for i in range(9):
            trees_mid.append({"x": float(i) * 74.0, "y": rng.randf_range(136.0, 168.0), "sc": rng.randf_range(2.0, 2.5), "k": (i + 1) % 4})

    func _get_tex(k: int) -> ImageTexture:
        if k == 0:
            return tex_oak
        elif k == 1:
            return tex_tall
        elif k == 2:
            return tex_aut
        return tex_pine

    func _draw() -> void:
        var top_col := Color(0.08, 0.14, 0.24)
        var mid_col := Color(0.14, 0.25, 0.34)
        var bot_col := Color(0.22, 0.36, 0.36)
        for i in range(14):
            var f: float = float(i) / 13.0
            var c: Color = top_col.lerp(mid_col, f * 2.0) if f < 0.5 else mid_col.lerp(bot_col, (f - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        for s in stars:
            var v: Vector3 = s
            var a: float = 0.22 + 0.52 * absf(sin(t * v.z + v.x))
            draw_rect(Rect2(v.x, v.y, 2.0, 2.0), Color(0.90, 0.96, 0.86, a))

        draw_circle(Vector2(388.0, 52.0), 26.0, Color(0.94, 0.88, 0.68, 0.16))
        draw_circle(Vector2(388.0, 52.0), 15.0, Color(0.96, 0.94, 0.82, 0.48))

        # Bukit jauh
        for i in range(9):
            var hx: float = fposmod(float(i) * 72.0 - t * 18.0, 650.0) - 70.0
            draw_circle(Vector2(hx, 240.0), 54.0, Color(0.10, 0.20, 0.24))

        # Pohon pixel art lapis belakang (scroll lambat di belakang MOMO)
        for tr in trees_far:
            var px: float = fposmod(float(tr["x"]) - t * 44.0, 620.0) - 80.0
            var sc: float = float(tr["sc"])
            var tex: ImageTexture = _get_tex(int(tr["k"]))
            draw_texture_rect(tex, Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.76, 0.84, 0.86, 0.92))

        # Pohon pixel art lapis tengah (di belakang MOMO)
        for tr in trees_mid:
            var px: float = fposmod(float(tr["x"]) - t * 88.0, 660.0) - 100.0
            var sc: float = float(tr["sc"])
            var tex: ImageTexture = _get_tex(int(tr["k"]))
            draw_texture_rect(tex, Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.92, 0.96, 0.94, 1.0))

class LoadingTreesFG extends Node2D:
    var t: float = 0.0
    var trees_front: Array = []
    var tex_oak: ImageTexture
    var tex_pine: ImageTexture

    func _ready() -> void:
        tex_oak = PixelArtLib.create_tree_texture("oak", Color(0.18, 0.44, 0.28), Color(0.34, 0.62, 0.36), Color(0.09, 0.24, 0.18), Color(0.32, 0.20, 0.14))
        tex_pine = PixelArtLib.create_tree_texture("pine", Color(0.15, 0.38, 0.30), Color(0.28, 0.56, 0.40), Color(0.08, 0.20, 0.18), Color(0.30, 0.18, 0.14))
        for i in range(4):
            trees_front.append({"x": float(i) * 195.0 + 120.0, "y": 146.0 if (i % 2 == 0) else 156.0, "sc": 2.9, "k": i % 2})

    func _draw() -> void:
        # Pohon depan melintas cepat DI DEPAN MOMO -> efek MOMO terbang di antara pepohonan!
        for tr in trees_front:
            var px: float = fposmod(float(tr["x"]) - t * 155.0, 780.0) - 130.0
            var sc: float = float(tr["sc"])
            var tex: ImageTexture = tex_oak if int(tr["k"]) == 0 else tex_pine
            draw_texture_rect(tex, Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.82, 0.88, 0.86, 0.92))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    bg_layer = LoadingTreesBG.new()
    add_child(bg_layer)

    # Serangga pixel art asli ikut terbang di antara pohon (Lebah, Kumbang, Kupu-kupu)
    _spawn_insect("bee", Vector2(120, 118), 52.0, 0.0)
    _spawn_insect("butterfly", Vector2(310, 146), 44.0, 1.5)
    _spawn_insect("beetle", Vector2(420, 132), 60.0, 3.0)

    # Partikel & MOMO terbang meluncur di tengah pepohonan
    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 20
    pip_particles.lifetime = 0.5
    pip_particles.direction = Vector2(-1, 0.1)
    pip_particles.spread = 16.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 32.0
    pip_particles.initial_velocity_max = 65.0
    pip_particles.scale_amount_min = 1.6
    pip_particles.scale_amount_max = 2.6
    var glow_c: Color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.55, 0.90, 0.76))
    pip_particles.color = glow_c * Color(1, 1, 1, 0.85)
    add_child(pip_particles)

    pip_runner = AnimatedSprite2D.new()
    pip_runner.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_runner.play("glide")
    pip_runner.scale = Vector2(2.3, 2.3)
    pip_runner.position = Vector2(170, 145)
    add_child(pip_runner)

    # Pohon depan melintas di depan MOMO
    fg_layer = LoadingTreesFG.new()
    add_child(fg_layer)

    # Logo judul di bagian atas
    logo_box = VBoxContainer.new()
    logo_box.position = Vector2(60, 18)
    logo_box.size = Vector2(360, 74)
    logo_box.alignment = BoxContainer.ALIGNMENT_CENTER
    logo_box.add_theme_constant_override("separation", 2)
    add_child(logo_box)

    var title_lbl := Label.new()
    title_lbl.text = "GLIDER OF THE WILD CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 17)
    title_lbl.add_theme_color_override("font_color", Color(0.86, 0.97, 0.88))
    title_lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.12, 0.10, 0.95))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    logo_box.add_child(title_lbl)

    var sub := Label.new()
    sub.text = "✦ TERBANG MENUJU PETUALANGAN 5 ALAM ✦"
    sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    sub.add_theme_font_size_override("font_size", 8)
    sub.add_theme_color_override("font_color", Color(0.95, 0.85, 0.46))
    logo_box.add_child(sub)

    # Loading Bar di bawah (di atas foreground pohon agar selalu terbaca)
    var bar_panel := PanelContainer.new()
    bar_panel.position = Vector2(104, 214)
    bar_panel.size = Vector2(272, 46)
    var bpst := StyleBoxFlat.new()
    bpst.bg_color = Color(0.09, 0.14, 0.16, 0.88)
    bpst.border_color = Color(0.38, 0.72, 0.52)
    bpst.set_border_width_all(2)
    bpst.set_corner_radius_all(6)
    bar_panel.add_theme_stylebox_override("panel", bpst)
    add_child(bar_panel)

    var bar_track := ColorRect.new()
    bar_track.position = bar_bg_pos
    bar_track.size = Vector2(bar_width, 10.0)
    bar_track.color = Color(0.14, 0.22, 0.22)
    add_child(bar_track)

    bar_fill = ColorRect.new()
    bar_fill.position = bar_bg_pos
    bar_fill.size = Vector2(2.0, 10.0)
    bar_fill.color = Color(0.36, 0.84, 0.54)
    add_child(bar_fill)

    status_lbl = Label.new()
    status_lbl.position = Vector2(114, 238)
    status_lbl.size = Vector2(204, 14)
    status_lbl.add_theme_font_size_override("font_size", 8)
    status_lbl.add_theme_color_override("font_color", Color(0.86, 0.94, 0.88))
    add_child(status_lbl)

    pct_lbl = Label.new()
    pct_lbl.position = Vector2(318, 238)
    pct_lbl.size = Vector2(46, 14)
    pct_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    pct_lbl.add_theme_font_size_override("font_size", 8)
    pct_lbl.add_theme_color_override("font_color", Color(0.95, 0.85, 0.46))
    add_child(pct_lbl)

    fade_rect = ColorRect.new()
    fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    fade_rect.color = Color(0.05, 0.09, 0.14, 0.0)
    fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    add_child(fade_rect)

func _spawn_insect(kind: String, start_pos: Vector2, spd: float, ph: float) -> void:
    var node: Node2D
    if kind == "butterfly":
        var bf := AnimatedSprite2D.new()
        bf.sprite_frames = PixelArtLib.create_butterfly_frames(Color(0.95, 0.64, 0.78), Color(1.0, 0.90, 0.45))
        bf.play("fly")
        bf.scale = Vector2(1.2, 1.2)
        node = bf
    elif kind == "bee":
        var sp := Sprite2D.new()
        sp.texture = PixelArtLib.create_enemy_texture("c1_bee")
        sp.flip_h = true
        sp.scale = Vector2(0.95, 0.95)
        node = sp
    else:
        var sp2 := Sprite2D.new()
        sp2.texture = PixelArtLib.create_enemy_texture("c1_beetle")
        sp2.scale = Vector2(1.0, 1.0)
        node = sp2
    node.position = start_pos
    add_child(node)
    flying_insects.append({"node": node, "base_y": start_pos.y, "spd": spd, "ph": ph})

func _process(delta: float) -> void:
    t += delta
    bg_layer.t = t
    bg_layer.queue_redraw()
    fg_layer.t = t
    fg_layer.queue_redraw()

    logo_box.position.y = 18.0 + sin(t * 2.2) * 2.5

    for ins in flying_insects:
        var n: Node2D = ins["node"]
        n.position.x = fposmod(n.position.x - float(ins["spd"]) * delta, 540.0) - 30.0
        n.position.y = float(ins["base_y"]) + sin(t * 3.8 + float(ins["ph"])) * 10.0

    if not finishing:
        progress_val = minf(1.0, progress_val + delta * 0.38)
        bar_fill.size.x = maxf(4.0, bar_width * progress_val)

        var pip_x: float = 110.0 + progress_val * 210.0
        var pip_y: float = 140.0 + sin(t * 4.2) * 16.0
        pip_runner.position = Vector2(pip_x, pip_y)
        pip_runner.rotation = cos(t * 4.2) * 0.14
        pip_particles.position = Vector2(pip_x - 14.0, pip_y + 2.0)

        var step_idx: int = mini(STATUS_STEPS.size() - 1, int(progress_val * float(STATUS_STEPS.size())))
        status_lbl.text = str(STATUS_STEPS[step_idx])
        pct_lbl.text = "%d%%" % int(round(progress_val * 100.0))

        if progress_val >= 1.0:
            finishing = true
            AudioManager.play_sfx("chip")
            var tw := create_tween()
            tw.tween_property(fade_rect, "color:a", 1.0, 0.32)
            tw.tween_callback(_emit_done)

func _emit_done() -> void:
    emit_signal("loading_finished")