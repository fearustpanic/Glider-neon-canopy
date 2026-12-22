extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal start_pressed
signal customize_pressed
signal settings_pressed
signal quit_pressed

var t: float = 0.0
var scene_state: String = "idle" # idle -> crash_approach -> crashed -> done
var shake_strength: float = 0.0

var stage_root: Node2D
var bg_canvas: LobbyForestBG
var pip_sprite: AnimatedSprite2D
var pip_particles: CPUParticles2D
var crash_tree: Sprite2D
var bonk_particles: CPUParticles2D
var hurt_bubble: Label
var ui_holder: CenterContainer
var title_box: VBoxContainer
var start_btn: Button
var menu_buttons: Array[Button] = []
var lobby_insects: Array = []

var spotlight_rect: ColorRect
var spotlight_mat: ShaderMaterial

class LobbyForestBG extends Node2D:
    var t: float = 0.0
    var scroll_mult: float = 1.0
    var scroll_x: float = 0.0
    var stars: Array = []
    var clouds: Array = []
    var trees_far: Array = []
    var trees_near: Array = []
    var tex_oak: ImageTexture
    var tex_sakura: ImageTexture
    var tex_tall: ImageTexture
    var tex_aut: ImageTexture
    var tex_pine: ImageTexture
    var tex_bush: ImageTexture

    func _ready() -> void:
        tex_oak = PixelArtLib.create_tree_texture("oak", Color(0.24, 0.56, 0.34), Color(0.46, 0.78, 0.44), Color(0.13, 0.34, 0.24), Color(0.42, 0.28, 0.18))
        tex_sakura = PixelArtLib.create_tree_texture("oak", Color(0.76, 0.46, 0.58), Color(0.92, 0.68, 0.78), Color(0.48, 0.24, 0.36), Color(0.40, 0.25, 0.20))
        tex_tall = PixelArtLib.create_tree_texture("tall_canopy", Color(0.20, 0.50, 0.36), Color(0.38, 0.70, 0.48), Color(0.11, 0.30, 0.24), Color(0.38, 0.24, 0.16))
        tex_aut = PixelArtLib.create_tree_texture("autumn", Color(0.76, 0.44, 0.24), Color(0.92, 0.68, 0.34), Color(0.46, 0.24, 0.18), Color(0.40, 0.25, 0.16))
        tex_pine = PixelArtLib.create_tree_texture("pine", Color(0.18, 0.46, 0.36), Color(0.34, 0.66, 0.48), Color(0.10, 0.26, 0.24), Color(0.36, 0.24, 0.18))
        tex_bush = PixelArtLib.create_bush_texture(Color(0.22, 0.52, 0.34), Color(0.92, 0.80, 0.42))

        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(38):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 114.0), rng.randf_range(0.6, 2.2)))
        for i in range(7):
            clouds.append({"x": float(i) * 86.0, "y": rng.randf_range(20.0, 70.0), "w": rng.randf_range(34.0, 56.0), "spd": rng.randf_range(4.0, 8.0)})
        for i in range(11):
            trees_far.append({"x": float(i) * 56.0, "y": rng.randf_range(138.0, 166.0), "sc": rng.randf_range(1.4, 1.75), "k": i % 5})
        for i in range(8):
            trees_near.append({"x": float(i) * 80.0 + 18.0, "y": rng.randf_range(164.0, 184.0), "sc": rng.randf_range(1.9, 2.35), "k": (i * 2) % 5})

    func _get_tree(k: int) -> ImageTexture:
        match k:
            0: return tex_oak
            1: return tex_sakura
            2: return tex_tall
            3: return tex_aut
            _: return tex_pine

    func _draw() -> void:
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
            var alpha: float = 0.24 + 0.52 * absf(sin(t * v.z + v.x))
            draw_rect(Rect2(v.x, v.y, 2.0, 2.0), Color(0.88, 0.95, 0.85, alpha))

        # Bulan senja hangat
        var pulse: float = sin(t * 1.4) * 2.5
        draw_circle(Vector2(388.0, 54.0), 32.0 + pulse, Color(0.92, 0.84, 0.62, 0.10))
        draw_circle(Vector2(388.0, 54.0), 21.0, Color(0.95, 0.90, 0.72, 0.24))
        draw_circle(Vector2(388.0, 54.0), 13.0, Color(0.96, 0.94, 0.82, 0.55))

        # Awan bergerak
        var cloud_c := Color(0.32, 0.44, 0.50, 0.30)
        for cl in clouds:
            var cx: float = fposmod(float(cl["x"]) - scroll_x * 0.25 - t * float(cl["spd"]), 580.0) - 55.0
            var cy: float = float(cl["y"])
            var cw: float = float(cl["w"])
            draw_circle(Vector2(cx, cy), cw * 0.24, cloud_c)
            draw_circle(Vector2(cx + cw * 0.22, cy - 3.0), cw * 0.28, cloud_c)
            draw_circle(Vector2(cx + cw * 0.46, cy), cw * 0.22, cloud_c)

        # Bukit siluet jauh
        for i in range(10):
            var hx: float = fposmod(float(i) * 74.0 - scroll_x * 0.35, 660.0) - 80.0
            var r: float = 52.0 + float((i * 23) % 26)
            draw_circle(Vector2(hx, 236.0), r, Color(0.10, 0.21, 0.26))

        # Pohon pixel art detail lapis belakang (referensi download 23)
        for tr in trees_far:
            var px: float = fposmod(float(tr["x"]) - scroll_x * 0.65, 620.0) - 70.0
            var sc: float = float(tr["sc"])
            draw_texture_rect(_get_tree(int(tr["k"])), Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.74, 0.82, 0.85, 0.94))

        # Pohon pixel art detail lapis depan
        for tr in trees_near:
            var px: float = fposmod(float(tr["x"]) - scroll_x * 1.15, 650.0) - 90.0
            var sc: float = float(tr["sc"])
            draw_texture_rect(_get_tree(int(tr["k"])), Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.94, 0.96, 0.94, 1.0))

        # Deretan semak rumput berbunga rapi di paling bawah
        for i in range(18):
            var bx: float = fposmod(float(i) * 32.0 - scroll_x * 1.5, 580.0) - 32.0
            draw_texture_rect(tex_bush, Rect2(bx, 250.0, 32.0, 20.0), false)

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    stage_root = Node2D.new()
    add_child(stage_root)

    bg_canvas = LobbyForestBG.new()
    stage_root.add_child(bg_canvas)

    # Serangga pixel art ASLI sesuai referensi (Lebah, Kumbang Koksi, Kumbang Biru, Kupu-kupu)
    _spawn_lobby_insect("bee", Vector2(400, 108), -22.0, 0.0)
    _spawn_lobby_insect("beetle", Vector2(150, 82), 18.0, 1.4)
    _spawn_lobby_insect("icebug", Vector2(340, 178), -20.0, 2.8)
    _spawn_lobby_insect("bf_pink", Vector2(80, 96), 22.0, 0.8)
    _spawn_lobby_insect("bf_gold", Vector2(430, 152), -24.0, 2.1)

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
    stage_root.add_child(pip_particles)

    pip_sprite = AnimatedSprite2D.new()
    pip_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_sprite.play("glide")
    pip_sprite.scale = Vector2(2.3, 2.3)
    pip_sprite.position = Vector2(82, 134)
    stage_root.add_child(pip_sprite)

    # Pohon besar yang akan muncul di depan Pip saat tombol START ditekan!
    crash_tree = Sprite2D.new()
    crash_tree.texture = PixelArtLib.create_tree_texture("oak", Color(0.24, 0.58, 0.34), Color(0.48, 0.82, 0.44), Color(0.12, 0.34, 0.22), Color(0.46, 0.28, 0.18))
    crash_tree.scale = Vector2(3.6, 3.6)
    crash_tree.position = Vector2(580, 148)
    crash_tree.visible = false
    stage_root.add_child(crash_tree)

    # Partikel benturan (daun & bintang saat Pip nabrak pohon)
    bonk_particles = CPUParticles2D.new()
    bonk_particles.one_shot = true
    bonk_particles.explosiveness = 0.92
    bonk_particles.emitting = false
    bonk_particles.amount = 26
    bonk_particles.lifetime = 0.75
    bonk_particles.spread = 180.0
    bonk_particles.initial_velocity_min = 45.0
    bonk_particles.initial_velocity_max = 120.0
    bonk_particles.gravity = Vector2(0, 140)
    bonk_particles.scale_amount_min = 2.0
    bonk_particles.scale_amount_max = 3.5
    bonk_particles.color = Color(0.96, 0.86, 0.36)
    stage_root.add_child(bonk_particles)

    # Gelembung teks kecil saat Pip kesakitan di sorotan
    hurt_bubble = Label.new()
    hurt_bubble.text = "Aduh...! 💫"
    hurt_bubble.visible = false
    hurt_bubble.add_theme_font_size_override("font_size", 10)
    hurt_bubble.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
    hurt_bubble.add_theme_color_override("font_shadow_color", Color(0.05, 0.05, 0.08, 0.95))
    hurt_bubble.add_theme_constant_override("shadow_offset_x", 1)
    hurt_bubble.add_theme_constant_override("shadow_offset_y", 1)
    stage_root.add_child(hurt_bubble)

    # UI Menu Tengah
    ui_holder = CenterContainer.new()
    ui_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(ui_holder)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 5)
    ui_holder.add_child(vbox)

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

    # Shader Sorotan (Spotlight) yang menggelapkan layar perlahan hingga hanya menyorot Pip kesakitan
    spotlight_rect = ColorRect.new()
    spotlight_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    spotlight_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    spotlight_rect.color = Color.WHITE
    var sh := Shader.new()
    sh.code = "shader_type canvas_item;\nuniform vec2 center = vec2(0.4, 0.58);\nuniform float radius = 1.3;\nuniform float softness = 0.08;\nuniform float darkness = 0.0;\nvoid fragment() {\n    vec2 aspect = vec2(480.0 / 270.0, 1.0);\n    float d = distance(UV * aspect, center * aspect);\n    float mask = smoothstep(radius, radius + softness, d);\n    COLOR = vec4(0.02, 0.02, 0.04, mask * darkness);\n}\n"
    spotlight_mat = ShaderMaterial.new()
    spotlight_mat.shader = sh
    spotlight_rect.material = spotlight_mat
    add_child(spotlight_rect)

func _spawn_lobby_insect(kind: String, start_pos: Vector2, vx: float, ph: float) -> void:
    var node: Node2D
    if kind == "bee":
        var sp := Sprite2D.new()
        sp.texture = PixelArtLib.create_enemy_texture("c1_bee")
        sp.scale = Vector2(0.95, 0.95)
        sp.flip_h = vx < 0.0
        node = sp
    elif kind == "beetle":
        var sp2 := Sprite2D.new()
        sp2.texture = PixelArtLib.create_enemy_texture("c1_beetle")
        sp2.scale = Vector2(1.0, 1.0)
        node = sp2
    elif kind == "icebug":
        var sp3 := Sprite2D.new()
        sp3.texture = PixelArtLib.create_enemy_texture("c5_icebug")
        sp3.scale = Vector2(0.95, 0.95)
        node = sp3
    elif kind == "bf_pink":
        var bf := AnimatedSprite2D.new()
        bf.sprite_frames = PixelArtLib.create_butterfly_frames(Color(0.95, 0.56, 0.76), Color(1.0, 0.92, 0.50))
        bf.play("fly")
        bf.scale = Vector2(1.25, 1.25)
        node = bf
    else:
        var bf2 := AnimatedSprite2D.new()
        bf2.sprite_frames = PixelArtLib.create_butterfly_frames(Color(0.96, 0.78, 0.30), Color(0.98, 0.44, 0.34))
        bf2.play("fly")
        bf2.scale = Vector2(1.25, 1.25)
        node = bf2
    node.position = start_pos
    stage_root.add_child(node)
    lobby_insects.append({"node": node, "vx": vx, "base_y": start_pos.y, "ph": ph})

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
    if scene_state != "idle":
        return
    var tw := create_tween()
    var target: Vector2 = Vector2(1.06, 1.06) if entered else Vector2.ONE
    tw.tween_property(btn, "scale", target, 0.12)

func _on_start() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    scene_state = "crash_approach"

    # Nonaktifkan tombol & pudarkan menu agar fokus penuh pada Pip & pohon
    for b in menu_buttons:
        b.disabled = true
    var ui_tw := create_tween()
    ui_tw.tween_property(ui_holder, "modulate:a", 0.0, 0.25)

    # Pip meluncur maju cepat sementara pohon besar muncul di depannya!
    pip_sprite.play("dash")
    crash_tree.visible = true
    crash_tree.position = Vector2(545.0, 142.0)

func _trigger_tree_crash() -> void:
    scene_state = "crashed"
    shake_strength = 6.5
    AudioManager.play_sfx("hurt")
    AudioManager.play_sfx("crumble")

    pip_particles.emitting = false
    pip_sprite.play("hurt")
    pip_sprite.rotation = -0.18

    # Ledakan bintang & daun di titik benturan
    bonk_particles.position = pip_sprite.position + Vector2(14.0, -4.0)
    bonk_particles.emitting = true

    # Pip terpental sedikit ke belakang dan duduk pusing
    var target_pos := Vector2(174.0, 166.0)
    var pip_tw := create_tween()
    pip_tw.set_parallel(true)
    pip_tw.tween_property(pip_sprite, "position", target_pos, 0.26).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    pip_tw.tween_property(pip_sprite, "rotation", 0.0, 0.30)

    hurt_bubble.position = target_pos + Vector2(-28.0, -42.0)
    hurt_bubble.visible = true

    # Atur pusat sorotan tepat di tubuh Pip
    var uv_center := Vector2(target_pos.x / 480.0, target_pos.y / 270.0)
    spotlight_mat.set_shader_parameter("center", uv_center)

    # Screen menggelap perlahan hingga hanya menyorot Pip yang kesakitan!
    var spot_tw := create_tween()
    spot_tw.set_parallel(true)
    spot_tw.tween_method(_set_spot_darkness, 0.0, 0.97, 1.15)
    spot_tw.tween_method(_set_spot_radius, 1.30, 0.14, 1.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    spot_tw.chain().tween_interval(1.15)
    spot_tw.chain().tween_method(_set_spot_radius, 0.14, 0.0, 0.42)
    spot_tw.chain().tween_callback(_finish_start_sequence)

func _set_spot_darkness(v: float) -> void:
    spotlight_mat.set_shader_parameter("darkness", v)

func _set_spot_radius(v: float) -> void:
    spotlight_mat.set_shader_parameter("radius", v)

func _finish_start_sequence() -> void:
    scene_state = "done"
    emit_signal("start_pressed")

func _on_customize() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    emit_signal("customize_pressed")

func _on_settings() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    emit_signal("settings_pressed")

func _on_quit() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    emit_signal("quit_pressed")

func _process(delta: float) -> void:
    t += delta

    if shake_strength > 0.0:
        shake_strength = maxf(0.0, shake_strength - 18.0 * delta)
        stage_root.position = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
    else:
        stage_root.position = Vector2.ZERO

    bg_canvas.t = t
    if scene_state == "idle":
        bg_canvas.scroll_x += delta * 24.0
    elif scene_state == "crash_approach":
        bg_canvas.scroll_x += delta * 150.0
    bg_canvas.queue_redraw()

    # Gerakkan serangga pixel art asli
    for ins in lobby_insects:
        var n: Node2D = ins["node"]
        if scene_state != "crashed" and scene_state != "done":
            n.position.x = fposmod(n.position.x + float(ins["vx"]) * delta, 540.0) - 30.0
            n.position.y = float(ins["base_y"]) + sin(t * 3.0 + float(ins["ph"])) * 14.0

    if scene_state == "idle":
        var px: float = 80.0 + sin(t * 0.95) * 18.0
        var py: float = 132.0 + sin(t * 2.1) * 16.0
        pip_sprite.position = Vector2(px, py)
        pip_sprite.rotation = cos(t * 2.1) * 0.13
        pip_particles.position = Vector2(px - 14.0, py + 2.0)

        if title_box:
            title_box.position.y = sin(t * 1.9) * 2.2
        if start_btn and t > 0.6 and not start_btn.is_hovered():
            var s: float = 1.0 + sin(t * 3.2) * 0.025
            start_btn.scale = Vector2(s, s)
    elif scene_state == "crash_approach":
        pip_sprite.position = pip_sprite.position.move_toward(Vector2(198.0, 152.0), 210.0 * delta)
        pip_sprite.rotation = 0.06
        pip_particles.position = pip_sprite.position + Vector2(-14.0, 2.0)
        crash_tree.position.x -= 430.0 * delta
        if crash_tree.position.x <= 254.0:
            crash_tree.position.x = 254.0
            _trigger_tree_crash()
    elif scene_state == "crashed":
        # Pip bergetar/oleng pelan kesakitan di bawah sorotan lampu
        pip_sprite.offset.x = sin(t * 22.0) * 0.8
        hurt_bubble.position.y = 124.0 + sin(t * 4.5) * 2.5