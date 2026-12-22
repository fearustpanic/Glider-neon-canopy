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

var needs_key: bool = false
var has_key: bool = false
var combo_count: int = 0
var combo_timer: float = 0.0

var hud_info: Label
var hud_hp: Label
var hud_stats: Label
var hud_dash: Label
var hud_key: Label
var hud_combo: Label
var stamina_bar: ProgressBar
var debut_panel: PanelContainer
var debut_lbl: Label
var debut_timer: float = 0.0
var boss_bar: ProgressBar
var popup_panel: PanelContainer
var popup_title: Label
var popup_stars: Label
var popup_desc: Label
var next_btn: Button
var goal_portal: Area2D
var goal_sprite: Sprite2D
var goal_lock_lbl: Label
var bg_layer: ParallaxNatureBG
var mobile_layer: CanvasLayer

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

        for i in range(14):
            var frac: float = float(i) / 13.0
            var c: Color = sky_top.lerp(sky_mid, frac * 2.0) if frac < 0.5 else sky_mid.lerp(sky_bot, (frac - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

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

        if chapter_num == 5:
            for i in range(18):
                var ax: float = float(i) * 28.0
                var wave: float = sin(ax * 0.045 + anim_t * 1.4 + cam_x * 0.004) * 14.0
                draw_rect(Rect2(ax, 20.0 + wave, 30.0, 22.0), Color(0.28, 1.0, 0.76, 0.24))
                draw_rect(Rect2(ax, 34.0 + wave, 30.0, 18.0), Color(0.35, 0.78, 1.0, 0.20))
                draw_rect(Rect2(ax, 46.0 + wave, 30.0, 16.0), Color(0.88, 0.36, 1.0, 0.18))

        var sun_x: float = 390.0 - fmod(cam_x * 0.02, 520.0)
        draw_circle(Vector2(sun_x, 52.0), 30.0, acc2_col * Color(1, 1, 1, 0.24))
        draw_circle(Vector2(sun_x, 52.0), 18.0, Color(1.0, 0.98, 0.86, 0.75))

        var cloud_col: Color = sky_bot.lightened(0.28) * Color(1, 1, 1, 0.55)
        for cl in clouds:
            var cx: float = fposmod(float(cl["x"]) - cam_x * 0.07 - anim_t * 4.0, 620.0) - 70.0
            var cy: float = float(cl["y"])
            var cw: float = float(cl["w"])
            draw_circle(Vector2(cx, cy), cw * 0.24, cloud_col)
            draw_circle(Vector2(cx + cw * 0.22, cy - 4.0), cw * 0.28, cloud_col)
            draw_circle(Vector2(cx + cw * 0.48, cy), cw * 0.22, cloud_col)

        for i in range(10):
            var hx: float = fposmod(float(i) * 78.0 - cam_x * 0.12, 700.0) - 90.0
            var r: float = 58.0 + float((i * 29) % 34)
            draw_circle(Vector2(hx, 245.0), r, far_col)
            if chapter_num == 2 and i % 3 == 0:
                draw_rect(Rect2(hx - 6.0, 198.0, 12.0, 72.0), Color(0.55, 0.94, 1.0, 0.55))
                draw_rect(Rect2(hx - 2.0, 198.0, 4.0, 72.0), Color(0.92, 1.0, 1.0, 0.65))

        for b in trees:
            var bx: float = float(b["x"])
            var bh: float = float(b["h"])
            var br: float = float(b["r"])
            var variant: int = int(b["variant"])
            var px: float = fposmod(bx - cam_x * 0.28, 740.0) - 80.0
            var py: float = 270.0 - bh

            if chapter_num == 2:
                var bam_col: Color = Color(0.24, 0.78, 0.36) if variant != 0 else Color(0.16, 0.64, 0.42)
                draw_rect(Rect2(px, py, 7.0, bh), bam_col)
                draw_rect(Rect2(px + 1.0, py, 2.0, bh), Color(0.65, 1.0, 0.68, 0.45))
                draw_rect(Rect2(px - 1.0, py + 20.0, 9.0, 2.0), far_col)
                draw_rect(Rect2(px - 1.0, py + 44.0, 9.0, 2.0), far_col)
                if variant == 2:
                    draw_circle(Vector2(px + 4.0, py + 8.0), 5.0, acc_col)
            elif chapter_num == 5:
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
                    draw_rect(Rect2(px - 4.0, 244.0, 8.0, 26.0), Color(0.94, 0.90, 0.82))
                    draw_circle(Vector2(px, 242.0), 13.0, neon_col * Color(1, 1, 1, 0.85))
                    draw_circle(Vector2(px - 4.0, 239.0), 3.0, Color.WHITE)

# --- RINTANGAN BARU 1: Platform Bergerak (Moving Canopy) ---
class MovingPlatform extends AnimatableBody2D:
    var start_pos: Vector2 = Vector2.ZERO
    var move_offset: Vector2 = Vector2(36, 0)
    var move_speed: float = 1.6
    var plat_size: Vector2 = Vector2(56, 12)
    var base_col: Color = Color(0.35, 0.25, 0.18)
    var edge_col: Color = Color(0.35, 0.92, 0.55)
    var t: float = 0.0

    func _ready() -> void:
        start_pos = position
        collision_layer = 1
        sync_to_physics = true

        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = plat_size
        col.shape = s
        add_child(col)

        var tr := TextureRect.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        tr.texture = art.create_tile_texture(base_col, edge_col, Color(1.0, 0.9, 0.3))
        tr.stretch_mode = TextureRect.STRETCH_TILE
        tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
        tr.position = -plat_size * 0.5
        tr.size = plat_size
        add_child(tr)

        var glow := ColorRect.new()
        glow.size = Vector2(plat_size.x, 2.0)
        glow.position = Vector2(-plat_size.x * 0.5, plat_size.y * 0.5 - 2.0)
        glow.color = edge_col * Color(1.2, 1.2, 1.2, 0.9)
        add_child(glow)

    func _physics_process(delta: float) -> void:
        t += delta * move_speed
        position = start_pos + move_offset * sin(t)

# --- RINTANGAN BARU 2: Ranting Rapuh (Crumbling Branch) ---
class CrumblingPlatform extends StaticBody2D:
    var plat_size: Vector2 = Vector2(48, 12)
    var base_col: Color = Color(0.4, 0.25, 0.15)
    var col_shape: CollisionShape2D
    var visual: TextureRect
    var state: String = "solid"
    var timer: float = 0.0

    func _ready() -> void:
        collision_layer = 1
        col_shape = CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = plat_size
        col_shape.shape = s
        add_child(col_shape)

        visual = TextureRect.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        visual.texture = art.create_crumble_texture(base_col)
        visual.stretch_mode = TextureRect.STRETCH_TILE
        visual.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
        visual.position = -plat_size * 0.5
        visual.size = plat_size
        add_child(visual)

        var sensor := Area2D.new()
        sensor.collision_layer = 4
        sensor.collision_mask = 2
        var sc := CollisionShape2D.new()
        var ss := RectangleShape2D.new()
        ss.size = Vector2(plat_size.x - 4.0, 6.0)
        sc.shape = ss
        sc.position = Vector2(0.0, -plat_size.y * 0.5 - 2.0)
        sensor.add_child(sc)
        sensor.body_entered.connect(_on_step)
        add_child(sensor)

    func _on_step(body) -> void:
        if state != "solid" or not body.is_in_group("player"):
            return
        if body.is_diving:
            # Dive Smash langsung menghancurkan ranting rapuh seketika!
            state = "broken"
            timer = 2.8
            col_shape.set_deferred("disabled", true)
            visual.modulate.a = 0.18
            AudioManager.play_sfx("crumble")
        else:
            state = "shaking"
            timer = 0.55
            AudioManager.play_sfx("crumble")

    func _process(delta: float) -> void:
        if state == "shaking":
            timer -= delta
            visual.position = -plat_size * 0.5 + Vector2(randf_range(-1.8, 1.8), randf_range(-1.0, 1.0))
            if timer <= 0.0:
                state = "broken"
                timer = 2.8
                col_shape.disabled = true
                visual.position = -plat_size * 0.5
                visual.modulate.a = 0.18
        elif state == "broken":
            timer -= delta
            if timer <= 0.0:
                state = "solid"
                col_shape.disabled = false
                visual.modulate.a = 1.0

# --- RINTANGAN BARU 3: Cincin Angin Boost (Wind Ring) ---
class WindBoostRing extends Area2D:
    var neon_col: Color = Color(0.35, 1.0, 0.85)
    var boost_vec: Vector2 = Vector2(248.0, -148.0)
    var cooldown: float = 0.0
    var spr: Sprite2D
    var t: float = 0.0

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := CircleShape2D.new()
        s.radius = 12.0
        col.shape = s
        add_child(col)

        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_wind_ring_texture(neon_col)
        spr.scale = Vector2(1.8, 1.8)
        spr.modulate = Color(1.3, 1.3, 1.3)
        add_child(spr)
        body_entered.connect(_on_pass)

    func _process(delta: float) -> void:
        t += delta
        spr.scale = Vector2(1.8 + sin(t * 5.0) * 0.14, 1.8 + cos(t * 5.0) * 0.14)
        if cooldown > 0.0:
            cooldown -= delta
            spr.modulate.a = 0.4
        else:
            spr.modulate.a = 1.0

    func _on_pass(body) -> void:
        if cooldown > 0.0 or not body.is_in_group("player"):
            return
        cooldown = 0.75
        body.boost_ring(boost_vec)
        AudioManager.play_sfx("ring")
        if get_parent() and get_parent().has_method("register_combo"):
            get_parent().register_combo()

# --- RINTANGAN BARU 4: Pendulum Sulur Berduri (Swinging Vine Hazard) ---
class SwingingVineHazard extends Node2D:
    var vine_length: float = 68.0
    var max_angle: float = 0.85
    var swing_speed: float = 2.2
    var acc_col: Color = Color(1.0, 0.35, 0.55)
    var t: float = 0.0
    var tip_pos: Vector2 = Vector2(0, 68)
    var tip_area: Area2D

    func _ready() -> void:
        tip_area = Area2D.new()
        tip_area.collision_layer = 4
        tip_area.collision_mask = 2
        var col := CollisionShape2D.new()
        var s := CircleShape2D.new()
        s.radius = 6.5
        col.shape = s
        tip_area.add_child(col)

        var spr := Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_spike_ball_texture(acc_col)
        spr.scale = Vector2(1.25, 1.25)
        tip_area.add_child(spr)
        tip_area.body_entered.connect(_on_hit)
        add_child(tip_area)

    func _process(delta: float) -> void:
        t += delta * swing_speed
        var ang: float = sin(t) * max_angle
        tip_pos = Vector2(sin(ang) * vine_length, cos(ang) * vine_length)
        tip_area.position = tip_pos
        queue_redraw()

    func _draw() -> void:
        draw_circle(Vector2.ZERO, 3.0, Color(0.2, 0.65, 0.25))
        draw_line(Vector2.ZERO, tip_pos, Color(0.28, 0.82, 0.36), 2.0)

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)

# --- Proyektil Musuh (Bisa Dihancurkan dengan Dash!) ---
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
            if body.is_dashing():
                AudioManager.play_sfx("stomp")
                if get_parent() and get_parent().has_method("register_combo"):
                    get_parent().register_combo()
                queue_free()
            else:
                body.apply_damage(1)
                queue_free()
        else:
            queue_free()

# --- 1. Musuh Patroli Darat ---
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
        s.size = Vector2(14, 12)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        var ts: Vector2 = spr.texture.get_size()
        var sc: float = 1.0 if maxf(ts.x, ts.y) >= 15.0 else 1.2
        spr.scale = Vector2(sc, sc)
        spr.position.y = (12.0 - ts.y * sc) * 0.5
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
            var stomp: bool = body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0
            if body.is_attacking() or stomp:
                if not body.is_dashing():
                    body.bounce(-280.0 if body.is_diving else -260.0)
                else:
                    body.refill_air_abilities()
                AudioManager.play_sfx("stomp")
                if get_parent() and get_parent().has_method("register_combo"):
                    get_parent().register_combo()
                queue_free()
            else:
                body.apply_damage(1)

# --- 2. Rintangan Duri Statis ---
class StaticHazard extends Area2D:
    var enemy_id: String = "c1_rose"
    var spr: Sprite2D
    var base_scale: float = 1.0
    var tex_h: float = 16.0
    var t: float = 0.0

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(13, 14)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        var ts: Vector2 = spr.texture.get_size()
        tex_h = ts.y
        base_scale = 1.0 if maxf(ts.x, ts.y) >= 15.0 else 1.25
        spr.scale = Vector2(base_scale, base_scale)
        spr.position.y = (14.0 - tex_h * base_scale) * 0.5
        add_child(spr)
        body_entered.connect(_on_hit)

    func _process(delta: float) -> void:
        t += delta
        var sy: float = base_scale + sin(t * 3.8) * 0.035
        spr.scale.y = sy
        spr.position.y = (14.0 - tex_h * sy) * 0.5

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)

# --- 3. Musuh Pelompat ---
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
        s.size = Vector2(13, 11)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        var ts: Vector2 = spr.texture.get_size()
        var sc: float = 1.0 if maxf(ts.x, ts.y) >= 15.0 else 1.2
        spr.scale = Vector2(sc, sc)
        spr.position.y = (11.0 - ts.y * sc) * 0.5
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
            var stomp: bool = body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0
            if body.is_attacking() or stomp:
                if not body.is_dashing():
                    body.bounce(-285.0 if body.is_diving else -265.0)
                else:
                    body.refill_air_abilities()
                AudioManager.play_sfx("stomp")
                if get_parent() and get_parent().has_method("register_combo"):
                    get_parent().register_combo()
                queue_free()
            else:
                body.apply_damage(1)

# --- 4. Musuh Terbang ---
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
        s.size = Vector2(13, 10)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        var ts: Vector2 = spr.texture.get_size()
        var sc: float = 1.0 if maxf(ts.x, ts.y) >= 15.0 else 1.2
        spr.scale = Vector2(sc, sc)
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
            var stomp: bool = body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0
            if body.is_attacking() or stomp:
                if not body.is_dashing():
                    body.bounce(-290.0 if body.is_diving else -275.0)
                else:
                    body.refill_air_abilities()
                AudioManager.play_sfx("stomp")
                if get_parent() and get_parent().has_method("register_combo"):
                    get_parent().register_combo()
                queue_free()
            else:
                body.apply_damage(1)

# --- 5. Musuh Penembak ---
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
        s.size = Vector2(14, 16)
        col.shape = s
        add_child(col)
        spr = Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_enemy_texture(enemy_id)
        var ts: Vector2 = spr.texture.get_size()
        var sc: float = 1.0 if maxf(ts.x, ts.y) >= 15.0 else 1.25
        spr.scale = Vector2(sc, sc)
        spr.position.y = (16.0 - ts.y * sc) * 0.5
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
        if dist < 245.0:
            fire_timer = fire_interval
            var dir_x: float = -1.0 if p.global_position.x < global_position.x else 1.0
            spr.flip_h = dir_x < 0
            var proj := EnemyProjectile.new()
            proj.position = position + Vector2(dir_x * 9.0, -5.0)
            proj.vel = Vector2(dir_x * 114.0, -8.0)
            proj.proj_color = proj_color
            get_parent().add_child(proj)
            AudioManager.play_sfx("shoot")

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            var stomp: bool = body.velocity.y > 0.0 and body.global_position.y < global_position.y - 2.0
            if body.is_attacking() or stomp:
                if not body.is_dashing():
                    body.bounce(-275.0)
                else:
                    body.refill_air_abilities()
                AudioManager.play_sfx("stomp")
                if get_parent() and get_parent().has_method("register_combo"):
                    get_parent().register_combo()
                queue_free()
            else:
                body.apply_damage(1)
# --- Boss Akhir Burung Hantu Badai (Chapter 5 Level 20) ---
class StormOwlBoss extends Area2D:
    signal hp_changed(hp: int, max_hp: int)
    signal defeated

    var hp: int = 8
    var max_hp: int = 8
    var t: float = 0.0
    var hurt_cd: float = 0.0
    var shot_cd: float = 2.0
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
        t += delta * (1.25 + float(max_hp - hp) * 0.18)
        if hurt_cd > 0.0:
            hurt_cd -= delta
            spr.modulate = Color(1.9, 0.5, 0.5)
        else:
            spr.modulate = Color.WHITE
        position.x = center_x + sin(t * 1.4) * 155.0
        position.y = 92.0 + sin(t * 2.8) * 46.0

        shot_cd -= delta
        if shot_cd <= 0.0:
            shot_cd = maxf(1.15, 2.2 - float(max_hp - hp) * 0.15)
            for vx in [-64.0, 0.0, 64.0]:
                var proj := EnemyProjectile.new()
                proj.position = position + Vector2(0.0, 12.0)
                proj.vel = Vector2(vx, 98.0)
                proj.proj_color = Color(0.55, 0.96, 1.0)
                get_parent().add_child(proj)
            AudioManager.play_sfx("shoot")

    func _on_hit(body) -> void:
        if not body.is_in_group("player"):
            return
        var stomp: bool = body.velocity.y > 0.0 and body.global_position.y < global_position.y - 4.0
        if (body.is_attacking() or stomp) and hurt_cd <= 0.0:
            var dmg: int = 2 if body.is_diving else 1
            body.bounce(-295.0)
            hp = maxi(0, hp - dmg)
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
    player.stamina_changed.connect(_on_stamina_changed)
    player.player_died.connect(_on_player_died)
    add_child(player)

    if chapter_num == 5 and level_num == 20:
        _build_boss_arena()
    else:
        _build_procedural_level()

    _setup_hud()
    _update_hud(player.hp)
    _on_stamina_changed(player.stamina, player.can_dash)

func _process(delta: float) -> void:
    if bg_layer and player:
        bg_layer.cam_x = player.global_position.x
        bg_layer.anim_t += delta
        bg_layer.queue_redraw()

    if debut_panel and debut_timer > 0.0:
        debut_timer -= delta
        if debut_timer <= 0.0:
            debut_panel.visible = false

    if combo_timer > 0.0:
        combo_timer -= delta
        if combo_timer <= 0.0:
            combo_count = 0
            if hud_combo:
                hud_combo.visible = false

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

func register_combo() -> void:
    combo_count += 1
    combo_timer = 3.2
    if hud_combo:
        hud_combo.visible = true
        hud_combo.text = "🔥 COMBO x%d!" % combo_count

func show_banner(msg: String, duration: float = 3.5) -> void:
    if debut_panel and debut_lbl:
        debut_lbl.text = msg
        debut_panel.visible = true
        debut_timer = duration

func _setup_environment() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_CANVAS
    env.glow_enabled = true
    env.glow_intensity = 0.22
    env.glow_bloom = 0.08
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
    var count: int = clampi(int(w / 28.0), 1, 5)
    for i in range(count):
        var dx: float = x + 12.0 + float(i) * (w - 24.0) / float(maxi(1, count)) + rng.randf_range(-3.0, 3.0)
        var c1: Color = theme["accent"] if (i % 2 == 0) else theme["accent2"]
        var c2: Color = theme["neon"] if (i % 3 == 0) else Color(1.0, 0.96, 0.72)
        var kind: String = "tuft"
        if chapter_num == 4:
            kind = "mushroom" if (rng.randf() < 0.72) else "tuft"
        elif chapter_num == 5:
            kind = "crystal" if (rng.randf() < 0.72) else "tuft"
        elif chapter_num == 1:
            var c1_pool: Array = ["flower", "tulip", "daisy", "monstera", "tuft"]
            kind = str(c1_pool[rng.randi_range(0, c1_pool.size() - 1)])
        elif chapter_num == 3:
            var c3_pool: Array = ["tulip", "flower", "monstera", "tuft"]
            kind = str(c3_pool[rng.randi_range(0, c3_pool.size() - 1)])
        else:
            kind = "monstera" if (rng.randf() < 0.55) else "tuft"

        var spr := Sprite2D.new()
        spr.texture = PixelArtLib.create_decor_texture(kind, c1, c2)
        var th: float = spr.texture.get_height()
        spr.scale = Vector2(1.0, 1.0)
        spr.position = Vector2(dx, y - th * 0.5)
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
        b.bounce(-375.0)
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
        b.stamina = minf(b.max_stamina, b.stamina + 25.0)
        AudioManager.play_sfx("chip")
        chip_node.queue_free()

func _add_forest_key(pos: Vector2) -> void:
    var area := Area2D.new()
    area.position = pos
    area.collision_layer = 4
    area.collision_mask = 2

    var col := CollisionShape2D.new()
    var s := CircleShape2D.new()
    s.radius = 9.0
    col.shape = s
    area.add_child(col)

    var spr := Sprite2D.new()
    spr.texture = PixelArtLib.create_key_texture()
    spr.scale = Vector2(1.4, 1.4)
    spr.modulate = Color(1.3, 1.2, 0.9)
    area.add_child(spr)

    area.body_entered.connect(_on_key_pickup.bind(area))
    add_child(area)

func _on_key_pickup(b, key_node: Area2D) -> void:
    if b.is_in_group("player"):
        has_key = true
        AudioManager.play_sfx("key")
        key_node.queue_free()
        if goal_sprite:
            goal_sprite.modulate = Color(1.3, 1.3, 1.3, 1.0)
        if goal_lock_lbl:
            goal_lock_lbl.visible = false
        show_banner("🔓 KUNCI DITEMUKAN! GERBANG FINISH TERBUKA!", 3.2)
        _update_hud(player.hp)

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

    goal_sprite = Sprite2D.new()
    goal_sprite.texture = PixelArtLib.create_portal(theme["neon"], theme["accent"])
    goal_sprite.scale = Vector2(1.5, 1.5)
    goal_sprite.modulate = Color(0.45, 0.45, 0.55, 0.75) if (needs_key and not has_key) else Color(1.25, 1.25, 1.25, 1.0)
    goal_portal.add_child(goal_sprite)

    goal_lock_lbl = Label.new()
    goal_lock_lbl.text = "🔒 KUNCI"
    goal_lock_lbl.position = Vector2(-22, -26)
    goal_lock_lbl.add_theme_font_size_override("font_size", 8)
    goal_lock_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.25))
    goal_lock_lbl.visible = needs_key and not has_key
    goal_portal.add_child(goal_lock_lbl)

    goal_portal.body_entered.connect(_on_goal_reached)
    add_child(goal_portal)

func _spawn_enemy_by_def(edef: Dictionary, plat_x: float, plat_y: float, plat_w: float, gap_mid_x: float, gap_y: float) -> void:
    var kind: String = str(edef["kind"])
    var eid: String = str(edef["id"])

    if kind == "patrol":
        var e := GroundPatrolEnemy.new()
        e.enemy_id = eid
        e.position = Vector2(plat_x + plat_w * 0.5, plat_y - 6.0)
        e.min_x = plat_x + 14.0
        e.max_x = plat_x + plat_w - 14.0
        e.speed = 36.0 + float(chapter_num) * 8.0 + float(level_num) * 1.1
        add_child(e)
    elif kind == "hazard":
        var h := StaticHazard.new()
        h.enemy_id = eid
        h.position = Vector2(plat_x + plat_w * 0.52, plat_y - 7.0)
        add_child(h)
    elif kind == "hopper":
        var hp := HopperEnemy.new()
        hp.enemy_id = eid
        hp.position = Vector2(plat_x + plat_w * 0.5, plat_y - 5.5)
        hp.min_x = plat_x + 16.0
        hp.max_x = plat_x + plat_w - 16.0
        hp.hop_interval = maxf(0.85, 1.50 - float(chapter_num) * 0.1)
        add_child(hp)
    elif kind == "air":
        var a := AirSineEnemy.new()
        a.enemy_id = eid
        a.position = Vector2(gap_mid_x, gap_y - 26.0)
        a.amp_x = 24.0 + float(chapter_num) * 3.0
        a.amp_y = 14.0 + float(chapter_num) * 2.0
        a.speed = 1.95 + float(chapter_num) * 0.18 + float(level_num) * 0.03
        add_child(a)
    elif kind == "shooter":
        var sh := ShooterEnemy.new()
        sh.enemy_id = eid
        sh.position = Vector2(plat_x + plat_w - 22.0, plat_y - 8.0)
        sh.proj_color = Color.from_string(str(edef.get("proj_col", "#ff62b0")), Color(1.0, 0.4, 0.7))
        sh.fire_interval = maxf(1.30, 2.30 - float(chapter_num) * 0.14)
        add_child(sh)

func _build_procedural_level() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = chapter_num * 10000 + level_num * 137

    var unlocked_enemies: Array = GameManager.get_unlocked_enemies(chapter_num, level_num)
    var debut_enemy: Dictionary = GameManager.get_debut_enemy(chapter_num, level_num)
    var debut_placed: bool = false

    # Mulai Lv 3 (level ganjil) atau Lv 20 Ch 1-4: wajib ambil Kunci Alam untuk buka Portal!
    needs_key = (level_num >= 3 and level_num % 2 == 1) or (level_num == 20 and chapter_num < 5)
    has_key = not needs_key

    var segments: int = 8 + int(float(level_num) * 0.55) + chapter_num
    var key_seg: int = int(float(segments) * 0.62)
    par_time = 26.0 + float(segments) * 2.4

    _add_platform(0, 190, 114, 96, false, rng)
    var cur_x: float = 114.0
    var cur_y: float = 190.0

    for i in range(segments):
        var max_gap: float = minf(135.0, 56.0 + float(chapter_num) * 9.0 + float(level_num) * 2.2)
        var gap: float = rng.randf_range(44.0, max_gap)
        var dy: float = rng.randf_range(-36.0, 44.0)
        var next_y: float = clampf(cur_y + dy, 74.0, 212.0)
        var plat_w: float = rng.randf_range(76.0, 134.0)
        var next_x: float = cur_x + gap
        var gap_mid_x: float = cur_x + gap * 0.5
        var gap_top_y: float = minf(cur_y, next_y)

        # --- TANTANGAN JURANG: Cincin Angin Boost / Pendulum Duri / Arus Angin ---
        if gap > 82.0:
            var ring := WindBoostRing.new()
            ring.position = Vector2(gap_mid_x, gap_top_y - 16.0)
            ring.neon_col = theme["neon"]
            ring.boost_vec = Vector2(248.0, -148.0)
            add_child(ring)
            _add_chip(Vector2(gap_mid_x, gap_top_y - 42.0))
        elif gap > 68.0 or (next_y < cur_y - 26.0):
            if chapter_num == 3 or chapter_num == 4 or (rng.randf() < 0.35 and chapter_num != 1):
                _add_bounce_pad(cur_x - 16.0, cur_y - 3.0)
            else:
                _add_updraft(cur_x + gap * 0.2, gap_top_y - 30.0, maxf(30.0, gap * 0.6), 190.0)

        # Pendulum Sulur Berduri mulai Level 2 di celah cukup lebar
        if (level_num >= 2 or chapter_num >= 2) and gap >= 64.0 and rng.randf() < (0.28 + float(chapter_num) * 0.04):
            var vine := SwingingVineHazard.new()
            vine.position = Vector2(gap_mid_x, gap_top_y - 82.0)
            vine.vine_length = 64.0
            vine.max_angle = 0.72
            vine.swing_speed = 1.9 + float(chapter_num) * 0.2
            vine.acc_col = theme["accent"]
            add_child(vine)

        if rng.randf() < 0.75:
            _add_chip(Vector2(gap_mid_x, gap_top_y - 22.0))

        # --- VARIASI PLATFORM: Ranting Rapuh / Platform Bergerak / Platform Solid ---
        var seg_roll: float = rng.randf()
        var is_special_plat: bool = false

        if i > 0 and i != key_seg and seg_roll < 0.18:
            # Ranting Rapuh (bergetar lalu runtuh, cepat melompat/dash!)
            var cr := CrumblingPlatform.new()
            cr.plat_size = Vector2(56.0, 12.0)
            cr.base_col = theme["tile_base"]
            cr.position = Vector2(next_x + 28.0, next_y + 6.0)
            add_child(cr)
            plat_w = 56.0
            is_special_plat = true
            _add_chip(Vector2(next_x + 28.0, next_y - 16.0))
        elif i > 0 and i != key_seg and seg_roll < 0.34:
            # Platform Bergerak (Horizontal atau Vertikal)
            var mv := MovingPlatform.new()
            mv.plat_size = Vector2(58.0, 12.0)
            mv.base_col = theme["tile_base"]
            mv.edge_col = theme["neon"]
            mv.move_offset = Vector2(0.0, 26.0) if (i % 2 == 0) else Vector2(24.0, 0.0)
            mv.move_speed = 1.5 + float(chapter_num) * 0.15
            mv.position = Vector2(next_x + 29.0, next_y + 6.0)
            add_child(mv)
            plat_w = 64.0
            is_special_plat = true
            _add_chip(Vector2(next_x + 29.0, next_y - 26.0))
        else:
            var is_ice: bool = (chapter_num == 5 and rng.randf() < 0.45)
            _add_platform(next_x, next_y, plat_w, 290.0 - next_y, is_ice, rng)
            if rng.randf() < 0.75:
                _add_chip(Vector2(next_x + plat_w * 0.5, next_y - 18.0))

        # Tempatkan Kunci Alam di jalur tinggi yang butuh Dash / Meluncur / Bounce!
        if needs_key and i == key_seg:
            var key_y: float = maxf(42.0, next_y - 68.0)
            _add_bounce_pad(next_x + 18.0, next_y - 3.0)
            var key_plat := CrumblingPlatform.new()
            key_plat.plat_size = Vector2(44.0, 10.0)
            key_plat.base_col = theme["tile_base"]
            key_plat.position = Vector2(next_x + plat_w * 0.65, key_y + 20.0)
            add_child(key_plat)
            _add_forest_key(Vector2(next_x + plat_w * 0.65, key_y))

        # Spawn 5 Musuh Unik Chapter secara berkala
        var spawn_chance: float = minf(0.90, 0.46 + float(chapter_num) * 0.06 + float(level_num) * 0.018)
        if not is_special_plat and not unlocked_enemies.is_empty() and plat_w >= 78.0:
            if not debut_enemy.is_empty() and not debut_placed and i >= 1:
                _spawn_enemy_by_def(debut_enemy, next_x, next_y, plat_w, gap_mid_x, gap_top_y)
                debut_placed = true
            elif rng.randf() < spawn_chance:
                var pick_idx: int = rng.randi_range(0, unlocked_enemies.size() - 1)
                var chosen: Dictionary = unlocked_enemies[pick_idx]
                _spawn_enemy_by_def(chosen, next_x, next_y, plat_w, gap_mid_x, gap_top_y)

        cur_x = next_x + plat_w
        cur_y = next_y

    var end_x: float = cur_x + 56.0
    var end_y: float = clampf(cur_y, 110.0, 195.0)
    _add_updraft(cur_x + 10.0, end_y - 20.0, 34.0, 160.0)
    _add_platform(end_x, end_y, 114.0, 290.0 - end_y, false, rng)
    _add_chip(Vector2(end_x + 32.0, end_y - 18.0))
    _add_goal(Vector2(end_x + 78.0, end_y - 18.0), true)

    player.cam.limit_right = int(end_x + 140.0)

func _build_boss_arena() -> void:
    needs_key = false
    has_key = true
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

    var r1 := WindBoostRing.new()
    r1.position = Vector2(120, 74)
    r1.neon_col = theme["neon"]
    r1.boost_vec = Vector2(210.0, -110.0)
    add_child(r1)

    var r2 := WindBoostRing.new()
    r2.position = Vector2(360, 74)
    r2.neon_col = theme["neon"]
    r2.boost_vec = Vector2(-210.0, -110.0)
    add_child(r2)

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

    # Bar Atas dengan Pill Latar Semi-Transparan agar teks selalu jelas di atas langit terang
    var top_panel := PanelContainer.new()
    top_panel.position = Vector2(6, 5)
    top_panel.size = Vector2(404, 20)
    var tpst := StyleBoxFlat.new()
    tpst.bg_color = Color(0.10, 0.18, 0.22, 0.68)
    tpst.set_corner_radius_all(5)
    tpst.set_content_margin_all(3)
    top_panel.add_theme_stylebox_override("panel", tpst)
    cl.add_child(top_panel)

    var top_bar := HBoxContainer.new()
    top_bar.add_theme_constant_override("separation", 8)
    top_panel.add_child(top_bar)

    hud_info = Label.new()
    hud_info.add_theme_font_size_override("font_size", 9)
    hud_info.add_theme_color_override("font_color", Color(0.95, 1.0, 0.96))
    top_bar.add_child(hud_info)

    hud_hp = Label.new()
    hud_hp.add_theme_font_size_override("font_size", 9)
    hud_hp.add_theme_color_override("font_color", Color(1.0, 0.48, 0.58))
    top_bar.add_child(hud_hp)

    hud_key = Label.new()
    hud_key.add_theme_font_size_override("font_size", 9)
    hud_key.add_theme_color_override("font_color", Color(1.0, 0.92, 0.40))
    top_bar.add_child(hud_key)

    hud_stats = Label.new()
    hud_stats.add_theme_font_size_override("font_size", 9)
    hud_stats.add_theme_color_override("font_color", Color.WHITE)
    hud_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hud_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    top_bar.add_child(hud_stats)

    # Tombol Sentuh Ulang (↻) dan Menu (☰) di pojok kanan atas untuk Mobile & PC
    var util_row := HBoxContainer.new()
    util_row.position = Vector2(414, 5)
    util_row.size = Vector2(60, 20)
    util_row.add_theme_constant_override("separation", 4)
    cl.add_child(util_row)

    var hud_retry := _make_hud_icon_btn("↻")
    hud_retry.pressed.connect(_on_retry_pressed)
    util_row.add_child(hud_retry)

    var hud_menu := _make_hud_icon_btn("☰")
    hud_menu.pressed.connect(_on_menu_pressed)
    util_row.add_child(hud_menu)

    # Baris HUD kedua: Stamina Sayap + Status Dash + Combo
    var sub_bar := HBoxContainer.new()
    sub_bar.position = Vector2(8, 28)
    sub_bar.size = Vector2(464, 14)
    sub_bar.add_theme_constant_override("separation", 6)

    var stam_lbl := Label.new()
    stam_lbl.text = "SAYAP"
    stam_lbl.add_theme_font_size_override("font_size", 7)
    stam_lbl.add_theme_color_override("font_color", Color.WHITE)
    stam_lbl.add_theme_color_override("font_shadow_color", Color(0.05, 0.10, 0.14, 0.85))
    stam_lbl.add_theme_constant_override("shadow_offset_x", 1)
    stam_lbl.add_theme_constant_override("shadow_offset_y", 1)
    sub_bar.add_child(stam_lbl)

    stamina_bar = ProgressBar.new()
    stamina_bar.custom_minimum_size = Vector2(72, 8)
    stamina_bar.max_value = 100.0
    stamina_bar.value = 100.0
    stamina_bar.show_percentage = false
    var s_bg := StyleBoxFlat.new()
    s_bg.bg_color = Color(0.10, 0.18, 0.22, 0.65)
    s_bg.set_corner_radius_all(3)
    var s_fill := StyleBoxFlat.new()
    s_fill.bg_color = Color(0.32, 0.88, 0.68)
    s_fill.set_corner_radius_all(3)
    stamina_bar.add_theme_stylebox_override("background", s_bg)
    stamina_bar.add_theme_stylebox_override("fill", s_fill)
    sub_bar.add_child(stamina_bar)

    hud_dash = Label.new()
    hud_dash.text = "⚡ SIAP"
    hud_dash.add_theme_font_size_override("font_size", 8)
    hud_dash.add_theme_color_override("font_shadow_color", Color(0.05, 0.10, 0.14, 0.85))
    hud_dash.add_theme_constant_override("shadow_offset_x", 1)
    hud_dash.add_theme_constant_override("shadow_offset_y", 1)
    sub_bar.add_child(hud_dash)

    hud_combo = Label.new()
    hud_combo.visible = false
    hud_combo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    hud_combo.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
    hud_combo.add_theme_font_size_override("font_size", 10)
    hud_combo.add_theme_color_override("font_color", Color(1.0, 0.88, 0.30))
    hud_combo.add_theme_color_override("font_shadow_color", Color(0.12, 0.08, 0.02, 0.85))
    hud_combo.add_theme_constant_override("shadow_offset_x", 1)
    hud_combo.add_theme_constant_override("shadow_offset_y", 1)
    sub_bar.add_child(hud_combo)
    cl.add_child(sub_bar)

    # Banner Notifikasi Singkat (Hanya untuk musuh baru atau kunci)
    debut_panel = PanelContainer.new()
    debut_panel.visible = false
    debut_panel.position = Vector2(74, 44)
    debut_panel.size = Vector2(332, 22)
    var dst := StyleBoxFlat.new()
    dst.bg_color = Color(0.11, 0.18, 0.20, 0.92)
    dst.border_color = theme["ui_border"]
    dst.set_border_width_all(2)
    dst.set_corner_radius_all(6)
    dst.set_content_margin_all(3)
    debut_panel.add_theme_stylebox_override("panel", dst)

    debut_lbl = Label.new()
    debut_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    debut_lbl.add_theme_font_size_override("font_size", 8)
    debut_lbl.add_theme_color_override("font_color", theme["ui_text"])
    debut_panel.add_child(debut_lbl)
    cl.add_child(debut_panel)

    var debut: Dictionary = GameManager.get_debut_enemy(chapter_num, level_num)
    if not debut.is_empty():
        var active_count: int = GameManager.get_unlocked_enemies(chapter_num, level_num).size()
        show_banner("✨ Rintangan Baru (%d/5): %s — %s" % [active_count, str(debut["name"]), str(debut["tip"])], 4.2)
    elif needs_key:
        show_banner("🔑 Ambil Kunci Emas di jalur atas untuk membuka Gerbang!", 4.0)

    if chapter_num == 5 and level_num == 20:
        boss_bar = ProgressBar.new()
        boss_bar.position = Vector2(140, 44)
        boss_bar.size = Vector2(200, 10)
        boss_bar.max_value = 8
        boss_bar.value = 8
        boss_bar.show_percentage = false
        cl.add_child(boss_bar)

    # Popup Menang / Kalah (Krem Bersih Ramah Mata)
    popup_panel = PanelContainer.new()
    popup_panel.visible = false
    popup_panel.position = Vector2(114, 52)
    popup_panel.size = Vector2(252, 160)

    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.12, 0.19, 0.20, 0.96)
    style.border_color = theme["ui_border"]
    style.set_border_width_all(3)
    style.set_corner_radius_all(10)
    style.set_content_margin_all(12)
    popup_panel.add_theme_stylebox_override("panel", style)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 6)

    popup_title = Label.new()
    popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_title.add_theme_font_size_override("font_size", 12)
    popup_title.add_theme_color_override("font_color", theme["ui_sub"])
    vbox.add_child(popup_title)

    popup_stars = Label.new()
    popup_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_stars.add_theme_font_size_override("font_size", 20)
    popup_stars.add_theme_color_override("font_color", Color(0.96, 0.82, 0.34))
    vbox.add_child(popup_stars)

    popup_desc = Label.new()
    popup_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_desc.add_theme_font_size_override("font_size", 9)
    popup_desc.add_theme_color_override("font_color", theme["ui_text"])
    popup_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
    vbox.add_child(popup_desc)

    var btn_row := HBoxContainer.new()
    btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
    btn_row.add_theme_constant_override("separation", 8)

    next_btn = Button.new()
    next_btn.text = "Lanjut >>"
    next_btn.custom_minimum_size = Vector2(76, 24)
    next_btn.pressed.connect(_on_next_pressed)
    btn_row.add_child(next_btn)

    var retry_btn := Button.new()
    retry_btn.text = "Ulang"
    retry_btn.custom_minimum_size = Vector2(58, 24)
    retry_btn.pressed.connect(_on_retry_pressed)
    btn_row.add_child(retry_btn)

    var menu_btn := Button.new()
    menu_btn.text = "Menu"
    menu_btn.custom_minimum_size = Vector2(58, 24)
    menu_btn.pressed.connect(_on_menu_pressed)
    btn_row.add_child(menu_btn)

    vbox.add_child(btn_row)
    popup_panel.add_child(vbox)
    cl.add_child(popup_panel)
    add_child(cl)

    _setup_mobile_controls()

func _make_hud_icon_btn(txt: String) -> Button:
    var b := Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(26, 20)
    b.add_theme_font_size_override("font_size", 10)
    b.add_theme_color_override("font_color", Color.WHITE)
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.10, 0.18, 0.22, 0.72)
    st.border_color = Color(1.0, 1.0, 1.0, 0.5)
    st.set_border_width_all(1)
    st.set_corner_radius_all(5)
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", st)
    b.add_theme_stylebox_override("pressed", st)
    return b

func _setup_mobile_controls() -> void:
    mobile_layer = CanvasLayer.new()
    mobile_layer.layer = 12
    mobile_layer.visible = AudioManager.show_touch_controls

    # Kiri Bawah: Tombol Kiri & Kanan (passby_press=true agar jari anak mudah geser)
    _add_touch_btn("left", "move_left", Vector2(12, 214), 1.25, Color(0.22, 0.56, 0.76), true)
    _add_touch_btn("right", "move_right", Vector2(64, 214), 1.25, Color(0.22, 0.56, 0.76), true)

    # Kanan Bawah: Lompat/Meluncur (paling besar), Dash (kiri), Tukik (atas)
    _add_touch_btn("jump", "jump", Vector2(416, 206), 1.42, Color(0.22, 0.68, 0.44), false)
    _add_touch_btn("dash", "dash", Vector2(364, 218), 1.15, Color(0.90, 0.56, 0.18), false)
    _add_touch_btn("dive", "dive", Vector2(424, 158), 1.08, Color(0.76, 0.36, 0.56), false)

    add_child(mobile_layer)

func _add_touch_btn(icon: String, action_name: String, pos: Vector2, btn_scale: float, col: Color, passby: bool) -> void:
    var tb := TouchScreenButton.new()
    tb.texture_normal = PixelArtLib.create_touch_button_texture(icon, col, false)
    tb.texture_pressed = PixelArtLib.create_touch_button_texture(icon, col, true)
    tb.action = action_name
    tb.position = pos
    tb.scale = Vector2(btn_scale, btn_scale)
    tb.passby_press = passby
    tb.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
    mobile_layer.add_child(tb)

func _on_stamina_changed(val: float, dash_ready: bool) -> void:
    if stamina_bar:
        stamina_bar.value = val
    if hud_dash:
        hud_dash.text = "⚡ DASH SIAP" if dash_ready else "⚡ ..."
        hud_dash.add_theme_color_override("font_color", Color(1.0, 0.94, 0.45) if dash_ready else Color(0.78, 0.82, 0.86))

func _on_retry_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_level", chapter_num, level_num)

func _on_menu_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_menu", chapter_num)

func _update_hud(hp_val: int) -> void:
    if not hud_info:
        return
    hud_info.text = "CH %d-%02d" % [chapter_num, level_num]
    hud_hp.text = "♥".repeat(maxi(0, hp_val))
    if needs_key:
        hud_key.text = "🔑 OK" if has_key else "🔒 KUNCI"
    else:
        hud_key.text = ""
    hud_stats.text = "NEKTAR %d/%d | %.0fs" % [collected_chips, total_chips, elapsed_time]

func _on_goal_reached(body) -> void:
    if level_finished or level_failed or not body.is_in_group("player"):
        return
    if needs_key and not has_key:
        AudioManager.play_sfx("hurt")
        show_banner("🔒 Gerbang terkunci! Ambil Kunci Emas di jalur atas dulu!", 3.0)
        return
    level_finished = true
    if mobile_layer:
        mobile_layer.visible = false
    AudioManager.play_sfx("win")
    player.play_victory()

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
    if mobile_layer:
        mobile_layer.visible = false
    AudioManager.play_sfx("lose")
    popup_panel.visible = true
    popup_title.text = "YAH, COBA LAGI!"
    popup_stars.text = "☆☆☆"
    popup_desc.text = "Butuh minimal 1 Bintang untuk lanjut.\nAyo coba lagi, kamu pasti bisa!"
    next_btn.visible = false

func _on_next_pressed() -> void:
    AudioManager.play_sfx("click")
    if level_num == GameManager.LEVELS_PER_CHAPTER:
        emit_signal("request_chapter_outro", chapter_num)
    else:
        emit_signal("request_level", chapter_num, level_num + 1)