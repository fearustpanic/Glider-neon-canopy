class_name LevelScene
extends Node2D

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")
const PlayerScript = preload("res://scripts/player/player.gd")

signal request_menu(chapter: int)
signal request_level(chapter: int, level: int)

var chapter_num: int = 1
var level_num: int = 1
var theme: Dictionary = {}
var par_time: float = 40.0

var player: CharacterBody2D
var total_chips: int = 0
var collected_chips: int = 0
var elapsed_time: float = 0.0
var level_finished: bool = false
var level_failed: bool = false

var hud_info: Label
var hud_hp: Label
var hud_stats: Label
var boss_bar: ProgressBar
var popup_panel: PanelContainer
var popup_title: Label
var popup_stars: Label
var popup_desc: Label
var next_btn: Button
var goal_portal: Area2D
var lightning_rect: ColorRect
var lightning_timer: float = 4.5

var bg_layer: ParallaxNeonBG

class ParallaxNeonBG extends Node2D:
    var sky_top: Color
    var sky_bot: Color
    var neon_col: Color
    var accent_col: Color
    var cam_x: float = 0.0
    var towers: Array = []

    func init_bg(t: Dictionary, seed_val: int) -> void:
        sky_top = t["sky_top"]
        sky_bot = t["sky_bot"]
        neon_col = t["neon"]
        accent_col = t["accent"]
        var rng := RandomNumberGenerator.new()
        rng.seed = seed_val
        for i in range(28):
            towers.append({
                "x": i * 36.0,
                "w": rng.randf_range(18.0, 34.0),
                "h": rng.randf_range(50.0, 155.0),
                "lit": rng.randf() > 0.35
            })

    func _draw() -> void:
        for i in range(12):
            var frac: float = float(i) / 11.0
            var c: Color = sky_top.lerp(sky_bot, frac)
            draw_rect(Rect2(0, i * 24, 480, 25), c)

        var moon_x: float = 390.0 - fmod(cam_x * 0.03, 520.0)
        draw_circle(Vector2(moon_x, 58.0), 26.0, accent_col * Color(1, 1, 1, 0.22))
        draw_circle(Vector2(moon_x, 58.0), 18.0, neon_col * Color(1, 1, 1, 0.35))

        var far_col: Color = sky_top.darkened(0.35)
        for b in towers:
            var bx: float = float(b["x"])
            var bw: float = float(b["w"])
            var bh: float = float(b["h"])
            var px: float = fposmod(bx - cam_x * 0.15, 620.0) - 60.0
            var py: float = 270.0 - bh
            draw_rect(Rect2(px, py, bw, bh), far_col)
            if bool(b["lit"]):
                draw_rect(Rect2(px + 3.0, py + 4.0, bw - 6.0, 2.0), neon_col * Color(1, 1, 1, 0.55))

        var mid_col: Color = sky_top.darkened(0.6)
        for i in range(16):
            var px: float = fposmod(i * 58.0 - cam_x * 0.35, 700.0) - 80.0
            var h: float = 45.0 + float((i * 37) % 55)
            draw_rect(Rect2(px, 270.0 - h, 26.0, h), mid_col)
            draw_rect(Rect2(px + 4.0, 270.0 - h + 6.0, 4.0, 4.0), accent_col * Color(1, 1, 1, 0.6))
            draw_rect(Rect2(px + 14.0, 270.0 - h + 14.0, 4.0, 4.0), neon_col * Color(1, 1, 1, 0.6))

class PatrolDrone extends Area2D:
    var min_x: float
    var max_x: float
    var speed: float
    var dir: float = 1.0
    var spr: Sprite2D

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(12, 8)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_drone()
        spr.modulate = Color(1.25, 1.15, 1.2)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        position.x += dir * speed * delta
        if position.x >= max_x:
            dir = -1.0
        elif position.x <= min_x:
            dir = 1.0
        spr.flip_h = dir < 0

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0:
                body.bounce(-255.0)
                AudioManager.play_sfx("stomp")
                queue_free()
            else:
                body.apply_damage(1)

class MechOwlBoss extends Area2D:
    signal hp_changed(hp: int, max_hp: int)
    signal defeated

    var hp: int = 5
    var max_hp: int = 5
    var t: float = 0.0
    var hurt_cd: float = 0.0
    var center_x: float = 240.0
    var spr: Sprite2D

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(24, 16)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_mech_owl()
        spr.scale = Vector2(1.4, 1.4)
        spr.modulate = Color(1.3, 1.2, 1.3)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        t += delta * (1.2 + (max_hp - hp) * 0.25)
        if hurt_cd > 0.0:
            hurt_cd -= delta
            spr.modulate = Color(2.0, 0.5, 0.5)
        else:
            spr.modulate = Color(1.3, 1.2, 1.3)
        position.x = center_x + sin(t * 1.4) * 155.0
        position.y = 95.0 + sin(t * 2.8) * 48.0

    func _on_hit(body) -> void:
        if not body.is_in_group("player"):
            return
        if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 4.0 and hurt_cd <= 0.0:
            body.bounce(-285.0)
            hp -= 1
            hurt_cd = 0.85
            AudioManager.play_sfx("boss_hit")
            emit_signal("hp_changed", hp, max_hp)
            if hp <= 0:
                emit_signal("defeated")
                queue_free()
        elif hurt_cd <= 0.0:
            body.apply_damage(1)

func _ready() -> void:
    theme = GameManager.CHAPTER_THEMES[chapter_num]
    AudioManager.play_bgm("ch" + str(chapter_num))

    _setup_environment()
    _setup_background()
    _setup_weather()

    player = PlayerScript.new()
    player.position = Vector2(44, 150)
    player.ambient_crosswind = float(theme["crosswind"])
    player.health_changed.connect(_update_hud)
    player.player_died.connect(_on_player_died)
    add_child(player)

    if chapter_num == 5 and level_num == 20:
        _build_boss_arena()
    else:
        _build_procedural_level()

    _setup_hud()
    _update_hud(player.hp)

func _process(delta: float) -> void:
    if bg_layer and player:
        bg_layer.cam_x = player.global_position.x
        bg_layer.queue_redraw()

    if Input.is_action_just_pressed("restart_level"):
        AudioManager.play_sfx("click")
        emit_signal("request_level", chapter_num, level_num)
        return
    if Input.is_action_just_pressed("back_menu"):
        AudioManager.play_sfx("click")
        emit_signal("request_menu", chapter_num)
        return

    if chapter_num == 5 and lightning_rect:
        lightning_timer -= delta
        if lightning_timer <= 0.0:
            lightning_timer = randf_range(4.0, 8.5)
            lightning_rect.color.a = 0.45
        elif lightning_rect.color.a > 0.0:
            lightning_rect.color.a = maxf(0.0, lightning_rect.color.a - 1.8 * delta)

    if not level_finished and not level_failed:
        elapsed_time += delta
        _update_hud(player.hp)

func _setup_environment() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_CANVAS
    env.glow_enabled = true
    env.glow_intensity = 0.65
    env.glow_bloom = 0.22
    env.glow_hdr_threshold = 0.9
    env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
    we.environment = env
    add_child(we)

func _setup_background() -> void:
    var cl := CanvasLayer.new()
    cl.layer = -10
    bg_layer = ParallaxNeonBG.new()
    bg_layer.init_bg(theme, chapter_num * 100 + level_num)
    cl.add_child(bg_layer)
    add_child(cl)

func _setup_weather() -> void:
    var cl := CanvasLayer.new()
    cl.layer = 2
    var p := CPUParticles2D.new()
    p.position = Vector2(240, -10)
    p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    p.emission_rect_extents = Vector2(260, 10)
    p.amount = 36
    p.lifetime = 3.2
    var weather_type: String = str(theme["weather"])
    match weather_type:
        "rain":
            p.direction = Vector2(-0.35, 1.0)
            p.initial_velocity_min = 160.0
            p.initial_velocity_max = 220.0
            p.scale_amount_min = 1.5
            p.scale_amount_max = 2.0
            p.color = Color(0.3, 1.0, 0.55, 0.55)
        "snow":
            p.direction = Vector2(-0.4, 1.0)
            p.initial_velocity_min = 45.0
            p.initial_velocity_max = 85.0
            p.scale_amount_min = 1.5
            p.scale_amount_max = 2.5
            p.color = Color(0.85, 0.96, 1.0, 0.75)
        "sparks":
            p.position = Vector2(240, 260)
            p.direction = Vector2(0.1, -1.0)
            p.initial_velocity_min = 30.0
            p.initial_velocity_max = 65.0
            p.gravity = Vector2.ZERO
            p.color = Color(1.0, 0.75, 0.2, 0.75)
        _:
            p.position = Vector2(240, 140)
            p.emission_rect_extents = Vector2(250, 120)
            p.direction = Vector2(0.2, -0.5)
            p.spread = 180.0
            p.initial_velocity_min = 8.0
            p.initial_velocity_max = 22.0
            p.gravity = Vector2.ZERO
            p.color = theme["neon"] * Color(1, 1, 1, 0.55)
    cl.add_child(p)

    if chapter_num == 5:
        lightning_rect = ColorRect.new()
        lightning_rect.size = Vector2(480, 270)
        lightning_rect.color = Color(0.85, 0.95, 1.0, 0.0)
        lightning_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
        cl.add_child(lightning_rect)

    add_child(cl)

func _add_platform(x: float, y: float, w: float, h: float, is_ice: bool = false) -> void:
    var body := StaticBody2D.new()
    body.position = Vector2(x + w * 0.5, y + h * 0.5)
    body.collision_layer = 1
    if is_ice:
        body.add_to_group("ice_wall")

    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(w, h)
    col.shape = shape
    body.add_child(col)

    var tr := TextureRect.new()
    tr.texture = PixelArtLib.create_tile_texture(theme["tile_base"], theme["tile_edge"])
    tr.stretch_mode = TextureRect.STRETCH_TILE
    tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    tr.position = Vector2(-w * 0.5, -h * 0.5)
    tr.size = Vector2(w, h)
    body.add_child(tr)

    var glow_bar := ColorRect.new()
    glow_bar.size = Vector2(w, 2)
    glow_bar.position = Vector2(-w * 0.5, -h * 0.5)
    glow_bar.color = theme["neon"] * Color(1.35, 1.35, 1.35, 1.0)
    body.add_child(glow_bar)
    add_child(body)

func _add_updraft(x: float, y: float, w: float, h: float) -> void:
    var area := Area2D.new()
    area.position = Vector2(x + w * 0.5, y + h * 0.5)
    area.collision_layer = 4
    area.collision_mask = 2

    var col := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(w, h)
    col.shape = s
    area.add_child(col)

    var bg := ColorRect.new()
    bg.size = Vector2(w, h)
    bg.position = Vector2(-w * 0.5, -h * 0.5)
    bg.color = theme["neon"] * Color(1, 1, 1, 0.14)
    area.add_child(bg)

    var pt := CPUParticles2D.new()
    pt.position = Vector2(0, h * 0.45)
    pt.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    pt.emission_rect_extents = Vector2(w * 0.4, 4)
    pt.direction = Vector2(0, -1)
    pt.spread = 8.0
    pt.gravity = Vector2.ZERO
    pt.initial_velocity_min = 90.0
    pt.initial_velocity_max = 150.0
    pt.lifetime = h / 120.0
    pt.amount = 14
    pt.color = theme["neon"] * Color(1.2, 1.2, 1.2, 0.7)
    area.add_child(pt)

    var force := Vector2(0, -980.0)
    area.body_entered.connect(func(b):
        if b.is_in_group("player"):
            b.add_wind(force)
    )
    area.body_exited.connect(func(b):
        if b.is_in_group("player"):
            b.remove_wind(force)
    )
    add_child(area)

func _add_bounce_pad(x: float, y: float) -> void:
    var area := Area2D.new()
    area.position = Vector2(x, y)
    area.collision_layer = 4
    area.collision_mask = 2

    var col := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(22, 8)
    col.shape = s
    area.add_child(col)

    var pad := ColorRect.new()
    pad.size = Vector2(22, 5)
    pad.position = Vector2(-11, -2)
    pad.color = theme["accent"] * Color(1.4, 1.4, 1.4, 1.0)
    area.add_child(pad)

    area.body_entered.connect(func(b):
        if b.is_in_group("player"):
            b.bounce(-370.0)
            AudioManager.play_sfx("bounce")
    )
    add_child(area)

func _add_chip(pos: Vector2) -> void:
    total_chips += 1
    var area := Area2D.new()
    area.position = pos
    area.collision_layer = 4
    area.collision_mask = 2

    var col := CollisionShape2D.new()
    var s := CircleShape2D.new()
    s.radius = 7.0
    col.shape = s
    area.add_child(col)

    var spr := Sprite2D.new()
    spr.texture = PixelArtLib.create_bio_chip(theme["neon"])
    spr.modulate = Color(1.3, 1.3, 1.3)
    area.add_child(spr)

    area.body_entered.connect(func(b):
        if b.is_in_group("player"):
            collected_chips += 1
            AudioManager.play_sfx("chip")
            area.queue_free()
    )
    add_child(area)

func _add_goal(pos: Vector2, active_now: bool = true) -> void:
    goal_portal = Area2D.new()
    goal_portal.position = pos
    goal_portal.collision_layer = 4
    goal_portal.collision_mask = 2
    goal_portal.visible = active_now
    goal_portal.monitoring = active_now

    var col := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(18, 22)
    col.shape = s
    goal_portal.add_child(col)

    var spr := Sprite2D.new()
    spr.texture = PixelArtLib.create_portal(theme["neon"], theme["accent"])
    spr.scale = Vector2(1.5, 1.5)
    spr.modulate = Color(1.35, 1.35, 1.35)
    goal_portal.add_child(spr)

    goal_portal.body_entered.connect(_on_goal_reached)
    add_child(goal_portal)

func _build_procedural_level() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = chapter_num * 10000 + level_num * 137

    var segments: int = 7 + int(level_num * 0.55) + chapter_num
    par_time = 24.0 + float(segments) * 2.2

    _add_platform(0, 190, 112, 96)
    var cur_x: float = 112.0
    var cur_y: float = 190.0

    for i in range(segments):
        var max_gap: float = minf(122.0, 52.0 + chapter_num * 9.0 + level_num * 2.0)
        var gap: float = rng.randf_range(38.0, max_gap)
        var dy: float = rng.randf_range(-34.0, 44.0)
        var next_y: float = clampf(cur_y + dy, 78.0, 212.0)
        var plat_w: float = rng.randf_range(64.0, 128.0)
        var next_x: float = cur_x + gap

        if gap > 74.0 or (next_y < cur_y - 26.0):
            if chapter_num == 3 or (rng.randf() < 0.35 and chapter_num != 1):
                _add_bounce_pad(cur_x - 16.0, cur_y - 3.0)
            else:
                _add_updraft(cur_x + gap * 0.2, minf(cur_y, next_y) - 30.0, maxf(30.0, gap * 0.6), 190.0)

        if rng.randf() < 0.75:
            _add_chip(Vector2(cur_x + gap * 0.5, minf(cur_y, next_y) - 22.0))

        var is_ice: bool = (chapter_num == 5 and rng.randf() < 0.45)
        _add_platform(next_x, next_y, plat_w, 290.0 - next_y, is_ice)

        if rng.randf() < 0.8:
            _add_chip(Vector2(next_x + plat_w * 0.5, next_y - 16.0))

        if plat_w >= 86.0 and (level_num >= 2 or chapter_num >= 2) and rng.randf() < (0.35 + chapter_num * 0.08):
            var d := PatrolDrone.new()
            d.position = Vector2(next_x + plat_w * 0.5, next_y - 14.0)
            d.min_x = next_x + 14.0
            d.max_x = next_x + plat_w - 14.0
            d.speed = 32.0 + chapter_num * 9.0 + level_num * 1.2
            add_child(d)

        cur_x = next_x + plat_w
        cur_y = next_y

    var end_x: float = cur_x + 54.0
    var end_y: float = clampf(cur_y, 110.0, 195.0)
    _add_updraft(cur_x + 10.0, end_y - 20.0, 34.0, 160.0)
    _add_platform(end_x, end_y, 110.0, 290.0 - end_y)
    _add_chip(Vector2(end_x + 32.0, end_y - 18.0))
    _add_goal(Vector2(end_x + 76.0, end_y - 18.0), true)

    player.cam.limit_right = int(end_x + 140.0)

func _build_boss_arena() -> void:
    par_time = 75.0
    player.cam.limit_right = 480

    _add_platform(0, 224, 480, 56, true)
    _add_platform(0, 0, 16, 224, true)
    _add_platform(464, 0, 16, 224, true)

    _add_platform(56, 156, 84, 14)
    _add_platform(340, 156, 84, 14)
    _add_platform(190, 116, 100, 14)
    _add_updraft(148, 45, 34, 175)
    _add_updraft(298, 45, 34, 175)
    _add_bounce_pad(38, 221)
    _add_bounce_pad(442, 221)

    for cx in [98.0, 240.0, 382.0, 165.0, 315.0]:
        _add_chip(Vector2(cx, 88.0))

    _add_goal(Vector2(240, 206), false)

    var boss := MechOwlBoss.new()
    boss.position = Vector2(240, 85)
    boss.hp_changed.connect(func(hp, max_hp):
        if boss_bar:
            boss_bar.value = hp
            boss_bar.max_value = max_hp
    )
    boss.defeated.connect(func():
        if boss_bar:
            boss_bar.visible = false
        AudioManager.play_sfx("win")
        goal_portal.visible = true
        goal_portal.monitoring = true
    )
    add_child(boss)

func _setup_hud() -> void:
    var cl := CanvasLayer.new()
    cl.layer = 10

    var top_bar := HBoxContainer.new()
    top_bar.position = Vector2(8, 6)
    top_bar.size = Vector2(464, 24)
    top_bar.add_theme_constant_override("separation", 12)

    hud_info = Label.new()
    hud_info.add_theme_font_size_override("font_size", 10)
    hud_info.add_theme_color_override("font_color", theme["neon"])
    top_bar.add_child(hud_info)

    hud_hp = Label.new()
    hud_hp.add_theme_font_size_override("font_size", 10)
    hud_hp.add_theme_color_override("font_color", Color(1.0, 0.3, 0.55))
    top_bar.add_child(hud_hp)

    hud_stats = Label.new()
    hud_stats.add_theme_font_size_override("font_size", 10)
    hud_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hud_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    top_bar.add_child(hud_stats)
    cl.add_child(top_bar)

    var hint := Label.new()
    hint.text = "A/D: Lari | TAHAN SPASI: Lompat & Meluncur | R: Ulang | ESC: Menu"
    hint.position = Vector2(8, 254)
    hint.add_theme_font_size_override("font_size", 8)
    hint.add_theme_color_override("font_color", Color(0.8, 0.88, 1.0, 0.7))
    cl.add_child(hint)

    if chapter_num == 5 and level_num == 20:
        boss_bar = ProgressBar.new()
        boss_bar.position = Vector2(140, 24)
        boss_bar.size = Vector2(200, 12)
        boss_bar.max_value = 5
        boss_bar.value = 5
        boss_bar.show_percentage = false
        cl.add_child(boss_bar)

    popup_panel = PanelContainer.new()
    popup_panel.visible = false
    popup_panel.position = Vector2(125, 58)
    popup_panel.size = Vector2(230, 150)

    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.05, 0.06, 0.14, 0.94)
    style.border_color = theme["neon"]
    style.set_border_width_all(2)
    style.set_corner_radius_all(6)
    style.set_content_margin_all(12)
    popup_panel.add_theme_stylebox_override("panel", style)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 6)

    popup_title = Label.new()
    popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_title.add_theme_font_size_override("font_size", 13)
    popup_title.add_theme_color_override("font_color", theme["neon"])
    vbox.add_child(popup_title)

    popup_stars = Label.new()
    popup_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_stars.add_theme_font_size_override("font_size", 18)
    popup_stars.add_theme_color_override("font_color", Color(1.0, 0.88, 0.2))
    vbox.add_child(popup_stars)

    popup_desc = Label.new()
    popup_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_desc.add_theme_font_size_override("font_size", 9)
    popup_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
    vbox.add_child(popup_desc)

    var btn_row := HBoxContainer.new()
    btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
    btn_row.add_theme_constant_override("separation", 8)

    next_btn = Button.new()
    next_btn.text = "Lanjut >>"
    next_btn.pressed.connect(_on_next_pressed)
    btn_row.add_child(next_btn)

    var retry_btn := Button.new()
    retry_btn.text = "Ulang"
    retry_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("request_level", chapter_num, level_num)
    )
    btn_row.add_child(retry_btn)

    var menu_btn := Button.new()
    menu_btn.text = "Menu"
    menu_btn.pressed.connect(func():
        AudioManager.play_sfx("click")
        emit_signal("request_menu", chapter_num)
    )
    btn_row.add_child(menu_btn)

    vbox.add_child(btn_row)
    popup_panel.add_child(vbox)
    cl.add_child(popup_panel)
    add_child(cl)

func _update_hud(hp_val: int) -> void:
    if not hud_info:
        return
    hud_info.text = "CH %d-%02d %s" % [chapter_num, level_num, theme["name"]]
    hud_hp.text = "HP: %s" % "♥".repeat(maxi(0, hp_val))
    hud_stats.text = "CHIP %d/%d | %.1fs/%.0fs" % [collected_chips, total_chips, elapsed_time, par_time]

func _on_goal_reached(body) -> void:
    if level_finished or level_failed or not body.is_in_group("player"):
        return
    level_finished = true
    AudioManager.play_sfx("win")

    var stars: int = 1
    var chip_ratio: float = 1.0 if total_chips == 0 else float(collected_chips) / float(total_chips)
    if chip_ratio >= 0.8:
        stars += 1
    if elapsed_time <= par_time or not player.took_damage:
        stars += 1

    GameManager.complete_level(chapter_num, level_num, stars)

    popup_panel.visible = true
    next_btn.visible = true
    if chapter_num == 5 and level_num == 20:
        popup_title.text = "TAMAT! KUBAH TERBUKA!"
        popup_desc.text = "Mech-Owl tumbang! Pip meluncur bebas menuju hutan fajar.\nChip: %d/%d | Waktu: %.1fs" % [collected_chips, total_chips, elapsed_time]
        next_btn.visible = false
    else:
        popup_title.text = "LEVEL %d-%02d LULUS!" % [chapter_num, level_num]
        popup_desc.text = "Bio-Chip: %d/%d (80%% = ★2)\nWaktu: %.1fs / %.0fs (Cepat/No Hit = ★3)" % [collected_chips, total_chips, elapsed_time, par_time]
    popup_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)

func _on_player_died() -> void:
    if level_finished or level_failed:
        return
    level_failed = true
    AudioManager.play_sfx("lose")
    popup_panel.visible = true
    popup_title.text = "GAGAL (0 BINTANG)"
    popup_stars.text = "☆☆☆"
    popup_desc.text = "Butuh minimal 1 Bintang untuk lanjut.\nTekan R atau Ulang untuk mencoba lagi."
    next_btn.visible = false

func _on_next_pressed() -> void:
    AudioManager.play_sfx("click")
    if level_num < GameManager.LEVELS_PER_CHAPTER:
        emit_signal("request_level", chapter_num, level_num + 1)
    elif chapter_num < GameManager.TOTAL_CHAPTERS:
        emit_signal("request_level", chapter_num + 1, 1)
    else:
        emit_signal("request_menu", chapter_num)