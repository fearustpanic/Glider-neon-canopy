extends Control

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

signal start_pressed
signal customize_pressed
signal settings_pressed
signal quit_pressed

var t: float = 0.0
var scene_state: String = "idle" # idle -> crash_approach -> falling -> spotlight -> done
var shake_strength: float = 0.0
var selected_idx: int = 0

var stage_root: Node2D
var bg_canvas: LobbyForestBG
var fg_canvas: LobbyForestFG
var pip_sprite: AnimatedSprite2D
var pip_particles: CPUParticles2D
var crash_tree: Sprite2D
var bonk_particles: CPUParticles2D
var hurt_bubble: Label
var ui_holder: Control
var title_box: VBoxContainer
var start_btn: Button
var settings_btn: Button
var menu_buttons: Array[Button] = []
var cursor_icon: AnimatedSprite2D
var nocturnal_creatures: Array = []

var spotlight_rect: ColorRect
var spotlight_mat: ShaderMaterial

class LobbyForestBG extends Node2D:
    var t: float = 0.0
    var scroll_x: float = 0.0
    var stars: Array = []
    var clouds: Array = []
    var trees_far: Array = []
    var trees_mid: Array = []
    var tex_oak: ImageTexture
    var tex_sakura: ImageTexture
    var tex_tall: ImageTexture
    var tex_aut: ImageTexture
    var tex_pine: ImageTexture
    var tex_bush: ImageTexture

    func _ready() -> void:
        tex_oak = PixelArtLib.create_tree_texture("oak", Color(0.20, 0.48, 0.30), Color(0.38, 0.68, 0.40), Color(0.10, 0.28, 0.20), Color(0.38, 0.25, 0.17))
        tex_sakura = PixelArtLib.create_tree_texture("oak", Color(0.68, 0.42, 0.54), Color(0.84, 0.62, 0.72), Color(0.42, 0.22, 0.32), Color(0.36, 0.23, 0.18))
        tex_tall = PixelArtLib.create_tree_texture("tall_canopy", Color(0.17, 0.44, 0.33), Color(0.34, 0.62, 0.44), Color(0.09, 0.26, 0.22), Color(0.34, 0.22, 0.15))
        tex_aut = PixelArtLib.create_tree_texture("autumn", Color(0.68, 0.40, 0.22), Color(0.84, 0.60, 0.30), Color(0.40, 0.20, 0.16), Color(0.36, 0.23, 0.15))
        tex_pine = PixelArtLib.create_tree_texture("pine", Color(0.15, 0.40, 0.32), Color(0.30, 0.58, 0.44), Color(0.08, 0.22, 0.20), Color(0.32, 0.22, 0.16))
        tex_bush = PixelArtLib.create_bush_texture(Color(0.18, 0.44, 0.30), Color(0.88, 0.80, 0.44))

        var rng := RandomNumberGenerator.new()
        rng.seed = 2026
        for i in range(44):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 120.0), rng.randf_range(0.6, 2.0)))
        for i in range(6):
            clouds.append({"x": float(i) * 96.0, "y": rng.randf_range(20.0, 68.0), "w": rng.randf_range(34.0, 56.0), "spd": rng.randf_range(3.0, 6.0)})
        for i in range(11):
            trees_far.append({"x": float(i) * 56.0, "y": rng.randf_range(134.0, 160.0), "sc": rng.randf_range(1.45, 1.8), "k": i % 5})
        for i in range(8):
            trees_mid.append({"x": float(i) * 82.0 + 18.0, "y": rng.randf_range(154.0, 178.0), "sc": rng.randf_range(1.95, 2.35), "k": (i * 2) % 5})

    func _get_tree(k: int) -> ImageTexture:
        match k:
            0: return tex_oak
            1: return tex_sakura
            2: return tex_tall
            3: return tex_aut
            _: return tex_pine

    func _draw() -> void:
        var top_col := Color(0.06, 0.11, 0.21)
        var mid_col := Color(0.11, 0.21, 0.30)
        var bot_col := Color(0.18, 0.31, 0.33)
        for i in range(14):
            var f: float = float(i) / 13.0
            var c: Color = top_col.lerp(mid_col, f * 2.0) if f < 0.5 else mid_col.lerp(bot_col, (f - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        for s in stars:
            var v: Vector3 = s
            var alpha: float = 0.24 + 0.54 * absf(sin(t * v.z + v.x))
            draw_rect(Rect2(v.x, v.y, 2.0, 2.0), Color(0.90, 0.96, 0.88, alpha))

        var pulse: float = sin(t * 1.4) * 2.5
        draw_circle(Vector2(388.0, 52.0), 34.0 + pulse, Color(0.92, 0.86, 0.66, 0.10))
        draw_circle(Vector2(388.0, 52.0), 21.0, Color(0.95, 0.91, 0.74, 0.25))
        draw_circle(Vector2(388.0, 52.0), 14.0, Color(0.97, 0.95, 0.84, 0.62))

        var cloud_c := Color(0.24, 0.34, 0.42, 0.28)
        for cl in clouds:
            var cx: float = fposmod(float(cl["x"]) - scroll_x * 0.22 - t * float(cl["spd"]), 580.0) - 55.0
            var cy: float = float(cl["y"])
            var cw: float = float(cl["w"])
            draw_circle(Vector2(cx, cy), cw * 0.24, cloud_c)
            draw_circle(Vector2(cx + cw * 0.22, cy - 3.0), cw * 0.28, cloud_c)
            draw_circle(Vector2(cx + cw * 0.46, cy), cw * 0.22, cloud_c)

        for i in range(10):
            var hx: float = fposmod(float(i) * 74.0 - scroll_x * 0.30, 660.0) - 80.0
            var r: float = 52.0 + float((i * 23) % 26)
            draw_circle(Vector2(hx, 234.0), r, Color(0.08, 0.17, 0.22))

        for tr in trees_far:
            var px: float = fposmod(float(tr["x"]) - scroll_x * 0.60, 620.0) - 70.0
            var sc: float = float(tr["sc"])
            draw_texture_rect(_get_tree(int(tr["k"])), Rect2(px, 232.0 - 44.0 * sc, 38.0 * sc, 44.0 * sc), false, Color(0.70, 0.78, 0.84, 0.92))

        for tr in trees_mid:
            var px: float = fposmod(float(tr["x"]) - scroll_x * 1.05, 660.0) - 90.0
            var sc: float = float(tr["sc"])
            draw_texture_rect(_get_tree(int(tr["k"])), Rect2(px, 246.0 - 44.0 * sc, 38.0 * sc, 44.0 * sc), false, Color(0.88, 0.92, 0.92, 1.0))

        # Rumput malam tempat MOMO jatuh saat nabrak pohon
        draw_rect(Rect2(0, 228, 480, 42), Color(0.13, 0.30, 0.22))
        draw_rect(Rect2(0, 228, 480, 4), Color(0.24, 0.48, 0.32))
        for i in range(18):
            var bx: float = fposmod(float(i) * 32.0 - scroll_x * 1.4, 580.0) - 32.0
            draw_texture_rect(tex_bush, Rect2(bx, 246.0, 32.0, 20.0), false)

class LobbyForestFG extends Node2D:
    var scroll_x: float = 0.0
    var trees_front: Array = []
    var tex_oak: ImageTexture
    var tex_pine: ImageTexture

    func _ready() -> void:
        tex_oak = PixelArtLib.create_tree_texture("oak", Color(0.14, 0.36, 0.24), Color(0.26, 0.52, 0.32), Color(0.07, 0.19, 0.15), Color(0.28, 0.18, 0.13))
        tex_pine = PixelArtLib.create_tree_texture("pine", Color(0.12, 0.32, 0.26), Color(0.22, 0.48, 0.36), Color(0.06, 0.16, 0.15), Color(0.26, 0.17, 0.13))
        trees_front.append({"x": 380.0, "y": 158.0, "sc": 2.6, "k": 0})
        trees_front.append({"x": 820.0, "y": 164.0, "sc": 2.5, "k": 1})

    func _draw() -> void:
        for tr in trees_front:
            var px: float = fposmod(float(tr["x"]) - scroll_x * 1.85, 920.0) - 140.0
            var sc: float = float(tr["sc"])
            var tex: ImageTexture = tex_oak if int(tr["k"]) == 0 else tex_pine
            draw_texture_rect(tex, Rect2(px, float(tr["y"]), 38.0 * sc, 44.0 * sc), false, Color(0.80, 0.86, 0.86, 0.88))

func _ready() -> void:
    set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    AudioManager.play_bgm("menu")

    stage_root = Node2D.new()
    add_child(stage_root)

    bg_canvas = LobbyForestBG.new()
    stage_root.add_child(bg_canvas)

    # 100% Makhluk Nokturnal di langit malam Lobby (Ngengat Bulan, Kunang-Kunang, Kelelawar Malam)
    _spawn_nocturnal("moth_mint", Vector2(440, 86), -8.0, 0.0)
    _spawn_nocturnal("firefly", Vector2(52, 74), 7.5, 1.3)
    _spawn_nocturnal("bat", Vector2(620, 62), -10.5, 2.5)
    _spawn_nocturnal("firefly", Vector2(740, 146), -7.0, 3.8)

    pip_particles = CPUParticles2D.new()
    pip_particles.amount = 18
    pip_particles.lifetime = 0.6
    pip_particles.direction = Vector2(-1, 0.1)
    pip_particles.spread = 15.0
    pip_particles.gravity = Vector2.ZERO
    pip_particles.initial_velocity_min = 22.0
    pip_particles.initial_velocity_max = 46.0
    pip_particles.scale_amount_min = 1.5
    pip_particles.scale_amount_max = 2.5
    var glow_c: Color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.55, 0.90, 0.76))
    pip_particles.color = glow_c * Color(1, 1, 1, 0.78)
    stage_root.add_child(pip_particles)

    pip_sprite = AnimatedSprite2D.new()
    pip_sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    pip_sprite.play("glide")
    pip_sprite.scale = Vector2(2.3, 2.3)
    pip_sprite.position = Vector2(82, 134)
    stage_root.add_child(pip_sprite)

    fg_canvas = LobbyForestFG.new()
    stage_root.add_child(fg_canvas)

    crash_tree = Sprite2D.new()
    crash_tree.texture = PixelArtLib.create_tree_texture("oak", Color(0.20, 0.48, 0.30), Color(0.38, 0.68, 0.40), Color(0.10, 0.28, 0.20), Color(0.42, 0.26, 0.17))
    crash_tree.scale = Vector2(3.4, 3.4)
    crash_tree.position = Vector2(560, 168)
    crash_tree.visible = false
    stage_root.add_child(crash_tree)

    bonk_particles = CPUParticles2D.new()
    bonk_particles.one_shot = true
    bonk_particles.explosiveness = 0.92
    bonk_particles.emitting = false
    bonk_particles.amount = 24
    bonk_particles.lifetime = 0.7
    bonk_particles.spread = 180.0
    bonk_particles.initial_velocity_min = 40.0
    bonk_particles.initial_velocity_max = 110.0
    bonk_particles.gravity = Vector2(0, 145)
    bonk_particles.scale_amount_min = 2.0
    bonk_particles.scale_amount_max = 3.2
    bonk_particles.color = Color(0.96, 0.86, 0.36)
    stage_root.add_child(bonk_particles)

    hurt_bubble = Label.new()
    hurt_bubble.text = "Aduh...!"
    hurt_bubble.visible = false
    hurt_bubble.add_theme_font_size_override("font_size", 9)
    hurt_bubble.add_theme_color_override("font_color", Color(1.0, 0.92, 0.55))
    hurt_bubble.add_theme_color_override("font_shadow_color", Color(0.04, 0.04, 0.06, 0.95))
    hurt_bubble.add_theme_constant_override("shadow_offset_x", 1)
    hurt_bubble.add_theme_constant_override("shadow_offset_y", 1)
    stage_root.add_child(hurt_bubble)

    # UI Minimalis persis referensi: Judul Besar + HANYA 2 opsi (Start Game & Settings)
    ui_holder = Control.new()
    ui_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    add_child(ui_holder)

    title_box = VBoxContainer.new()
    title_box.position = Vector2(50, 26)
    title_box.size = Vector2(380, 92)
    title_box.alignment = BoxContainer.ALIGNMENT_CENTER
    title_box.add_theme_constant_override("separation", 2)
    ui_holder.add_child(title_box)

    var badge := Label.new()
    badge.visible = false
    badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    badge.add_theme_font_size_override("font_size", 8)
    badge.add_theme_color_override("font_color", Color(0.92, 0.84, 0.56))
    title_box.add_child(badge)

    var title_lbl := Label.new()
    title_lbl.text = "GLIDER OF THE\nWILD CANOPY"
    title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title_lbl.add_theme_font_size_override("font_size", 22)
    title_lbl.add_theme_color_override("font_color", Color(0.86, 0.97, 0.88))
    title_lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.12, 0.12, 0.96))
    title_lbl.add_theme_constant_override("shadow_offset_x", 2)
    title_lbl.add_theme_constant_override("shadow_offset_y", 2)
    title_box.add_child(title_lbl)

    var info := Label.new()
    info.visible = false
    info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    info.add_theme_font_size_override("font_size", 8)
    info.add_theme_color_override("font_color", Color(0.76, 0.92, 0.84))
    title_box.add_child(info)

    # Hanya 2 pilihan bersih: Start Game & Settings (dengan kursor kunang-kunang di kiri seperti referensi!)
    var menu_vbox := VBoxContainer.new()
    menu_vbox.position = Vector2(182, 138)
    menu_vbox.size = Vector2(142, 68)
    menu_vbox.add_theme_constant_override("separation", 6)
    ui_holder.add_child(menu_vbox)

    start_btn = _create_clean_menu_btn("Start Game", 0)
    start_btn.pressed.connect(_on_start)
    menu_vbox.add_child(start_btn)

    settings_btn = _create_clean_menu_btn("Settings", 1)
    settings_btn.pressed.connect(_on_settings)
    menu_vbox.add_child(settings_btn)

    menu_buttons = [start_btn, settings_btn]

    cursor_icon = AnimatedSprite2D.new()
    cursor_icon.sprite_frames = PixelArtLib.create_firefly_frames()
    cursor_icon.play("fly")
    cursor_icon.scale = Vector2(1.4, 1.4)
    cursor_icon.position = Vector2(166, 152)
    ui_holder.add_child(cursor_icon)
    _select_menu(0)

    # Shader Iris Hitam Pixel-Art Tajam fokus ke MOMO yang jatuh di rumput
    spotlight_rect = ColorRect.new()
    spotlight_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    spotlight_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    spotlight_rect.color = Color.WHITE
    var sh := Shader.new()
    sh.code = "shader_type canvas_item;\nuniform vec2 center = vec2(0.5, 0.8);\nuniform float radius = 2.2;\nuniform float active = 0.0;\nvoid fragment() {\n    vec2 px = floor(UV * vec2(480.0, 270.0)) + vec2(0.5);\n    vec2 cpx = center * vec2(480.0, 270.0);\n    float dist = distance(px, cpx);\n    float rad_px = radius * 270.0;\n    float inside = step(dist, rad_px);\n    COLOR = vec4(0.0, 0.0, 0.0, (1.0 - inside) * active);\n}\n"
    spotlight_mat = ShaderMaterial.new()
    spotlight_mat.shader = sh
    spotlight_rect.material = spotlight_mat
    add_child(spotlight_rect)

func _spawn_nocturnal(kind: String, start_pos: Vector2, vx: float, ph: float) -> void:
    var sp := AnimatedSprite2D.new()
    if kind == "moth_mint":
        sp.sprite_frames = PixelArtLib.create_moth_frames(Color(0.58, 0.90, 0.74), Color(0.95, 0.94, 0.60))
        sp.scale = Vector2(1.15, 1.15)
    elif kind == "bat":
        sp.sprite_frames = PixelArtLib.create_bat_frames()
        sp.scale = Vector2(1.2, 1.2)
    else:
        sp.sprite_frames = PixelArtLib.create_firefly_frames()
        sp.scale = Vector2(1.1, 1.1)
    sp.play("fly")
    sp.flip_h = vx < 0.0
    sp.position = start_pos
    stage_root.add_child(sp)
    nocturnal_creatures.append({"node": sp, "vx": vx, "base_y": start_pos.y, "ph": ph})

func _create_clean_menu_btn(label_text: String, idx: int) -> Button:
    var btn := Button.new()
    btn.text = label_text
    btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
    btn.custom_minimum_size = Vector2(140, 26)
    btn.add_theme_font_size_override("font_size", 14)
    btn.add_theme_color_override("font_shadow_color", Color(0.03, 0.06, 0.08, 0.95))
    btn.add_theme_constant_override("shadow_offset_x", 2)
    btn.add_theme_constant_override("shadow_offset_y", 2)

    var empty_style := StyleBoxEmpty.new()
    btn.add_theme_stylebox_override("normal", empty_style)
    btn.add_theme_stylebox_override("hover", empty_style)
    btn.add_theme_stylebox_override("pressed", empty_style)
    btn.add_theme_stylebox_override("focus", empty_style)
    btn.mouse_entered.connect(_select_menu.bind(idx))
    return btn

func _select_menu(idx: int) -> void:
    if scene_state != "idle":
        return
    selected_idx = idx
    for i in range(menu_buttons.size()):
        var b: Button = menu_buttons[i]
        var active: bool = (i == selected_idx)
        var col: Color = Color(0.98, 1.0, 0.94) if active else Color(0.70, 0.78, 0.76, 0.85)
        b.add_theme_color_override("font_color", col)
        b.add_theme_color_override("font_hover_color", Color.WHITE)

func _on_start() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    scene_state = "crash_approach"

    for b in menu_buttons:
        b.disabled = true

    var ui_tw := create_tween()
    ui_tw.set_parallel(true)
    ui_tw.tween_property(ui_holder, "modulate:a", 0.0, 0.22)
    ui_tw.tween_property(fg_canvas, "modulate:a", 0.0, 0.22)

    pip_sprite.play("dash")
    crash_tree.visible = true
    crash_tree.position = Vector2(540.0, 168.0)

func _trigger_tree_crash() -> void:
    scene_state = "falling"
    shake_strength = 6.5
    AudioManager.play_sfx("hurt")
    AudioManager.play_sfx("crumble")

    pip_particles.emitting = false
    pip_sprite.play("hurt")
    pip_sprite.rotation = -0.25

    bonk_particles.position = pip_sprite.position + Vector2(16.0, -4.0)
    bonk_particles.emitting = true

    var fall_x: float = 218.0
    var ground_y: float = 224.0
    var fall_tw := create_tween()
    fall_tw.tween_property(pip_sprite, "position", Vector2(236.0, 146.0), 0.12).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    fall_tw.set_parallel(true)
    fall_tw.tween_property(pip_sprite, "position:x", fall_x, 0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
    fall_tw.tween_property(pip_sprite, "position:y", ground_y, 0.36).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
    fall_tw.tween_property(pip_sprite, "rotation", 0.0, 0.32)
    fall_tw.chain().tween_callback(_start_black_iris_focus.bind(Vector2(fall_x, ground_y)))

func _start_black_iris_focus(fallen_pos: Vector2) -> void:
    scene_state = "spotlight"
    AudioManager.play_sfx("lose")

    hurt_bubble.position = fallen_pos + Vector2(-20.0, -30.0)
    hurt_bubble.z_index = 5
    hurt_bubble.visible = true

    var uv_center := Vector2(fallen_pos.x / 480.0, (fallen_pos.y - 10.0) / 270.0)
    spotlight_mat.set_shader_parameter("center", uv_center)
    spotlight_mat.set_shader_parameter("active", 1.0)
    spotlight_mat.set_shader_parameter("radius", 2.15)

    var iris_tw := create_tween()
    iris_tw.tween_method(_set_spot_radius, 2.15, 0.215, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    iris_tw.tween_interval(1.25)
    iris_tw.tween_method(_set_spot_radius, 0.215, 0.0, 0.38).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
    iris_tw.tween_callback(_finish_start_sequence)

func _set_spot_radius(v: float) -> void:
    spotlight_mat.set_shader_parameter("radius", v)

func _finish_start_sequence() -> void:
    scene_state = "done"
    emit_signal("start_pressed")

func _on_settings() -> void:
    if scene_state != "idle":
        return
    AudioManager.play_sfx("click")
    emit_signal("settings_pressed")

func _process(delta: float) -> void:
    t += delta

    if shake_strength > 0.0:
        shake_strength = maxf(0.0, shake_strength - 18.0 * delta)
        stage_root.position = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
    else:
        stage_root.position = Vector2.ZERO

    bg_canvas.t = t
    if scene_state == "idle":
        bg_canvas.scroll_x += delta * 26.0
        fg_canvas.scroll_x += delta * 26.0

        # Navigasi keyboard Up/Down + Enter/Spasi untuk Start Game / Settings
        if Input.is_action_just_pressed("dive") or Input.is_action_just_pressed("ui_down"):
            AudioManager.play_sfx("click")
            _select_menu(1)
        elif Input.is_action_just_pressed("ui_up"):
            AudioManager.play_sfx("click")
            _select_menu(0)
        elif Input.is_action_just_pressed("ui_accept"):
            if selected_idx == 0:
                _on_start()
            else:
                _on_settings()

        # Gerak melayang halus kursor kunang-kunang di kiri opsi terpilih
        var target_cy: float = 152.0 if selected_idx == 0 else 184.0
        cursor_icon.position.x = 165.0 + sin(t * 4.0) * 2.5
        cursor_icon.position.y = lerpf(cursor_icon.position.y, target_cy, 12.0 * delta)
    elif scene_state == "crash_approach":
        bg_canvas.scroll_x += delta * 145.0
        fg_canvas.scroll_x += delta * 145.0

    bg_canvas.queue_redraw()
    fg_canvas.queue_redraw()

    for ins in nocturnal_creatures:
        var n: Node2D = ins["node"]
        if scene_state == "idle":
            n.position.x = fposmod(n.position.x + float(ins["vx"]) * delta + 120.0, 860.0) - 120.0
            n.position.y = float(ins["base_y"]) + sin(t * 2.0 + float(ins["ph"])) * 10.0

    if scene_state == "idle":
        var px: float = 82.0 + sin(t * 0.95) * 18.0
        var py: float = 132.0 + sin(t * 2.1) * 16.0
        pip_sprite.position = Vector2(px, py)
        pip_sprite.rotation = cos(t * 2.1) * 0.13
        pip_particles.position = Vector2(px - 14.0, py + 2.0)

        if title_box:
            title_box.position.y = 26.0 + sin(t * 1.9) * 2.2
    elif scene_state == "crash_approach":
        pip_sprite.position = pip_sprite.position.move_toward(Vector2(252.0, 166.0), 230.0 * delta)
        pip_sprite.rotation = 0.05
        pip_particles.position = pip_sprite.position + Vector2(-14.0, 2.0)
        crash_tree.position.x -= 390.0 * delta
        if crash_tree.position.x <= 308.0:
            crash_tree.position.x = 308.0
            _trigger_tree_crash()
    elif scene_state == "spotlight":
        pip_sprite.offset.x = sin(t * 20.0) * 0.7
        hurt_bubble.position.y = 192.0 + sin(t * 4.5) * 2.0