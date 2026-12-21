class_name LevelScene
extends Node2D

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")
const PlayerScript = preload("res://scripts/player/player.gd")

signal request_menu(chapter: int)
signal request_level(chapter: int, level: int)
signal request_chapter_outro(chapter: int)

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
var debut_panel: PanelContainer
var debut_timer: float = 0.0
var boss_bar: ProgressBar
var popup_panel: PanelContainer
var popup_title: Label
var popup_stars: Label
var popup_desc: Label
var next_btn: Button
var goal_portal: Area2D
var bg_layer: ParallaxNatureBG

# --- Latar Belakang Alam Super Berwarna ---
class ParallaxNatureBG extends Node2D:
    var theme: Dictionary = {}
    var chapter_num: int = 1
    var cam_x: float = 0.0
    var anim_t: float = 0.0
    var trees: Array = []
    var clouds: Array = []

    func init_bg(t: Dictionary, ch: int, seed_val: int) -> void:
        theme = t
        chapter_num = ch
        var rng := RandomNumberGenerator.new()
        rng.seed = seed_val
        for i in range(26):
            trees.append({
                "x": i * 34.0,
                "h": rng.randf_range(46.0, 128.0),
                "r": rng.randf_range(13.0, 25.0),
                "variant": rng.randi_range(0, 2)
            })
        for i in range(10):
            clouds.append({
                "x": i * 74.0,
                "y": rng.randf_range(18.0, 82.0),
                "w": rng.randf_range(34.0, 62.0)
            })

    func _draw() -> void:
        var sky_top: Color = theme["sky_top"]
        var sky_mid: Color = theme["sky_mid"]
        var sky_bot: Color = theme["sky_bot"]
        var neon_col: Color = theme["neon"]
        var acc_col: Color = theme["accent"]
        var acc2_col: Color = theme["accent2"]
        var far_col: Color = theme["hill_far"]
        var mid_col: Color = theme["hill_mid"]

        # Langit 3-warna gradien cerah
        for i in range(14):
            var frac: float = float(i) / 13.0
            var c: Color = sky_top.lerp(sky_mid, frac * 2.0) if frac < 0.5 else sky_mid.lerp(sky_bot, (frac - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        # Pelangi lembut di Chapter 1 (Taman Botani)
        if chapter_num == 1:
            var rx: float = 250.0 - fmod(cam_x * 0.04, 480.0)
            var r_cols: Array = [
                Color(1.0, 0.32, 0.42, 0.20),
                Color(1.0, 0.72, 0.24, 0.20),
                Color(0.32, 0.96, 0.52, 0.20),
                Color(0.32, 0.78, 1.0, 0.20)
            ]
            for idx in range(r_cols.size()):
                draw_arc(Vector2(rx, 225.0), 155.0 - float(idx) * 7.0, PI, TAU, 32, r_cols[idx], 6.0)

        # Pita Aurora 4 Warna di Chapter 5 (Puncak Pinus Aurora)
        if chapter_num == 5:
            for i in range(18):
                var ax: float = float(i) * 28.0
                var wave: float = sin(ax * 0.045 + anim_t * 1.4 + cam_x * 0.004) * 14.0
                draw_rect(Rect2(ax, 20.0 + wave, 30.0, 22.0), Color(0.28, 1.0, 0.76, 0.24))
                draw_rect(Rect2(ax, 34.0 + wave, 30.0, 18.0), Color(0.35, 0.78, 1.0, 0.20))
                draw_rect(Rect2(ax, 46.0 + wave, 30.0, 16.0), Color(0.88, 0.36, 1.0, 0.18))

        # Matahari / Bulan cerah
        var sun_x: float = 390.0 - fmod(cam_x * 0.02, 520.0)
        draw_circle(Vector2(sun_x, 52.0), 30.0, acc2_col * Color(1, 1, 1, 0.24))
        draw_circle(Vector2(sun_x, 52.0), 18.0, Color(1.0, 0.98, 0.86, 0.75))

        # Awan warna-warni melayang
        var cloud_col: Color = sky_bot.lightened(0.28) * Color(1, 1, 1, 0.55)
        for cl in clouds:
            var cx: float = fposmod(float(cl["x"]) - cam_x * 0.07 - anim_t * 4.0, 620.0) - 70.0
            var cy: float = float(cl["y"])
            var cw: float = float(cl["w"])
            draw_circle(Vector2(cx, cy), cw * 0.24, cloud_col)
            draw_circle(Vector2(cx + cw * 0.22, cy - 4.0), cw * 0.28, cloud_col)
            draw_circle(Vector2(cx + cw * 0.48, cy), cw * 0.22, cloud_col)

        # Pegunungan / Bukit lapis belakang
        for i in range(10):
            var hx: float = fposmod(float(i) * 78.0 - cam_x * 0.12, 700.0) - 90.0
            var r: float = 58.0 + float((i * 29) % 34)
            draw_circle(Vector2(hx, 245.0), r, far_col)
            if chapter_num == 2 and i % 3 == 0:
                # Air terjun berkilau di Hutan Hujan Bambu
                draw_rect(Rect2(hx - 6.0, 198.0, 12.0, 72.0), Color(0.55, 0.94, 1.0, 0.55))
                draw_rect(Rect2(hx - 2.0, 198.0, 4.0, 72.0), Color(0.92, 1.0, 1.0, 0.65))

        # Pepohonan & flora warna-warni sesuai musim tiap chapter
        for b in trees:
            var bx: float = float(b["x"])
            var bh: float = float(b["h"])
            var br: float = float(b["r"])
            var variant: int = int(b["variant"])
            var px: float = fposmod(bx - cam_x * 0.28, 740.0) - 80.0
            var py: float = 270.0 - bh

            if chapter_num == 2:
                # Batang bambu hijau limau cerah + daun tropis
                var bam_col: Color = Color(0.24, 0.78, 0.36) if variant != 0 else Color(0.16, 0.64, 0.42)
                draw_rect(Rect2(px, py, 7.0, bh), bam_col)
                draw_rect(Rect2(px + 1.0, py, 2.0, bh), Color(0.65, 1.0, 0.68, 0.45))
                draw_rect(Rect2(px - 1.0, py + 20.0, 9.0, 2.0), far_col)
                draw_rect(Rect2(px - 1.0, py + 44.0, 9.0, 2.0), far_col)
                if variant == 2:
                    draw_circle(Vector2(px + 4.0, py + 8.0), 5.0, acc_col)
            elif chapter_num == 5:
                # Pohon pinus bersalju + cahaya kristal aurora
                draw_rect(Rect2(px - 2.0, py + 24.0, 5.0, bh - 24.0), Color(0.26, 0.18, 0.22))
                var pine_col: Color = Color(0.10, 0.46, 0.48) if variant == 0 else Color(0.14, 0.38, 0.56)
                draw_polygon(PackedVector2Array([Vector2(px, py), Vector2(px - 16.0, py + 26.0), Vector2(px + 16.0, py + 26.0)]), PackedColorArray([pine_col]))
                draw_polygon(PackedVector2Array([Vector2(px, py + 15.0), Vector2(px - 21.0, py + 45.0), Vector2(px + 21.0, py + 45.0)]), PackedColorArray([pine_col]))
                draw_polygon(PackedVector2Array([Vector2(px, py), Vector2(px - 8.0, py + 12.0), Vector2(px + 8.0, py + 12.0)]), PackedColorArray([Color(0.95, 0.99, 1.0, 0.92)]))
            else:
                draw_rect(Rect2(px - 3.0, py + 8.0, 7.0, bh - 8.0), Color(0.32, 0.19, 0.14))
                var crown_col: Color = mid_col
                if variant == 1:
                    crown_col = acc_col
                elif variant == 2:
                    crown_col = acc2_col
                draw_circle(Vector2(px, py + 6.0), br, crown_col * Color(0.95, 0.95, 0.95, 0.9))
                draw_circle(Vector2(px + br * 0.55, py + 12.0), br * 0.72, crown_col.lightened(0.16))
                if chapter_num == 4 and variant == 0:
                    # Jamur raksasa bercahaya di latar Hutan Jamur
                    draw_rect(Rect2(px - 4.0, 244.0, 8.0, 26.0), Color(0.94, 0.90, 0.82))
                    draw_circle(Vector2(px, 242.0), 13.0, neon_col * Color(1, 1, 1, 0.85))
                    draw_circle(Vector2(px - 4.0, 239.0), 3.0, Color.WHITE)

# --- Proyektil Musuh Penembak & Boss ---
class EnemyProjectile extends Area2D:
    var vel: Vector2 = Vector2.ZERO
    var proj_color: Color = Color(1.0, 0.4, 0.7)
    var life: float = 3.0

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 3
        var col := CollisionShape2D.new()
        var s := CircleShape2D.new()
        s.radius = 3.5
        col.shape = s
        add_child(col)
        var spr := Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_projectile_texture(proj_color)
        spr.modulate = Color(1.25, 1.25, 1.25)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        position += vel * delta
        life -= delta
        if life <= 0.0:
            queue_free()

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)
            queue_free()
        else:
            queue_free()

# --- 1. Musuh Patroli Darat (Lv 1+) ---
class GroundPatrolEnemy extends Area2D:
    var enemy_id: String = "c1_bee"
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
        s.size = Vector2(12, 9)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        spr.scale = Vector2(1.15, 1.15)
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
                body.bounce(-260.0)
                AudioManager.play_sfx("stomp")
                queue_free()
            else:
                body.apply_damage(1)

# --- 2. Rintangan Duri / Bahaya Statis (Lv 4+, Tidak Bisa Diinjak) ---
class StaticHazard extends Area2D:
    var enemy_id: String = "c1_rose"
    var spr: Sprite2D
    var t: float = 0.0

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
        spr.texture = art.create_enemy_texture(enemy_id)
        spr.scale = Vector2(1.25, 1.25)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        t += delta
        spr.scale.y = 1.25 + sin(t * 4.0) * 0.06

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)

# --- 3. Musuh Pelompat / Penyergap Vertikal (Lv 8+) ---
class HopperEnemy extends Area2D:
    var enemy_id: String = "c1_frog"
    var base_y: float = 0.0
    var min_x: float = 0.0
    var max_x: float = 0.0
    var dir: float = 1.0
    var vy: float = 0.0
    var hop_timer: float = 1.0
    var hop_interval: float = 1.45
    var spr: Sprite2D

    func _ready() -> void:
        base_y = position.y
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(12, 10)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        spr.scale = Vector2(1.2, 1.2)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        if position.y >= base_y and vy >= 0.0:
            position.y = base_y
            vy = 0.0
            hop_timer -= delta
            if hop_timer <= 0.0:
                vy = -195.0
                hop_timer = hop_interval
        else:
            vy += 520.0 * delta
            position.y += vy * delta
            position.x += dir * 32.0 * delta
            if position.x >= max_x:
                dir = -1.0
            elif position.x <= min_x:
                dir = 1.0
            spr.flip_h = dir < 0

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0:
                body.bounce(-265.0)
                AudioManager.play_sfx("stomp")
                queue_free()
            else:
                body.apply_damage(1)

# --- 4. Musuh Terbang Bergelombang di Udara (Lv 12+) ---
class AirSineEnemy extends Area2D:
    var enemy_id: String = "c1_beetle"
    var origin_pos: Vector2 = Vector2.ZERO
    var amp_x: float = 28.0
    var amp_y: float = 18.0
    var speed: float = 2.2
    var phase: float = 0.0
    var spr: Sprite2D

    func _ready() -> void:
        origin_pos = position
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(12, 9)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        spr.scale = Vector2(1.2, 1.2)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        var prev_x: float = position.x
        phase += delta * speed
        position.x = origin_pos.x + sin(phase) * amp_x
        position.y = origin_pos.y + cos(phase * 1.6) * amp_y
        spr.flip_h = position.x < prev_x

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0:
                body.bounce(-275.0)
                AudioManager.play_sfx("stomp")
                queue_free()
            else:
                body.apply_damage(1)

# --- 5. Musuh Penembak Proyektil (Lv 16+) ---
class ShooterEnemy extends Area2D:
    var enemy_id: String = "c1_flower"
    var proj_color: Color = Color(1.0, 0.4, 0.7)
    var fire_interval: float = 2.1
    var fire_timer: float = 1.4
    var spr: Sprite2D

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(13, 11)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        spr.scale = Vector2(1.25, 1.25)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        fire_timer -= delta
        if fire_timer > 0.0:
            return
        var players: Array = get_tree().get_nodes_in_group("player")
        if players.is_empty():
            return
        var p: Node2D = players[0]
        var dist: float = global_position.distance_to(p.global_position)
        if dist < 240.0:
            fire_timer = fire_interval
            var dir_x: float = -1.0 if p.global_position.x < global_position.x else 1.0
            spr.flip_h = dir_x < 0
            var proj := EnemyProjectile.new()
            proj.position = position + Vector2(dir_x * 9.0, -2.0)
            proj.vel = Vector2(dir_x * 110.0, -8.0)
            proj.proj_color = proj_color
            get_parent().add_child(proj)
            AudioManager.play_sfx("shoot")

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            if body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0:
                body.bounce(-265.0)
                AudioManager.play_sfx("stomp")
                queue_free()
            else:
                body.apply_damage(1)

# --- Boss Akhir Burung Hantu Badai (Chapter 5 Level 20) ---
class StormOwlBoss extends Area2D:
    signal hp_changed(hp: int, max_hp: int)
    signal defeated

    var hp: int = 6
    var max_hp: int = 6
    var t: float = 0.0
    var hurt_cd: float = 0.0
    var shot_cd: float = 2.2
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
        spr.scale = Vector2(1.45, 1.45)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        t += delta * (1.2 + float(max_hp - hp) * 0.22)
        if hurt_cd > 0.0:
            hurt_cd -= delta
            spr.modulate = Color(1.9, 0.5, 0.5)
        else:
            spr.modulate = Color.WHITE
        position.x = center_x + sin(t * 1.4) * 155.0
        position.y = 92.0 + sin(t * 2.8) * 46.0

        shot_cd -= delta
        if shot_cd <= 0.0:
            shot_cd = maxf(1.2, 2.3 - float(max_hp - hp) * 0.18)
            for vx in [-58.0, 0.0, 58.0]:
                var proj := EnemyProjectile.new()
                proj.position = position + Vector2(0.0, 12.0)
                proj.vel = Vector2(vx, 96.0)
                proj.proj_color = Color(0.55, 0.96, 1.0)
                get_parent().add_child(proj)
            AudioManager.play_sfx("shoot")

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
        bg_layer.anim_t += delta
        bg_layer.queue_redraw()

    if debut_panel and debut_timer > 0.0:
        debut_timer -= delta
        if debut_timer <= 0.0:
            debut_panel.visible = false

    if Input.is_action_just_pressed("restart_level"):
        AudioManager.play_sfx("click")
        emit_signal("request_level", chapter_num, level_num)
        return
    if Input.is_action_just_pressed("back_menu"):
        AudioManager.play_sfx("click")
        emit_signal("request_menu", chapter_num)
        return

    if not level_finished and not level_failed:
        elapsed_time += delta
        _update_hud(player.hp)

func _setup_environment() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_CANVAS
    env.glow_enabled = true
    env.glow_intensity = 0.40
    env.glow_bloom = 0.16
    env.glow_hdr_threshold = 0.95
    env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
    we.environment = env
    add_child(we)

func _setup_background() -> void:
    var cl := CanvasLayer.new()
    cl.layer = -10
    bg_layer = ParallaxNatureBG.new()
    bg_layer.init_bg(theme, chapter_num, chapter_num * 100 + level_num)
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
    p.lifetime = 3.5
    var wtype: String = str(theme["weather"])
    match wtype:
        "rain":
            p.direction = Vector2(-0.35, 1.0)
            p.initial_velocity_min = 155.0
            p.initial_velocity_max = 210.0
            p.scale_amount_min = 1.5
            p.scale_amount_max = 2.0
            p.color = Color(0.68, 0.95, 1.0, 0.62)
        "snow":
            p.direction = Vector2(-0.35, 1.0)
            p.initial_velocity_min = 40.0
            p.initial_velocity_max = 75.0
            p.scale_amount_min = 1.6
            p.scale_amount_max = 2.8
            p.color = Color(0.95, 0.99, 1.0, 0.85)
        "leaves":
            p.direction = Vector2(0.45, 1.0)
            p.initial_velocity_min = 35.0
            p.initial_velocity_max = 65.0
            p.scale_amount_min = 2.2
            p.scale_amount_max = 3.4
            p.color = Color(1.0, 0.48, 0.18, 0.88)
        "petals":
            p.direction = Vector2(-0.25, 1.0)
            p.initial_velocity_min = 25.0
            p.initial_velocity_max = 50.0
            p.scale_amount_min = 2.0
            p.scale_amount_max = 3.0
            p.color = Color(1.0, 0.66, 0.84, 0.85)
        _:
            p.position = Vector2(240, 140)
            p.emission_rect_extents = Vector2(250, 120)
            p.direction = Vector2(0.2, -0.5)
            p.spread = 180.0
            p.initial_velocity_min = 8.0
            p.initial_velocity_max = 22.0
            p.gravity = Vector2.ZERO
            p.color = Color(1.0, 0.92, 0.38, 0.78)
    cl.add_child(p)
    add_child(cl)

func _add_platform_decorations(x: float, y: float, w: float, rng: RandomNumberGenerator) -> void:
    var count: int = clampi(int(w / 26.0), 1, 5)
    var decor_kind: String = "flower"
    if chapter_num == 4:
        decor_kind = "mushroom"
    elif chapter_num == 5:
        decor_kind = "crystal"

    for i in range(count):
        var dx: float = x + 10.0 + float(i) * (w - 20.0) / float(maxi(1, count)) + rng.randf_range(-4.0, 4.0)
        var c1: Color = theme["accent"] if (i % 2 == 0) else theme["accent2"]
        var c2: Color = theme["neon"] if (i % 3 == 0) else Color(1.0, 0.96, 0.72)
        var spr := Sprite2D.new()
        var kind: String = decor_kind if (rng.randf() < 0.72) else "tuft"
        spr.texture = PixelArtLib.create_decor_texture(kind, c1, c2)
        spr.position = Vector2(dx, y - 3.0)
        spr.scale = Vector2(1.25, 1.25)
        spr.z_index = -1
        add_child(spr)

func _add_platform(x: float, y: float, w: float, h: float, is_ice: bool = false, rng: RandomNumberGenerator = null) -> void:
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
    tr.texture = PixelArtLib.create_tile_texture(theme["tile_base"], theme["tile_edge"], theme["accent2"])
    tr.stretch_mode = TextureRect.STRETCH_TILE
    tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    tr.position = Vector2(-w * 0.5, -h * 0.5)
    tr.size = Vector2(w, h)
    body.add_child(tr)
    add_child(body)

    if rng != null and w >= 40.0:
        _add_platform_decorations(x, y, w, rng)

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
    bg.color = theme["neon"] * Color(1, 1, 1, 0.16)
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
    pt.color = theme["neon"] * Color(1.15, 1.15, 1.15, 0.78)
    area.add_child(pt)

    var force := Vector2(0, -980.0)
    area.body_entered.connect(_on_wind_enter.bind(force))
    area.body_exited.connect(_on_wind_exit.bind(force))
    add_child(area)

func _on_wind_enter(b, force: Vector2) -> void:
    if b.is_in_group("player"):
        b.add_wind(force)

func _on_wind_exit(b, force: Vector2) -> void:
    if b.is_in_group("player"):
        b.remove_wind(force)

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

    var stem := ColorRect.new()
    stem.size = Vector2(8, 5)
    stem.position = Vector2(-4, 0)
    stem.color = Color(0.95, 0.90, 0.78)
    area.add_child(stem)

    var cap := ColorRect.new()
    cap.size = Vector2(22, 6)
    cap.position = Vector2(-11, -4)
    cap.color = theme["accent"] * Color(1.25, 1.25, 1.25, 1.0)
    area.add_child(cap)

    area.body_entered.connect(_on_bounce_hit)
    add_child(area)

func _on_bounce_hit(b) -> void:
    if b.is_in_group("player"):
        b.bounce(-370.0)
        AudioManager.play_sfx("bounce")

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
    spr.modulate = Color(1.2, 1.2, 1.2)
    area.add_child(spr)

    area.body_entered.connect(_on_chip_pickup.bind(area))
    add_child(area)

func _on_chip_pickup(b, chip_node: Area2D) -> void:
    if b.is_in_group("player"):
        collected_chips += 1
        AudioManager.play_sfx("chip")
        chip_node.queue_free()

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
    spr.modulate = Color(1.25, 1.25, 1.25)
    goal_portal.add_child(spr)

    goal_portal.body_entered.connect(_on_goal_reached)
    add_child(goal_portal)

func _spawn_enemy_by_def(edef: Dictionary, plat_x: float, plat_y: float, plat_w: float, gap_mid_x: float, gap_y: float) -> void:
    var kind: String = str(edef["kind"])
    var eid: String = str(edef["id"])

    if kind == "patrol":
        var e := GroundPatrolEnemy.new()
        e.enemy_id = eid
        e.position = Vector2(plat_x + plat_w * 0.5, plat_y - 7.0)
        e.min_x = plat_x + 14.0
        e.max_x = plat_x + plat_w - 14.0
        e.speed = 34.0 + float(chapter_num) * 8.0 + float(level_num) * 1.1
        add_child(e)
    elif kind == "hazard":
        var h := StaticHazard.new()
        h.enemy_id = eid
        h.position = Vector2(plat_x + plat_w * 0.52, plat_y - 5.0)
        add_child(h)
    elif kind == "hopper":
        var hp := HopperEnemy.new()
        hp.enemy_id = eid
        hp.position = Vector2(plat_x + plat_w * 0.5, plat_y - 7.0)
        hp.min_x = plat_x + 16.0
        hp.max_x = plat_x + plat_w - 16.0
        hp.hop_interval = maxf(0.85, 1.55 - float(chapter_num) * 0.1)
        add_child(hp)
    elif kind == "air":
        var a := AirSineEnemy.new()
        a.enemy_id = eid
        a.position = Vector2(gap_mid_x, gap_y - 26.0)
        a.amp_x = 24.0 + float(chapter_num) * 3.0
        a.amp_y = 14.0 + float(chapter_num) * 2.0
        a.speed = 1.9 + float(chapter_num) * 0.18 + float(level_num) * 0.03
        add_child(a)
    elif kind == "shooter":
        var sh := ShooterEnemy.new()
        sh.enemy_id = eid
        sh.position = Vector2(plat_x + plat_w - 22.0, plat_y - 8.0)
        sh.proj_color = Color.from_string(str(edef.get("proj_col", "#ff62b0")), Color(1.0, 0.4, 0.7))
        sh.fire_interval = maxf(1.35, 2.35 - float(chapter_num) * 0.14)
        add_child(sh)

func _build_procedural_level() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = chapter_num * 10000 + level_num * 137

    var unlocked_enemies: Array = GameManager.get_unlocked_enemies(chapter_num, level_num)
    var debut_enemy: Dictionary = GameManager.get_debut_enemy(chapter_num, level_num)
    var debut_placed: bool = false

    var segments: int = 7 + int(float(level_num) * 0.55) + chapter_num
    par_time = 25.0 + float(segments) * 2.3

    _add_platform(0, 190, 114, 96, false, rng)
    var cur_x: float = 114.0
    var cur_y: float = 190.0

    for i in range(segments):
        var max_gap: float = minf(122.0, 52.0 + float(chapter_num) * 9.0 + float(level_num) * 2.0)
        var gap: float = rng.randf_range(40.0, max_gap)
        var dy: float = rng.randf_range(-34.0, 44.0)
        var next_y: float = clampf(cur_y + dy, 78.0, 212.0)
        var plat_w: float = rng.randf_range(76.0, 134.0)
        var next_x: float = cur_x + gap

        if gap > 72.0 or (next_y < cur_y - 26.0):
            if chapter_num == 3 or chapter_num == 4 or (rng.randf() < 0.35 and chapter_num != 1):
                _add_bounce_pad(cur_x - 16.0, cur_y - 3.0)
            else:
                _add_updraft(cur_x + gap * 0.2, minf(cur_y, next_y) - 30.0, maxf(30.0, gap * 0.6), 190.0)

        if rng.randf() < 0.75:
            _add_chip(Vector2(cur_x + gap * 0.5, minf(cur_y, next_y) - 22.0))

        var is_ice: bool = (chapter_num == 5 and rng.randf() < 0.45)
        _add_platform(next_x, next_y, plat_w, 290.0 - next_y, is_ice, rng)

        if rng.randf() < 0.78:
            _add_chip(Vector2(next_x + plat_w * 0.5, next_y - 18.0))

        # Spawn musuh/rintangan berkala dari 5 musuh khas chapter yang sudah terbuka
        var spawn_chance: float = minf(0.88, 0.42 + float(chapter_num) * 0.06 + float(level_num) * 0.018)
        if not unlocked_enemies.is_empty() and plat_w >= 78.0:
            if not debut_enemy.is_empty() and not debut_placed and i >= 1:
                # Pastikan musuh yang baru terbuka di level ini pasti muncul lebih awal
                _spawn_enemy_by_def(debut_enemy, next_x, next_y, plat_w, cur_x + gap * 0.5, minf(cur_y, next_y))
                debut_placed = true
            elif rng.randf() < spawn_chance:
                var pick_idx: int = rng.randi_range(0, unlocked_enemies.size() - 1)
                var chosen: Dictionary = unlocked_enemies[pick_idx]
                _spawn_enemy_by_def(chosen, next_x, next_y, plat_w, cur_x + gap * 0.5, minf(cur_y, next_y))

        cur_x = next_x + plat_w
        cur_y = next_y

    var end_x: float = cur_x + 54.0
    var end_y: float = clampf(cur_y, 110.0, 195.0)
    _add_updraft(cur_x + 10.0, end_y - 20.0, 34.0, 160.0)
    _add_platform(end_x, end_y, 112.0, 290.0 - end_y, false, rng)
    _add_chip(Vector2(end_x + 32.0, end_y - 18.0))
    _add_goal(Vector2(end_x + 78.0, end_y - 18.0), true)

    player.cam.limit_right = int(end_x + 140.0)

func _build_boss_arena() -> void:
    par_time = 85.0
    player.cam.limit_right = 480
    var rng := RandomNumberGenerator.new()
    rng.seed = 520

    _add_platform(0, 224, 480, 56, true, rng)
    _add_platform(0, 0, 16, 224, true)
    _add_platform(464, 0, 16, 224, true)

    _add_platform(56, 156, 84, 14, false, rng)
    _add_platform(340, 156, 84, 14, false, rng)
    _add_platform(190, 116, 100, 14, false, rng)
    _add_updraft(148, 45, 34, 175)
    _add_updraft(298, 45, 34, 175)
    _add_bounce_pad(38, 221)
    _add_bounce_pad(442, 221)

    for cx in [98.0, 240.0, 382.0, 165.0, 315.0]:
        _add_chip(Vector2(cx, 88.0))

    _add_goal(Vector2(240, 206), false)

    var boss := StormOwlBoss.new()
    boss.position = Vector2(240, 85)
    boss.hp_changed.connect(_on_boss_hp_changed)
    boss.defeated.connect(_on_boss_defeated)
    add_child(boss)

func _on_boss_hp_changed(hp: int, max_hp: int) -> void:
    if boss_bar:
        boss_bar.value = hp
        boss_bar.max_value = max_hp

func _on_boss_defeated() -> void:
    if boss_bar:
        boss_bar.visible = false
    AudioManager.play_sfx("win")
    goal_portal.visible = true
    goal_portal.monitoring = true

func _setup_hud() -> void:
    var cl := CanvasLayer.new()
    cl.layer = 10

    var top_bar := HBoxContainer.new()
    top_bar.position = Vector2(8, 6)
    top_bar.size = Vector2(464, 24)
    top_bar.add_theme_constant_override("separation", 10)

    hud_info = Label.new()
    hud_info.add_theme_font_size_override("font_size", 10)
    hud_info.add_theme_color_override("font_color", theme["neon"])
    hud_info.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
    hud_info.add_theme_constant_override("shadow_offset_x", 1)
    hud_info.add_theme_constant_override("shadow_offset_y", 1)
    top_bar.add_child(hud_info)

    hud_hp = Label.new()
    hud_hp.add_theme_font_size_override("font_size", 10)
    hud_hp.add_theme_color_override("font_color", Color(1.0, 0.30, 0.52))
    hud_hp.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
    hud_hp.add_theme_constant_override("shadow_offset_x", 1)
    hud_hp.add_theme_constant_override("shadow_offset_y", 1)
    top_bar.add_child(hud_hp)

    hud_stats = Label.new()
    hud_stats.add_theme_font_size_override("font_size", 10)
    hud_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hud_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hud_stats.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
    hud_stats.add_theme_constant_override("shadow_offset_x", 1)
    hud_stats.add_theme_constant_override("shadow_offset_y", 1)
    top_bar.add_child(hud_stats)
    cl.add_child(top_bar)

    # Banner Notifikasi Musuh Baru (Muncul di Lv 1, 4, 8, 12, 16)
    var debut: Dictionary = GameManager.get_debut_enemy(chapter_num, level_num)
    if not debut.is_empty():
        debut_panel = PanelContainer.new()
        debut_panel.position = Vector2(72, 26)
        debut_panel.size = Vector2(336, 26)
        var dst := StyleBoxFlat.new()
        dst.bg_color = Color(0.06, 0.08, 0.14, 0.88)
        dst.border_color = theme["accent2"]
        dst.set_border_width_all(1)
        dst.set_corner_radius_all(5)
        dst.set_content_margin_all(4)
        debut_panel.add_theme_stylebox_override("panel", dst)

        var dlbl := Label.new()
        var active_count: int = GameManager.get_unlocked_enemies(chapter_num, level_num).size()
        dlbl.text = "⚠ RINTANGAN BARU (%d/5): %s — %s" % [active_count, str(debut["name"]), str(debut["tip"])]
        dlbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
        dlbl.add_theme_font_size_override("font_size", 8)
        dlbl.add_theme_color_override("font_color", Color(1.0, 0.94, 0.45))
        debut_panel.add_child(dlbl)
        cl.add_child(debut_panel)
        debut_timer = 5.0

    var hint := Label.new()
    var unlocked_n: int = GameManager.get_unlocked_enemies(chapter_num, level_num).size()
    hint.text = "A/D: Lari | TAHAN SPASI: Meluncur | Musuh Aktif: %d/5 | R: Ulang | ESC: Menu" % unlocked_n
    hint.position = Vector2(8, 254)
    hint.add_theme_font_size_override("font_size", 8)
    hint.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.86))
    hint.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
    hint.add_theme_constant_override("shadow_offset_x", 1)
    hint.add_theme_constant_override("shadow_offset_y", 1)
    cl.add_child(hint)

    if chapter_num == 5 and level_num == 20:
        boss_bar = ProgressBar.new()
        boss_bar.position = Vector2(140, 24)
        boss_bar.size = Vector2(200, 12)
        boss_bar.max_value = 6
        boss_bar.value = 6
        boss_bar.show_percentage = false
        cl.add_child(boss_bar)

    popup_panel = PanelContainer.new()
    popup_panel.visible = false
    popup_panel.position = Vector2(120, 56)
    popup_panel.size = Vector2(240, 152)

    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.05, 0.08, 0.12, 0.94)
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
    popup_title.add_theme_font_size_override("font_size", 12)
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
    retry_btn.pressed.connect(_on_retry_pressed)
    btn_row.add_child(retry_btn)

    var menu_btn := Button.new()
    menu_btn.text = "Menu"
    menu_btn.pressed.connect(_on_menu_pressed)
    btn_row.add_child(menu_btn)

    vbox.add_child(btn_row)
    popup_panel.add_child(vbox)
    cl.add_child(popup_panel)
    add_child(cl)

func _on_retry_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_level", chapter_num, level_num)

func _on_menu_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_menu", chapter_num)

func _update_hud(hp_val: int) -> void:
    if not hud_info:
        return
    hud_info.text = "CH %d-%02d %s" % [chapter_num, level_num, theme["name"]]
    hud_hp.text = "HP: %s" % "♥".repeat(maxi(0, hp_val))
    hud_stats.text = "NEKTAR %d/%d | %.1fs/%.0fs" % [collected_chips, total_chips, elapsed_time, par_time]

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
    if level_num == GameManager.LEVELS_PER_CHAPTER:
        popup_title.text = "CHAPTER %d SELESAI!" % chapter_num
        popup_desc.text = "Nektar: %d/%d | Waktu: %.1fs\nLanjutkan ke cerita akhir chapter!" % [collected_chips, total_chips, elapsed_time]
        next_btn.text = "Cerita Akhir ▶"
    else:
        popup_title.text = "LEVEL %d-%02d LULUS!" % [chapter_num, level_num]
        popup_desc.text = "Nektar: %d/%d (80%% = ★2)\nWaktu: %.1fs / %.0fs (Cepat/No Hit = ★3)" % [collected_chips, total_chips, elapsed_time, par_time]
        next_btn.text = "Lanjut >>"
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
    if level_num == GameManager.LEVELS_PER_CHAPTER:
        emit_signal("request_chapter_outro", chapter_num)
    else:
        emit_signal("request_level", chapter_num, level_num + 1)