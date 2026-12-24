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
var par_time: float = 45.0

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

var hud_layer: CanvasLayer
var hud_info: Label
var hud_hp: Label
var hud_stats: Label
var hud_key: Label
var hud_combo: Label
var stamina_fill: ColorRect
var boss_bar: ProgressBar

var victory_iris_layer: CanvasLayer
var victory_iris_rect: ColorRect
var victory_iris_mat: ShaderMaterial
var victory_confetti: CPUParticles2D

var popup_layer: CanvasLayer
var popup_panel: PanelContainer
var popup_title: Label
var popup_stars: Label
var popup_desc: Label
var next_btn: Button
var goal_portal: Area2D
var goal_sprite: Sprite2D
var goal_lock_lbl: Label
var bg_layer: ParallaxNatureBG
var water_node: WorldWaterRiver
var mobile_layer: CanvasLayer

var tex_soil: ImageTexture
var tex_grass_top: ImageTexture
var tex_grass_bot: ImageTexture
var tex_grass_left: ImageTexture
var tex_grass_right: ImageTexture
var tex_wood: ImageTexture
var tex_vine: ImageTexture
var tex_bush: ImageTexture
var tex_rock: ImageTexture
var tex_lantern: ImageTexture
var tex_hut: ImageTexture
var tex_torch: ImageTexture
var tex_logs: ImageTexture
var tex_fossil: ImageTexture
var tex_bounce: ImageTexture

# --- Latar Belakang Tebing Hutan Malam & Air Terjun Berlapis (Referensi Luas) ---
class ParallaxNatureBG extends Node2D:
    var theme: Dictionary = {}
    var chapter_num: int = 1
    var cam_x: float = 0.0
    var cam_y: float = 180.0
    var anim_t: float = 0.0
    var stars: Array = []
    var trees_far: Array = []
    var trees_mid: Array = []
    var waterfalls: Array = []
    var tex_tree_a: ImageTexture
    var tex_tree_b: ImageTexture
    var tex_tree_c: ImageTexture

    func init_bg(t: Dictionary, ch: int, seed_val: int) -> void:
        theme = t
        chapter_num = ch
        var art = preload("res://scripts/graphics/pixel_art.gd")
        var g: Color = t["tile_edge"]
        var ac: Color = t["accent"]
        var ac2: Color = t["accent2"]
        var bark := Color(0.36, 0.24, 0.17)

        match ch:
            1:
                tex_tree_a = art.create_tree_texture("oak", g, g.lightened(0.24), g.darkened(0.30), bark)
                tex_tree_b = art.create_tree_texture("oak", ac, ac.lightened(0.20), ac.darkened(0.30), bark)
                tex_tree_c = art.create_tree_texture("tall_canopy", g.darkened(0.08), g.lightened(0.18), g.darkened(0.34), bark)
            2:
                tex_tree_a = art.create_tree_texture("palm", g, g.lightened(0.24), g.darkened(0.30), bark)
                tex_tree_b = art.create_tree_texture("tall_canopy", Color(0.14, 0.44, 0.30), Color(0.32, 0.64, 0.44), Color(0.08, 0.26, 0.20), bark)
                tex_tree_c = art.create_tree_texture("oak", g.darkened(0.12), g.lightened(0.18), g.darkened(0.36), bark)
            3:
                tex_tree_a = art.create_tree_texture("palm", g, g.lightened(0.22), g.darkened(0.30), bark)
                tex_tree_b = art.create_tree_texture("oak", g.darkened(0.08), ac2, g.darkened(0.32), bark)
                tex_tree_c = art.create_tree_texture("tall_canopy", g.darkened(0.14), g.lightened(0.16), g.darkened(0.34), bark)
            4:
                tex_tree_a = art.create_tree_texture("autumn", ac, ac2, ac.darkened(0.34), bark)
                tex_tree_b = art.create_tree_texture("autumn", ac2, ac2.lightened(0.20), ac.darkened(0.24), bark)
                tex_tree_c = art.create_tree_texture("gnarled", ac, ac2, ac, Color(0.32, 0.20, 0.18))
            _:
                tex_tree_a = art.create_tree_texture("pine", Color(0.14, 0.38, 0.36), Color(0.78, 0.90, 0.98), Color(0.08, 0.22, 0.26), bark)
                tex_tree_b = art.create_tree_texture("frost", Color(0.38, 0.72, 0.88), Color(0.88, 0.96, 1.0), Color(0.18, 0.42, 0.68), Color(0.32, 0.30, 0.50))
                tex_tree_c = art.create_tree_texture("gnarled", ac, ac2, ac, Color(0.20, 0.30, 0.48))

        var rng := RandomNumberGenerator.new()
        rng.seed = seed_val
        for i in range(48):
            stars.append(Vector3(rng.randf_range(0.0, 480.0), rng.randf_range(6.0, 140.0), rng.randf_range(0.8, 2.4)))
        # sink = kedalaman akar menancap ke tanah latar (dijamin tidak pernah mengambang!)
        for i in range(14):
            trees_far.append({"x": float(i) * 56.0 + rng.randf_range(-6.0, 6.0), "sink": rng.randf_range(6.0, 16.0), "sc": rng.randf_range(1.5, 1.95), "k": i % 3})
        for i in range(10):
            trees_mid.append({"x": float(i) * 82.0 + rng.randf_range(-8.0, 8.0), "sink": rng.randf_range(8.0, 18.0), "sc": rng.randf_range(2.0, 2.55), "k": (i + 1) % 3})
        for i in range(3):
            waterfalls.append({"x": float(i) * 240.0 + 110.0, "w": rng.randf_range(7.0, 11.0)})

    func _pick_tree(k: int) -> ImageTexture:
        if k == 0:
            return tex_tree_a
        elif k == 1:
            return tex_tree_b
        return tex_tree_c

    func _draw() -> void:
        var sky_top: Color = theme["sky_top"]
        var sky_mid: Color = theme["sky_mid"]
        var sky_bot: Color = theme["sky_bot"]
        var moon_col: Color = theme.get("moon_col", Color(0.95, 0.95, 0.86))
        var far_col: Color = theme["hill_far"]
        var mid_col: Color = theme["hill_mid"]
        var v_shift: float = clampf((cam_y - 210.0) * 0.12, -22.0, 18.0)

        for i in range(14):
            var frac: float = float(i) / 13.0
            var c: Color = sky_top.lerp(sky_mid, frac * 2.0) if frac < 0.5 else sky_mid.lerp(sky_bot, (frac - 0.5) * 2.0)
            draw_rect(Rect2(0, i * 20, 480, 21), c)

        for s in stars:
            var v: Vector3 = s
            var sx: float = fposmod(v.x - cam_x * 0.015, 480.0)
            var a: float = 0.25 + 0.55 * absf(sin(anim_t * v.z + v.x))
            draw_rect(Rect2(sx, v.y - v_shift * 0.2, 2.0, 2.0), moon_col * Color(1, 1, 1, a))

        if chapter_num == 5:
            for i in range(18):
                var ax: float = float(i) * 28.0
                var wave: float = sin(ax * 0.045 + anim_t * 1.3 + cam_x * 0.004) * 12.0
                draw_rect(Rect2(ax, 18.0 + wave, 30.0, 22.0), Color(0.28, 0.92, 0.76, 0.24))
                draw_rect(Rect2(ax, 34.0 + wave, 30.0, 18.0), Color(0.68, 0.44, 0.92, 0.18))

        var moon_x: float = 388.0 - fmod(cam_x * 0.015, 520.0)
        var moon_y: float = 48.0 - v_shift * 0.25
        draw_circle(Vector2(moon_x, moon_y), 30.0, moon_col * Color(1, 1, 1, 0.12))
        draw_circle(Vector2(moon_x, moon_y), 20.0, moon_col * Color(1, 1, 1, 0.26))
        draw_circle(Vector2(moon_x, moon_y), 14.0, moon_col * Color(1, 1, 1, 0.78))
        if chapter_num == 2:
            draw_circle(Vector2(moon_x + 5.0, moon_y - 3.0), 12.0, sky_top.lerp(sky_mid, 0.45))

        # --- LAPIS 1: TEBING & BUKIT JAUH (SOLID SAMPAI BAWAH LAYAR) ---
        var far_ground_y: float = 204.0 - v_shift * 0.45
        if chapter_num == 3:
            for i in range(7):
                var mx: float = fposmod(float(i) * 104.0 - cam_x * 0.08, 720.0) - 80.0
                var mh: float = 82.0 + float((i * 29) % 40)
                draw_polygon(PackedVector2Array([Vector2(mx, far_ground_y - mh), Vector2(mx - 68.0, 270.0), Vector2(mx + 68.0, 270.0)]), PackedColorArray([far_col]))
        else:
            for i in range(9):
                var hx: float = fposmod(float(i) * 82.0 - cam_x * 0.08, 740.0) - 90.0
                var r: float = 52.0 + float((i * 19) % 24)
                draw_circle(Vector2(hx, far_ground_y + 12.0), r, far_col)
        draw_rect(Rect2(0.0, far_ground_y, 480.0, 270.0 - far_ground_y), far_col)

        # Air terjun mengalir turun DARI tepi tebing jauh (bukan melayang di langit!)
        for wf in waterfalls:
            var wx: float = fposmod(float(wf["x"]) - cam_x * 0.08, 720.0) - 40.0
            var wy: float = far_ground_y + 2.0
            var ww: float = float(wf["w"])
            draw_rect(Rect2(wx, wy, ww, 270.0 - wy), Color(0.38, 0.72, 0.88, 0.30))
            var foam_y: float = wy + fposmod(anim_t * 34.0 + wx, 22.0)
            draw_rect(Rect2(wx + 2.0, foam_y, maxf(2.0, ww - 4.0), 9.0), Color(0.84, 0.96, 1.0, 0.42))

        # Pohon lapis jauh -> akar menancap kuat di far_ground_y!
        for tr in trees_far:
            var px: float = fposmod(float(tr["x"]) - cam_x * 0.15, 740.0) - 80.0
            var sc: float = float(tr["sc"])
            var h_px: float = 44.0 * sc
            var py: float = far_ground_y + float(tr["sink"]) - h_px
            draw_texture_rect(_pick_tree(int(tr["k"])), Rect2(px, py, 38.0 * sc, h_px), false, Color(0.66, 0.76, 0.84, 0.85))

        # --- LAPIS 2: TANAH HUTAN TENGAH (SOLID SAMPAI BAWAH LAYAR) ---
        var mid_ground_y: float = 236.0 - v_shift * 0.75
        var mid_soil: Color = mid_col.darkened(0.32)
        for i in range(12):
            var bx: float = fposmod(float(i) * 58.0 - cam_x * 0.22, 696.0) - 60.0
            draw_circle(Vector2(bx, mid_ground_y + 6.0), 28.0 + float((i * 11) % 12), mid_soil)
        draw_rect(Rect2(0.0, mid_ground_y, 480.0, 270.0 - mid_ground_y), mid_soil)

        # Pohon lapis tengah -> akar menancap kuat di mid_ground_y!
        for tr in trees_mid:
            var px: float = fposmod(float(tr["x"]) - cam_x * 0.28, 780.0) - 100.0
            var sc: float = float(tr["sc"])
            var h_px: float = 44.0 * sc
            var py: float = mid_ground_y + float(tr["sink"]) - h_px
            draw_texture_rect(_pick_tree(int(tr["k"])), Rect2(px, py, 38.0 * sc, h_px), false, Color(0.84, 0.90, 0.92, 0.95))
# --- Sungai Air di Ruang Dunia (Mengikuti Kamera Vertikal & Horizontal Mulus) ---
class WorldWaterRiver extends Node2D:
    var water_tex: ImageTexture
    var world_width: float = 2400.0
    var surface_y: float = 324.0
    var t: float = 0.0

    func _draw() -> void:
        if not water_tex:
            return
        var off: float = fposmod(t * 14.0, 16.0)
        var tiles: int = int(world_width / 16.0) + 12
        for i in range(-4, tiles):
            var wx: float = float(i) * 16.0 - off
            draw_texture(water_tex, Vector2(wx, surface_y))
            draw_texture(water_tex, Vector2(wx, surface_y + 16.0))
            draw_texture(water_tex, Vector2(wx, surface_y + 32.0))

# --- RINTANGAN POHON MATI BERDURI ---
class GnarledTreeHazard extends Area2D:
    var trunk_col: Color = Color(0.42, 0.27, 0.18)

    func _ready() -> void:
        collision_layer = 4
        collision_mask = 2
        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = Vector2(15, 22)
        col.shape = s
        col.position = Vector2(0, 2)
        add_child(col)

        var spr := Sprite2D.new()
        var art = preload("res://scripts/graphics/pixel_art.gd")
        spr.texture = art.create_tree_texture("gnarled", trunk_col, trunk_col, trunk_col, trunk_col)
        spr.scale = Vector2(0.72, 0.72)
        add_child(spr)
        body_entered.connect(_on_hit)

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)

# --- RINTANGAN 1: Platform Bergerak ---
class MovingPlatform extends AnimatableBody2D:
    var start_pos: Vector2 = Vector2.ZERO
    var move_offset: Vector2 = Vector2(36, 0)
    var move_speed: float = 1.6
    var plat_size: Vector2 = Vector2(58, 10)
    var wood_tex: ImageTexture
    var t: float = 0.0

    func _ready() -> void:
        start_pos = position
        collision_layer = 1
        sync_to_physics = true
        add_to_group("one_way_plat")

        var col := CollisionShape2D.new()
        var s := RectangleShape2D.new()
        s.size = plat_size
        col.shape = s
        col.one_way_collision = true
        col.one_way_collision_margin = 4.0
        add_child(col)

        var tr := TextureRect.new()
        tr.texture = wood_tex
        tr.stretch_mode = TextureRect.STRETCH_TILE
        tr.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
        tr.position = -plat_size * 0.5
        tr.size = plat_size
        add_child(tr)

    func _physics_process(delta: float) -> void:
        t += delta * move_speed
        position = start_pos + move_offset * sin(t)

# --- RINTANGAN 2: Ranting Rapuh ---
class CrumblingPlatform extends StaticBody2D:
    var plat_size: Vector2 = Vector2(52, 10)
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
        col_shape.one_way_collision = true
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

# --- RINTANGAN 3: Cincin Angin Boost ---
class WindBoostRing extends Area2D:
    var neon_col: Color = Color(0.35, 1.0, 0.85)
    var boost_vec: Vector2 = Vector2(235.0, -150.0)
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
        spr.scale = Vector2(1.75, 1.75)
        add_child(spr)
        body_entered.connect(_on_pass)

    func _process(delta: float) -> void:
        t += delta
        spr.scale = Vector2(1.75 + sin(t * 5.0) * 0.12, 1.75 + cos(t * 5.0) * 0.12)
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

# --- RINTANGAN 4: Pendulum Sulur Berduri ---
class SwingingVineHazard extends Node2D:
    var vine_length: float = 56.0
    var max_angle: float = 0.72
    var swing_speed: float = 2.0
    var acc_col: Color = Color(1.0, 0.35, 0.55)
    var t: float = 0.0
    var tip_pos: Vector2 = Vector2(0, 56)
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
        spr.scale = Vector2(1.2, 1.2)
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
        draw_rect(Rect2(-14.0, -5.0, 28.0, 7.0), Color(0.10, 0.08, 0.10))
        draw_rect(Rect2(-13.0, -4.0, 26.0, 5.0), Color(0.46, 0.28, 0.16))
        draw_rect(Rect2(-12.0, -5.0, 24.0, 2.0), Color(0.26, 0.62, 0.36))
        draw_circle(Vector2.ZERO, 3.0, Color(0.22, 0.66, 0.30))
        draw_line(Vector2.ZERO, tip_pos, Color(0.24, 0.76, 0.34), 2.0)

    func _on_hit(body) -> void:
        if body.is_in_group("player"):
            body.apply_damage(1)

# --- Proyektil Musuh ---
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
                vy = -190.0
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
    var amp_y: float = 16.0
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

# --- Boss Akhir Raja Burung Hantu Badai (Chapter 5 Level 20) ---
class StormOwlBoss extends Area2D:
    signal hp_changed(hp: int, max_hp: int)
    signal defeated

    var hp: int = 8
    var max_hp: int = 8
    var t: float = 0.0
    var hurt_cd: float = 0.0
    var shot_cd: float = 2.0
    var center_x: float = 260.0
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
        position.x = center_x + sin(t * 1.4) * 165.0
        position.y = 110.0 + sin(t * 2.8) * 44.0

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

    _prepare_level_textures()
    _setup_environment()
    _setup_background()
    _setup_weather()

    player = PlayerScript.new()
    player.position = Vector2(58, 266)
    player.ambient_crosswind = float(theme["crosswind"])
    player.health_changed.connect(_update_hud)
    player.stamina_changed.connect(_on_stamina_changed)
    player.player_died.connect(_on_player_died)
    add_child(player)

    if chapter_num == 5 and level_num == 20:
        _build_boss_arena()
    else:
        _build_expansive_level()

    _setup_hud()
    _update_hud(player.hp)
    _on_stamina_changed(player.stamina, player.can_dash)

func _prepare_level_textures() -> void:
    var soil_c: Color = theme["tile_base"]
    var grass_c: Color = theme["tile_edge"]
    tex_soil = PixelArtLib.create_lush_soil_tile(soil_c, grass_c)
    tex_grass_top = PixelArtLib.create_grass_top_tile(grass_c, soil_c)
    tex_grass_bot = PixelArtLib.create_grass_bottom_tile(grass_c)
    tex_grass_left = PixelArtLib.create_grass_side_tile(grass_c, false)
    tex_grass_right = PixelArtLib.create_grass_side_tile(grass_c, true)
    tex_wood = PixelArtLib.create_wood_plank_tile()
    tex_vine = PixelArtLib.create_vine_texture(grass_c)
    tex_bush = PixelArtLib.create_bush_texture(grass_c, theme["accent2"])
    tex_rock = PixelArtLib.create_rock_texture()
    tex_lantern = PixelArtLib.create_lantern_shrine_texture(theme["neon"])
    tex_hut = PixelArtLib.create_prehistoric_hut_texture()
    tex_torch = PixelArtLib.create_torch_texture()
    tex_logs = PixelArtLib.create_log_stack_texture()
    tex_fossil = PixelArtLib.create_fossil_skull_texture()
    tex_bounce = PixelArtLib.create_bounce_mushroom_texture(theme["accent"])

func _process(delta: float) -> void:
    if bg_layer and player:
        bg_layer.cam_x = player.global_position.x
        bg_layer.cam_y = player.global_position.y
        bg_layer.anim_t += delta
        bg_layer.queue_redraw()

    if water_node:
        water_node.t += delta
        water_node.queue_redraw()

    # Jaga sorotan hitam selalu mengikuti posisi Momo menari di layar saat menang
    if level_finished and victory_iris_mat and player:
        var screen_pos: Vector2 = player.get_global_transform_with_canvas().origin
        var uv_c := Vector2(clampf(screen_pos.x / 480.0, 0.08, 0.92), clampf((screen_pos.y - 4.0) / 270.0, 0.10, 0.90))
        victory_iris_mat.set_shader_parameter("center", uv_c)
        if victory_confetti:
            victory_confetti.position = player.global_position + Vector2(0.0, -14.0)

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
        hud_combo.text = "x%d" % combo_count

func _setup_environment() -> void:
    var we := WorldEnvironment.new()
    var env := Environment.new()
    env.background_mode = Environment.BG_CANVAS
    env.glow_enabled = true
    env.glow_intensity = 0.18
    env.glow_bloom = 0.06
    env.glow_hdr_threshold = 0.96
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

func _add_world_water(total_w: float, water_y: float) -> void:
    water_node = WorldWaterRiver.new()
    water_node.world_width = total_w + 300.0
    water_node.surface_y = water_y
    water_node.z_index = -3
    var w_col := Color(0.16, 0.52, 0.66)
    if chapter_num == 3:
        w_col = Color(0.22, 0.48, 0.58)
    elif chapter_num == 4:
        w_col = Color(0.20, 0.40, 0.52)
    elif chapter_num == 5:
        w_col = Color(0.24, 0.58, 0.76)
    water_node.water_tex = PixelArtLib.create_water_tile(w_col)
    add_child(water_node)

func _setup_weather() -> void:
    var cl := CanvasLayer.new()
    cl.layer = 2
    var p := CPUParticles2D.new()
    p.position = Vector2(240, -10)
    p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    p.emission_rect_extents = Vector2(260, 10)
    p.amount = 28
    p.lifetime = 3.5
    var wtype: String = str(theme["weather"])
    match wtype:
        "rain":
            p.direction = Vector2(-0.35, 1.0)
            p.initial_velocity_min = 155.0
            p.initial_velocity_max = 210.0
            p.scale_amount_min = 1.4
            p.scale_amount_max = 1.9
            p.color = Color(0.68, 0.92, 0.98, 0.55)
        "snow":
            p.direction = Vector2(-0.35, 1.0)
            p.initial_velocity_min = 38.0
            p.initial_velocity_max = 70.0
            p.scale_amount_min = 1.5
            p.scale_amount_max = 2.5
            p.color = Color(0.92, 0.97, 1.0, 0.80)
        "leaves":
            p.direction = Vector2(0.45, 1.0)
            p.initial_velocity_min = 32.0
            p.initial_velocity_max = 60.0
            p.scale_amount_min = 2.0
            p.scale_amount_max = 3.0
            p.color = Color(0.95, 0.48, 0.22, 0.82)
        "petals":
            p.direction = Vector2(-0.25, 1.0)
            p.initial_velocity_min = 24.0
            p.initial_velocity_max = 46.0
            p.scale_amount_min = 1.8
            p.scale_amount_max = 2.8
            p.color = Color(0.96, 0.66, 0.80, 0.78)
        _:
            p.position = Vector2(240, 140)
            p.emission_rect_extents = Vector2(250, 120)
            p.direction = Vector2(0.2, -0.5)
            p.spread = 180.0
            p.initial_velocity_min = 8.0
            p.initial_velocity_max = 20.0
            p.gravity = Vector2.ZERO
            p.color = Color(0.98, 0.58, 0.24, 0.72) if wtype == "embers" else Color(0.96, 0.88, 0.42, 0.68)
    cl.add_child(p)
    add_child(cl)

func _add_lush_platform(x: float, y: float, w: float, h: float, wrap_bottom: bool, is_ice: bool, rng: RandomNumberGenerator) -> void:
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

    var soil := TextureRect.new()
    soil.texture = tex_soil
    soil.stretch_mode = TextureRect.STRETCH_TILE
    soil.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    soil.position = Vector2(-w * 0.5, -h * 0.5)
    soil.size = Vector2(w, h)
    body.add_child(soil)

    var gtop := TextureRect.new()
    gtop.texture = tex_grass_top
    gtop.stretch_mode = TextureRect.STRETCH_TILE
    gtop.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    gtop.position = Vector2(-w * 0.5, -h * 0.5 - 1.0)
    gtop.size = Vector2(w, 8.0)
    body.add_child(gtop)

    if w >= 84.0 and rng != null and rng.randf() < 0.62:
        var deck_w: float = 32.0
        var deck_x: float = -w * 0.5 + rng.randf_range(14.0, w - deck_w - 14.0)
        var plank := TextureRect.new()
        plank.texture = tex_wood
        plank.stretch_mode = TextureRect.STRETCH_TILE
        plank.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
        plank.position = Vector2(deck_x, -h * 0.5 - 1.0)
        plank.size = Vector2(deck_w, 8.0)
        body.add_child(plank)

    var gleft := TextureRect.new()
    gleft.texture = tex_grass_left
    gleft.stretch_mode = TextureRect.STRETCH_TILE
    gleft.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    gleft.position = Vector2(-w * 0.5 - 1.0, -h * 0.5)
    gleft.size = Vector2(5.0, h)
    body.add_child(gleft)

    var gright := TextureRect.new()
    gright.texture = tex_grass_right
    gright.stretch_mode = TextureRect.STRETCH_TILE
    gright.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    gright.position = Vector2(w * 0.5 - 4.0, -h * 0.5)
    gright.size = Vector2(5.0, h)
    body.add_child(gright)

    if wrap_bottom:
        var gbot := TextureRect.new()
        gbot.texture = tex_grass_bot
        gbot.stretch_mode = TextureRect.STRETCH_TILE
        gbot.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
        gbot.position = Vector2(-w * 0.5, h * 0.5 - 3.0)
        gbot.size = Vector2(w, 6.0)
        body.add_child(gbot)

        if rng != null:
            var v_cnt: int = clampi(int(w / 42.0), 1, 4)
            for vi in range(v_cnt):
                var vx: float = -w * 0.5 + 16.0 + float(vi) * (w - 32.0) / float(maxi(1, v_cnt)) + rng.randf_range(-4.0, 4.0)
                var vine_spr := Sprite2D.new()
                vine_spr.texture = tex_vine
                vine_spr.position = Vector2(vx, h * 0.5 + 4.0)
                vine_spr.scale = Vector2(1.0, rng.randf_range(0.9, 1.6))
                body.add_child(vine_spr)

    add_child(body)

    if rng != null and w >= 54.0:
        _add_platform_decorations(x, y, w, wrap_bottom, rng)

func _add_wooden_scaffold(x: float, y: float, w: float, floor_y: float) -> void:
    var body := StaticBody2D.new()
    body.position = Vector2(x + w * 0.5, y + 4.0)
    body.collision_layer = 1
    body.add_to_group("one_way_plat")

    var post_h: float = maxf(10.0, floor_y - (y + 5.0))
    for px in [-w * 0.38, w * 0.38]:
        var post_out := ColorRect.new()
        post_out.position = Vector2(px - 3.0, 2.0)
        post_out.size = Vector2(6.0, post_h)
        post_out.color = Color(0.10, 0.07, 0.09)
        post_out.z_index = -1
        body.add_child(post_out)

        var post_in := ColorRect.new()
        post_in.position = Vector2(px - 2.0, 2.0)
        post_in.size = Vector2(4.0, post_h)
        post_in.color = Color(0.58, 0.36, 0.20)
        post_in.z_index = -1
        body.add_child(post_in)

    if chapter_num == 3:
        var rungs: int = maxi(2, int(post_h / 12.0))
        for ri in range(1, rungs):
            var ry: float = float(ri) * (post_h / float(rungs))
            var r_out := ColorRect.new()
            r_out.position = Vector2(-w * 0.38, ry - 1.0)
            r_out.size = Vector2(w * 0.76, 4.0)
            r_out.color = Color(0.10, 0.07, 0.09)
            r_out.z_index = -1
            body.add_child(r_out)

            var r_in := ColorRect.new()
            r_in.position = Vector2(-w * 0.36, ry)
            r_in.size = Vector2(w * 0.72, 2.0)
            r_in.color = Color(0.72, 0.48, 0.26)
            r_in.z_index = -1
            body.add_child(r_in)

    var col := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(w, 8.0)
    col.shape = s
    col.one_way_collision = true
    col.one_way_collision_margin = 4.0
    body.add_child(col)

    var plank := TextureRect.new()
    plank.texture = tex_wood
    plank.stretch_mode = TextureRect.STRETCH_TILE
    plank.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    plank.position = Vector2(-w * 0.5, -4.0)
    plank.size = Vector2(w, 8.0)
    body.add_child(plank)

    add_child(body)

func _add_red_bridge(x: float, y: float, w: float) -> void:
    var body := StaticBody2D.new()
    body.position = Vector2(x + w * 0.5, y + 4.0)
    body.collision_layer = 1

    var col := CollisionShape2D.new()
    var s := RectangleShape2D.new()
    s.size = Vector2(w, 8.0)
    col.shape = s
    body.add_child(col)

    var rail_col := Color(0.76, 0.22, 0.24)
    var rail_dark := Color(0.12, 0.08, 0.10)
    var top_rail_bg := ColorRect.new()
    top_rail_bg.position = Vector2(-w * 0.5, -16.0)
    top_rail_bg.size = Vector2(w, 4.0)
    top_rail_bg.color = rail_dark
    top_rail_bg.z_index = -1
    body.add_child(top_rail_bg)

    var top_rail := ColorRect.new()
    top_rail.position = Vector2(-w * 0.5, -15.0)
    top_rail.size = Vector2(w, 2.0)
    top_rail.color = rail_col
    top_rail.z_index = -1
    body.add_child(top_rail)

    var posts: int = maxi(2, int(w / 24.0) + 1)
    for i in range(posts):
        var px: float = -w * 0.5 + 3.0 + float(i) * (w - 6.0) / float(maxi(1, posts - 1))
        var p_out := ColorRect.new()
        p_out.position = Vector2(px - 2.0, -18.0)
        p_out.size = Vector2(4.0, 15.0)
        p_out.color = rail_dark
        p_out.z_index = -1
        body.add_child(p_out)

        var p_in := ColorRect.new()
        p_in.position = Vector2(px - 1.0, -17.0)
        p_in.size = Vector2(2.0, 13.0)
        p_in.color = rail_col
        p_in.z_index = -1
        body.add_child(p_in)

    var plank := TextureRect.new()
    plank.texture = tex_wood
    plank.stretch_mode = TextureRect.STRETCH_TILE
    plank.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
    plank.position = Vector2(-w * 0.5, -4.0)
    plank.size = Vector2(w, 8.0)
    body.add_child(plank)

    add_child(body)

func _add_platform_decorations(x: float, y: float, w: float, is_upper: bool, rng: RandomNumberGenerator) -> void:
    var count: int = clampi(int(w / 72.0), 1, 2)
    for i in range(count):
        var dx: float = x + 22.0 + float(i) * (w - 44.0) / float(maxi(1, count)) + rng.randf_range(-4.0, 4.0)
        var spr := Sprite2D.new()
        var roll: float = rng.randf()

        if chapter_num == 3:
            if roll < 0.24 and is_upper and w >= 100.0:
                spr.texture = tex_hut
                spr.scale = Vector2(1.4, 1.4)
            elif roll < 0.48:
                spr.texture = tex_torch
                spr.scale = Vector2(1.15, 1.15)
            elif roll < 0.70:
                spr.texture = tex_logs
                spr.scale = Vector2(1.1, 1.1)
            elif roll < 0.86:
                spr.texture = tex_fossil
            else:
                spr.texture = tex_rock
        else:
            if roll < 0.34:
                spr.texture = tex_bush
            elif roll < 0.50:
                spr.texture = tex_rock
            elif roll < 0.62 and not is_upper:
                spr.texture = tex_lantern
            else:
                var c1: Color = theme["accent"] if (i % 2 == 0) else theme["accent2"]
                var c2: Color = theme["neon"] if (i % 3 == 0) else Color(1.0, 0.96, 0.72)
                var kind: String = "tuft"
                if chapter_num == 4:
                    kind = "mushroom"
                elif chapter_num == 5:
                    kind = "crystal"
                elif chapter_num == 1:
                    var c1_pool: Array = ["flower", "tulip", "daisy", "monstera"]
                    kind = str(c1_pool[rng.randi_range(0, c1_pool.size() - 1)])
                else:
                    kind = "monstera" if (rng.randf() < 0.55) else "tulip"
                spr.texture = PixelArtLib.create_decor_texture(kind, c1, c2)

        var th: float = spr.texture.get_height() * spr.scale.y
        spr.position = Vector2(dx, y - th * 0.5)
        spr.z_index = -2
        add_child(spr)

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

    var pt := CPUParticles2D.new()
    pt.position = Vector2(0, h * 0.45)
    pt.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
    pt.emission_rect_extents = Vector2(w * 0.4, 4)
    pt.direction = Vector2(0, -1)
    pt.spread = 8.0
    pt.gravity = Vector2.ZERO
    pt.initial_velocity_min = 95.0
    pt.initial_velocity_max = 150.0
    pt.lifetime = h / 120.0
    pt.amount = 16
    pt.color = theme["neon"] * Color(1.1, 1.1, 1.1, 0.75)
    area.add_child(pt)

    var force := Vector2(0, -1040.0)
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

    var bspr := Sprite2D.new()
    bspr.texture = tex_bounce
    bspr.position = Vector2(0, -1)
    bspr.scale = Vector2(1.25, 1.25)
    area.add_child(bspr)

    area.body_entered.connect(_on_bounce_hit)
    add_child(area)

func _on_bounce_hit(b) -> void:
    if b.is_in_group("player"):
        b.bounce(-390.0)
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
    s.radius = 10.0
    col.shape = s
    area.add_child(col)

    var spr := Sprite2D.new()
    spr.texture = PixelArtLib.create_key_texture()
    spr.scale = Vector2(1.5, 1.5)
    area.add_child(spr)

    area.body_entered.connect(_on_key_pickup.bind(area))
    add_child(area)

func _on_key_pickup(b, key_node: Area2D) -> void:
    if b.is_in_group("player"):
        has_key = true
        AudioManager.play_sfx("key")
        key_node.queue_free()
        if goal_sprite:
            goal_sprite.modulate = Color(1.15, 1.15, 1.15, 1.0)
        if goal_lock_lbl:
            goal_lock_lbl.visible = false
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
    goal_sprite.modulate = Color(0.45, 0.45, 0.55, 0.75) if (needs_key and not has_key) else Color(1.15, 1.15, 1.15, 1.0)
    goal_portal.add_child(goal_sprite)

    goal_lock_lbl = Label.new()
    goal_lock_lbl.text = "KUNCI"
    goal_lock_lbl.position = Vector2(-16, -26)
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
        a.position = Vector2(gap_mid_x, gap_y - 22.0)
        a.amp_x = 24.0 + float(chapter_num) * 3.0
        a.amp_y = 14.0 + float(chapter_num) * 2.0
        a.speed = 1.95 + float(chapter_num) * 0.18 + float(level_num) * 0.03
        add_child(a)
    elif kind == "shooter":
        var sh := ShooterEnemy.new()
        sh.enemy_id = eid
        sh.position = Vector2(plat_x + plat_w - 24.0, plat_y - 8.0)
        sh.proj_color = Color.from_string(str(edef.get("proj_col", "#ff62b0")), Color(1.0, 0.4, 0.7))
        sh.fire_interval = maxf(1.30, 2.30 - float(chapter_num) * 0.14)
        add_child(sh)

func _add_scenic_tree(x: float, floor_y: float, style: String, sc: float = 1.2) -> void:
    var g: Color = theme["tile_edge"]
    var ac: Color = theme["accent"]
    var ac2: Color = theme["accent2"]
    var bark := Color(0.42, 0.27, 0.18)
    var tex: ImageTexture
    if style == "autumn":
        tex = PixelArtLib.create_tree_texture("autumn", ac, ac2, ac.darkened(0.30), bark)
    elif style == "pine":
        tex = PixelArtLib.create_tree_texture("pine", Color(0.18, 0.48, 0.42), Color(0.86, 0.95, 1.0), Color(0.10, 0.26, 0.28), bark)
    elif style == "palm":
        tex = PixelArtLib.create_tree_texture("palm", g, g.lightened(0.28), g.darkened(0.30), bark)
    elif style == "frost":
        tex = PixelArtLib.create_tree_texture("frost", Color(0.46, 0.84, 0.96), Color(0.92, 0.98, 1.0), Color(0.22, 0.50, 0.78), Color(0.38, 0.34, 0.56))
    else:
        tex = PixelArtLib.create_tree_texture("oak", g, g.lightened(0.28), g.darkened(0.30), bark)
    var spr := Sprite2D.new()
    spr.texture = tex
    spr.scale = Vector2(sc, sc)
    spr.position = Vector2(x, floor_y - 21.0 * sc)
    spr.z_index = -2
    add_child(spr)

func _add_gnarled_obstacle(x: float, floor_y: float) -> void:
    var gt := GnarledTreeHazard.new()
    gt.trunk_col = Color(0.28, 0.38, 0.56) if chapter_num == 5 else Color(0.42, 0.26, 0.18)
    gt.position = Vector2(x, floor_y - 14.0)
    add_child(gt)

# === MAP LUAS 3 TINGKAT (ANTI-TERSANGKUT, RUANG LEGA, PULAU LANGIT KUNCI MENANTANG) ===
func _build_expansive_level() -> void:
    var rng := RandomNumberGenerator.new()
    rng.seed = chapter_num * 10000 + level_num * 137

    var unlocked_enemies: Array = GameManager.get_unlocked_enemies(chapter_num, level_num)
    var debut_enemy: Dictionary = GameManager.get_debut_enemy(chapter_num, level_num)
    var debut_placed: bool = false

    needs_key = (level_num >= 3 and level_num % 2 == 1) or (level_num == 20 and chapter_num < 5)
    has_key = not needs_key

    # Map lebih panjang & luas (7..14 zona lebar)
    var zones: int = 7 + int(float(level_num) * 0.4) + chapter_num
    var key_zone: int = int(float(zones) * 0.55)
    par_time = 36.0 + float(zones) * 4.2

    # Ketinggian 3 lantai sangat lega (100px ruang bebas antara Lantai 1 & dasar Lantai 2!)
    var floor1_y: float = 290.0
    var mid_step_y: float = 230.0
    var floor2_y: float = 166.0
    var sky_key_y: float = 54.0

    # --- ZONA START LEGA ---
    _add_lush_platform(0.0, floor1_y, 224.0, 48.0, false, false, rng)

    var npc := Sprite2D.new()
    npc.texture = PixelArtLib.create_guide_frog_texture()
    npc.position = Vector2(110.0, floor1_y - 7.0)
    npc.z_index = -2
    add_child(npc)

    var start_lantern := Sprite2D.new()
    start_lantern.texture = tex_lantern
    start_lantern.position = Vector2(24.0, floor1_y - 6.5)
    start_lantern.z_index = -2
    add_child(start_lantern)

    # Tangga pijakan kayu di ruang terbuka (x = 162..210), Lantai 2 di sebelah kirinya (x = 16..148) -> TIDAK PERNAH TERSANGKUT!
    _add_wooden_scaffold(164.0, mid_step_y, 48.0, floor1_y)
    _add_lush_platform(18.0, floor2_y, 130.0, 24.0, true, false, rng)
    _add_chip(Vector2(62.0, floor2_y - 18.0))
    _add_chip(Vector2(106.0, floor2_y - 18.0))

    var cur_x: float = 224.0

    for z in range(zones):
        var gap: float = rng.randf_range(62.0, minf(122.0, 76.0 + float(chapter_num) * 6.0 + float(level_num) * 1.4))
        var lower_w: float = rng.randf_range(186.0, 250.0)
        var next_x: float = cur_x + gap
        var gap_mid_x: float = cur_x + gap * 0.5
        var is_ice: bool = (chapter_num == 5 and rng.randf() < 0.45)

        # --- CELAH SUNGAI LEGA ---
        if z % 3 == 0:
            _add_red_bridge(cur_x - 2.0, floor1_y, gap + 4.0)
            _add_chip(Vector2(gap_mid_x, floor1_y - 20.0))
        elif z % 3 == 1:
            var cr := CrumblingPlatform.new()
            cr.plat_size = Vector2(54.0, 10.0)
            cr.base_col = theme["tile_base"]
            cr.position = Vector2(gap_mid_x, floor1_y + 2.0)
            add_child(cr)
            _add_updraft(gap_mid_x - 20.0, floor2_y - 14.0, 40.0, floor1_y - floor2_y + 12.0)
        else:
            var mv := MovingPlatform.new()
            mv.plat_size = Vector2(56.0, 8.0)
            mv.wood_tex = tex_wood
            mv.move_offset = Vector2(0.0, 26.0) if (z % 2 == 0) else Vector2(22.0, 0.0)
            mv.move_speed = 1.45 + float(chapter_num) * 0.14
            mv.position = Vector2(gap_mid_x, mid_step_y + 14.0)
            add_child(mv)
            var ring := WindBoostRing.new()
            ring.position = Vector2(gap_mid_x, floor2_y - 22.0)
            ring.neon_col = theme["neon"]
            ring.boost_vec = Vector2(235.0, -145.0)
            add_child(ring)

        # Pendulum sulur di celah langit luas (dengan penyangga kayu, tidak mengganggu tangga)
        if (level_num >= 2 or chapter_num >= 2) and gap >= 76.0 and rng.randf() < 0.38:
            var vine := SwingingVineHazard.new()
            vine.position = Vector2(gap_mid_x, 82.0)
            vine.vine_length = 54.0
            vine.max_angle = 0.68
            vine.swing_speed = 1.85 + float(chapter_num) * 0.16
            vine.acc_col = theme["accent"]
            add_child(vine)

        # --- LANTAI 1 (BAWAH, LEBAR & LEGA) ---
        _add_lush_platform(next_x, floor1_y, lower_w, 48.0, false, is_ice, rng)
        var sc_style: String = "oak"
        if chapter_num == 2:
            sc_style = "palm"
        elif chapter_num == 3:
            sc_style = "palm" if (z % 2 == 0) else "oak"
        elif chapter_num == 4:
            sc_style = "autumn"
        elif chapter_num == 5:
            sc_style = "pine" if (z % 2 == 0) else "frost"
        _add_scenic_tree(next_x + lower_w - 28.0, floor1_y, sc_style, 1.25)

        if rng.randf() < 0.72:
            _add_chip(Vector2(next_x + lower_w * 0.48, floor1_y - 18.0))

        # --- TATA LETAK ANTI-TERSANGKUT: Tangga di RUANG TERBUKA (sisi kiri), Pulau Lantai 2 di sisi kanan! ---
        var upper_y: float = floor2_y + rng.randf_range(-12.0, 8.0)
        var scaffold_w: float = 48.0
        var scaffold_x: float = next_x + 12.0
        var upper_x: float = scaffold_x + scaffold_w + 18.0 # Jarak horizontal 18px bersih dari tangga!
        var upper_w: float = maxf(96.0, (next_x + lower_w - 10.0) - upper_x)

        if z % 2 == 0:
            _add_wooden_scaffold(scaffold_x, mid_step_y, scaffold_w, floor1_y)
        else:
            _add_bounce_pad(scaffold_x + 20.0, floor1_y - 3.0)
            # Tangga turun/naik cadangan di ujung kanan terbuka (di luar bayangan Lantai 2)
            _add_wooden_scaffold(next_x + lower_w - 46.0, mid_step_y, 44.0, floor1_y)
            upper_w = maxf(92.0, upper_w - 44.0)

        # Pohon mati berduri hanya dipasang jika ruang lantai 1 benar-benar lega dan jauh dari tangga
        if z % 2 == 1 and lower_w >= 210.0:
            _add_gnarled_obstacle(next_x + lower_w * 0.54, floor1_y)

        # --- LANTAI 2 (ATAS / KANOPI MELAYANG LEGA) ---
        _add_lush_platform(upper_x, upper_y, upper_w, 24.0, true, is_ice, rng)
        _add_chip(Vector2(upper_x + upper_w * 0.35, upper_y - 18.0))
        if rng.randf() < 0.65:
            _add_chip(Vector2(upper_x + upper_w * 0.72, upper_y - 18.0))

        # === LANTAI 3: PULAU LANGIT RAHASIA KUNCI EMAS (MENANTANG!) ===
        if needs_key and z == key_zone:
            # Jalur pendakian menantang dari Lantai 2 -> Jamur Pantul + Ranting Rapuh + Cincin Angin + Penjaga -> Pulau Langit!
            var launch_x: float = upper_x + 24.0
            _add_bounce_pad(launch_x, upper_y - 3.0)

            var step_cr := CrumblingPlatform.new()
            step_cr.plat_size = Vector2(46.0, 10.0)
            step_cr.base_col = theme["tile_base"]
            step_cr.position = Vector2(launch_x + 56.0, upper_y - 62.0)
            add_child(step_cr)
            _add_chip(Vector2(launch_x + 56.0, upper_y - 82.0))

            var sky_ring := WindBoostRing.new()
            sky_ring.position = Vector2(launch_x + 114.0, sky_key_y + 24.0)
            sky_ring.neon_col = Color(1.0, 0.88, 0.34)
            sky_ring.boost_vec = Vector2(185.0, -135.0)
            add_child(sky_ring)

            # Pendulum sulur menjaga pendekatan menuju Pulau Langit Kunci!
            var guard_vine := SwingingVineHazard.new()
            guard_vine.position = Vector2(launch_x + 86.0, sky_key_y - 52.0)
            guard_vine.vine_length = 46.0
            guard_vine.max_angle = 0.62
            guard_vine.swing_speed = 2.1
            guard_vine.acc_col = theme["accent"]
            add_child(guard_vine)

            # Pulau Langit Tinggi tempat Kunci Emas bersemayam
            var sky_plat_x: float = launch_x + 150.0
            var sky_plat_w: float = 112.0
            _add_lush_platform(sky_plat_x, sky_key_y, sky_plat_w, 20.0, true, is_ice, rng)
            _add_scenic_tree(sky_plat_x + 22.0, sky_key_y, sc_style, 0.95)
            _add_forest_key(Vector2(sky_plat_x + sky_plat_w * 0.68, sky_key_y - 22.0))
            _add_chip(Vector2(sky_plat_x + sky_plat_w * 0.42, sky_key_y - 18.0))

            # Penjaga khusus di Pulau Langit Kunci!
            if not unlocked_enemies.is_empty():
                var guard_def: Dictionary = unlocked_enemies[unlocked_enemies.size() - 1]
                _spawn_enemy_by_def(guard_def, sky_plat_x + 14.0, sky_key_y, sky_plat_w - 28.0, sky_plat_x - 24.0, sky_key_y - 10.0)

        # --- SPAWN 5 HEWAN NOKTURNAL CHAPTER DI LANTAI 1 & LANTAI 2 ---
        var spawn_chance: float = minf(0.90, 0.48 + float(chapter_num) * 0.06 + float(level_num) * 0.018)
        if not unlocked_enemies.is_empty():
            if not debut_enemy.is_empty() and not debut_placed and z == 0:
                _spawn_enemy_by_def(debut_enemy, next_x + 68.0, floor1_y, lower_w - 92.0, gap_mid_x, mid_step_y)
                debut_placed = true
            elif rng.randf() < spawn_chance:
                var e1: Dictionary = unlocked_enemies[rng.randi_range(0, unlocked_enemies.size() - 1)]
                _spawn_enemy_by_def(e1, next_x + 68.0, floor1_y, lower_w - 92.0, gap_mid_x, mid_step_y)

            if rng.randf() < (spawn_chance * 0.80) and upper_w >= 88.0:
                var e2: Dictionary = unlocked_enemies[rng.randi_range(0, unlocked_enemies.size() - 1)]
                _spawn_enemy_by_def(e2, upper_x + 14.0, upper_y, upper_w - 28.0, gap_mid_x, upper_y - 16.0)

        cur_x = next_x + lower_w

    # --- ZONA FINISH LUAS ---
    var end_gap: float = 64.0
    _add_red_bridge(cur_x - 2.0, floor1_y, end_gap + 4.0)
    var end_x: float = cur_x + end_gap
    _add_lush_platform(end_x, floor1_y, 178.0, 48.0, false, false, rng)
    _add_wooden_scaffold(end_x + 12.0, mid_step_y, 44.0, floor1_y)
    _add_lush_platform(end_x + 70.0, floor2_y, 92.0, 22.0, true, false, rng)
    _add_chip(Vector2(end_x + 116.0, floor2_y - 18.0))

    var end_lantern := Sprite2D.new()
    end_lantern.texture = tex_lantern
    end_lantern.position = Vector2(end_x + 68.0, floor1_y - 6.5)
    end_lantern.z_index = -2
    add_child(end_lantern)

    _add_goal(Vector2(end_x + 126.0, floor1_y - 18.0), true)

    var total_world_w: float = end_x + 184.0
    _add_world_water(total_world_w, 324.0)
    player.cam.limit_right = int(total_world_w)

func _build_boss_arena() -> void:
    needs_key = false
    has_key = true
    par_time = 85.0
    player.cam.limit_right = 520
    var rng := RandomNumberGenerator.new()
    rng.seed = 520

    _add_lush_platform(0.0, 286.0, 520.0, 50.0, false, true, rng)
    _add_lush_platform(0.0, -40.0, 14.0, 326.0, false, true, null)
    _add_lush_platform(506.0, -40.0, 14.0, 326.0, false, true, null)
    _add_world_water(520.0, 324.0)

    _add_wooden_scaffold(36.0, 226.0, 54.0, 286.0)
    _add_wooden_scaffold(430.0, 226.0, 54.0, 286.0)
    _add_lush_platform(98.0, 166.0, 86.0, 20.0, true, false, rng)
    _add_lush_platform(336.0, 166.0, 86.0, 20.0, true, false, rng)
    _add_lush_platform(210.0, 134.0, 100.0, 20.0, true, false, rng)

    _add_updraft(162.0, 68.0, 36.0, 210.0)
    _add_updraft(322.0, 68.0, 36.0, 210.0)
    _add_bounce_pad(28.0, 283.0)
    _add_bounce_pad(492.0, 283.0)

    var r1 := WindBoostRing.new()
    r1.position = Vector2(130, 96)
    r1.neon_col = theme["neon"]
    r1.boost_vec = Vector2(210.0, -110.0)
    add_child(r1)

    var r2 := WindBoostRing.new()
    r2.position = Vector2(390, 96)
    r2.neon_col = theme["neon"]
    r2.boost_vec = Vector2(-210.0, -110.0)
    add_child(r2)

    for cx in [140.0, 260.0, 380.0, 180.0, 340.0]:
        _add_chip(Vector2(cx, 108.0))

    _add_goal(Vector2(260, 268), false)

    var boss := StormOwlBoss.new()
    boss.position = Vector2(260, 105)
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
    hud_layer = CanvasLayer.new()
    hud_layer.layer = 10

    hud_hp = Label.new()
    hud_hp.position = Vector2(8, 5)
    hud_hp.add_theme_font_size_override("font_size", 11)
    hud_hp.add_theme_color_override("font_color", Color(0.96, 0.32, 0.42))
    hud_hp.add_theme_color_override("font_shadow_color", Color(0.04, 0.06, 0.08, 0.9))
    hud_hp.add_theme_constant_override("shadow_offset_x", 1)
    hud_hp.add_theme_constant_override("shadow_offset_y", 1)
    hud_layer.add_child(hud_hp)

    var stam_border := ColorRect.new()
    stam_border.position = Vector2(8, 21)
    stam_border.size = Vector2(56, 6)
    stam_border.color = Color(0.05, 0.08, 0.12, 0.85)
    hud_layer.add_child(stam_border)

    stamina_fill = ColorRect.new()
    stamina_fill.position = Vector2(9, 22)
    stamina_fill.size = Vector2(54, 4)
    stamina_fill.color = Color(0.42, 0.88, 0.96)
    hud_layer.add_child(stamina_fill)

    hud_combo = Label.new()
    hud_combo.visible = false
    hud_combo.position = Vector2(70, 17)
    hud_combo.add_theme_font_size_override("font_size", 9)
    hud_combo.add_theme_color_override("font_color", Color(0.98, 0.86, 0.34))
    hud_combo.add_theme_color_override("font_shadow_color", Color(0.05, 0.05, 0.08, 0.9))
    hud_combo.add_theme_constant_override("shadow_offset_x", 1)
    hud_combo.add_theme_constant_override("shadow_offset_y", 1)
    hud_layer.add_child(hud_combo)

    var right_row := HBoxContainer.new()
    right_row.position = Vector2(268, 5)
    right_row.size = Vector2(204, 18)
    right_row.alignment = BoxContainer.ALIGNMENT_END
    right_row.add_theme_constant_override("separation", 6)
    hud_layer.add_child(right_row)

    hud_key = Label.new()
    hud_key.add_theme_font_size_override("font_size", 8)
    hud_key.add_theme_color_override("font_color", Color(0.98, 0.86, 0.34))
    hud_key.add_theme_color_override("font_shadow_color", Color(0.04, 0.06, 0.08, 0.9))
    hud_key.add_theme_constant_override("shadow_offset_x", 1)
    hud_key.add_theme_constant_override("shadow_offset_y", 1)
    right_row.add_child(hud_key)

    hud_info = Label.new()
    hud_info.add_theme_font_size_override("font_size", 8)
    hud_info.add_theme_color_override("font_color", Color(0.84, 0.92, 0.88))
    hud_info.add_theme_color_override("font_shadow_color", Color(0.04, 0.06, 0.08, 0.9))
    hud_info.add_theme_constant_override("shadow_offset_x", 1)
    hud_info.add_theme_constant_override("shadow_offset_y", 1)
    right_row.add_child(hud_info)

    hud_stats = Label.new()
    hud_stats.add_theme_font_size_override("font_size", 8)
    hud_stats.add_theme_color_override("font_color", Color(0.96, 0.98, 0.94))
    hud_stats.add_theme_color_override("font_shadow_color", Color(0.04, 0.06, 0.08, 0.9))
    hud_stats.add_theme_constant_override("shadow_offset_x", 1)
    hud_stats.add_theme_constant_override("shadow_offset_y", 1)
    right_row.add_child(hud_stats)

    var hud_retry := _make_hud_icon_btn("↻")
    hud_retry.pressed.connect(_on_retry_pressed)
    right_row.add_child(hud_retry)

    var hud_menu := _make_hud_icon_btn("☰")
    hud_menu.pressed.connect(_on_menu_pressed)
    right_row.add_child(hud_menu)

    if chapter_num == 5 and level_num == 20:
        boss_bar = ProgressBar.new()
        boss_bar.position = Vector2(150, 8)
        boss_bar.size = Vector2(160, 8)
        boss_bar.max_value = 8
        boss_bar.value = 8
        boss_bar.show_percentage = false
        hud_layer.add_child(boss_bar)

    add_child(hud_layer)

    # --- LAYER 11: BLACK IRIS SPOTLIGHT SAAT MENANG (Seperti Start Screen, fokus ke Momo menari!) ---
    victory_iris_layer = CanvasLayer.new()
    victory_iris_layer.layer = 11

    victory_iris_rect = ColorRect.new()
    victory_iris_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
    victory_iris_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    victory_iris_rect.color = Color.WHITE
    var sh := Shader.new()
    sh.code = "shader_type canvas_item;\nuniform vec2 center = vec2(0.5, 0.5);\nuniform float radius = 2.2;\nuniform float active = 0.0;\nvoid fragment() {\n    vec2 px = floor(UV * vec2(480.0, 270.0)) + vec2(0.5);\n    vec2 cpx = center * vec2(480.0, 270.0);\n    float dist = distance(px, cpx);\n    float rad_px = radius * 270.0;\n    float inside = step(dist, rad_px);\n    COLOR = vec4(0.0, 0.0, 0.0, (1.0 - inside) * active);\n}\n"
    victory_iris_mat = ShaderMaterial.new()
    victory_iris_mat.shader = sh
    victory_iris_rect.material = victory_iris_mat
    victory_iris_layer.add_child(victory_iris_rect)
    add_child(victory_iris_layer)

    # Konfeti ceria di ruang dunia saat Momo menari menang
    victory_confetti = CPUParticles2D.new()
    victory_confetti.emitting = false
    victory_confetti.amount = 28
    victory_confetti.lifetime = 1.2
    victory_confetti.direction = Vector2(0, -1)
    victory_confetti.spread = 150.0
    victory_confetti.initial_velocity_min = 30.0
    victory_confetti.initial_velocity_max = 75.0
    victory_confetti.gravity = Vector2(0, 90)
    victory_confetti.scale_amount_min = 2.0
    victory_confetti.scale_amount_max = 3.2
    victory_confetti.color = Color(1.0, 0.88, 0.34)
    add_child(victory_confetti)

    # --- LAYER 13: POPUP BINTANG & TOMBOL (Di atas Black Iris agar tidak menutupi Momo menari!) ---
    popup_layer = CanvasLayer.new()
    popup_layer.layer = 13

    popup_panel = PanelContainer.new()
    popup_panel.visible = false
    popup_panel.position = Vector2(120, 14)
    popup_panel.size = Vector2(240, 118)

    var style := StyleBoxFlat.new()
    style.bg_color = Color(0.11, 0.17, 0.19, 0.94)
    style.border_color = theme["ui_border"]
    style.set_border_width_all(2)
    style.set_corner_radius_all(8)
    style.set_content_margin_all(10)
    popup_panel.add_theme_stylebox_override("panel", style)

    var vbox := VBoxContainer.new()
    vbox.alignment = BoxContainer.ALIGNMENT_CENTER
    vbox.add_theme_constant_override("separation", 4)

    popup_title = Label.new()
    popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_title.add_theme_font_size_override("font_size", 11)
    popup_title.add_theme_color_override("font_color", theme["ui_sub"])
    vbox.add_child(popup_title)

    popup_stars = Label.new()
    popup_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    popup_stars.add_theme_font_size_override("font_size", 18)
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
    next_btn.text = "Lanjut"
    next_btn.custom_minimum_size = Vector2(74, 22)
    next_btn.pressed.connect(_on_next_pressed)
    btn_row.add_child(next_btn)

    var retry_btn := Button.new()
    retry_btn.text = "Ulang"
    retry_btn.custom_minimum_size = Vector2(56, 22)
    retry_btn.pressed.connect(_on_retry_pressed)
    btn_row.add_child(retry_btn)

    var menu_btn := Button.new()
    menu_btn.text = "Menu"
    menu_btn.custom_minimum_size = Vector2(56, 22)
    menu_btn.pressed.connect(_on_menu_pressed)
    btn_row.add_child(menu_btn)

    vbox.add_child(btn_row)
    popup_panel.add_child(vbox)
    popup_layer.add_child(popup_panel)
    add_child(popup_layer)

    _setup_mobile_controls()

func _make_hud_icon_btn(txt: String) -> Button:
    var b := Button.new()
    b.text = txt
    b.custom_minimum_size = Vector2(20, 18)
    b.add_theme_font_size_override("font_size", 9)
    b.add_theme_color_override("font_color", Color(0.92, 0.95, 0.92))
    var st := StyleBoxFlat.new()
    st.bg_color = Color(0.08, 0.12, 0.16, 0.55)
    st.border_color = Color(1.0, 1.0, 1.0, 0.25)
    st.set_border_width_all(1)
    st.set_corner_radius_all(4)
    b.add_theme_stylebox_override("normal", st)
    b.add_theme_stylebox_override("hover", st)
    b.add_theme_stylebox_override("pressed", st)
    return b

func _setup_mobile_controls() -> void:
    mobile_layer = CanvasLayer.new()
    mobile_layer.layer = 12
    mobile_layer.visible = AudioManager.is_touch_enabled()

    _add_touch_btn("left", "move_left", Vector2(10, 222), 1.02, Color(0.20, 0.42, 0.56), true)
    _add_touch_btn("right", "move_right", Vector2(54, 222), 1.02, Color(0.20, 0.42, 0.56), true)

    _add_touch_btn("jump", "jump", Vector2(426, 218), 1.15, Color(0.20, 0.56, 0.38), false)
    _add_touch_btn("dash", "dash", Vector2(382, 226), 0.95, Color(0.76, 0.48, 0.18), false)
    _add_touch_btn("dive", "dive", Vector2(432, 176), 0.92, Color(0.62, 0.32, 0.48), false)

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
    if stamina_fill:
        stamina_fill.size.x = clampf(val / 100.0, 0.0, 1.0) * 54.0
        stamina_fill.color = Color(0.42, 0.88, 0.96) if dash_ready else Color(0.62, 0.68, 0.76)

func _on_retry_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_level", chapter_num, level_num)

func _on_menu_pressed() -> void:
    AudioManager.play_sfx("click")
    emit_signal("request_menu", chapter_num)

func _update_hud(hp_val: int) -> void:
    if not hud_info:
        return
    hud_info.text = "%d-%02d" % [chapter_num, level_num]
    hud_hp.text = "♥".repeat(maxi(0, hp_val))
    if needs_key:
        hud_key.text = "KUNCI OK" if has_key else "CARI KUNCI"
    else:
        hud_key.text = ""
    hud_stats.text = "%d/%d" % [collected_chips, total_chips]

func _set_victory_iris_radius(v: float) -> void:
    if victory_iris_mat:
        victory_iris_mat.set_shader_parameter("radius", v)

func _show_victory_popup() -> void:
    if not popup_panel:
        return
    # Posisikan panel di sisi berlawanan dari Momo agar Momo yang menari di sorotan TETAP terlihat!
    var sp: Vector2 = player.get_global_transform_with_canvas().origin
    popup_panel.position = Vector2(120, 12) if sp.y > 135.0 else Vector2(120, 138)
    popup_panel.visible = true

func _on_goal_reached(body) -> void:
    if level_finished or level_failed or not body.is_in_group("player"):
        return
    if needs_key and not has_key:
        AudioManager.play_sfx("hurt")
        return
    level_finished = true
    if mobile_layer:
        mobile_layer.visible = false
    if hud_layer:
        hud_layer.visible = false
    AudioManager.play_sfx("win")
    player.play_victory()

    var stars: int = 1
    var chip_ratio: float = 1.0 if total_chips == 0 else float(collected_chips) / float(total_chips)
    if chip_ratio >= 0.8:
        stars += 1
    if elapsed_time <= par_time or not player.took_damage:
        stars += 1

    GameManager.complete_level(chapter_num, level_num, stars)

    # Siapkan teks hasil sebelum animasi iris selesai
    next_btn.visible = true
    if level_num == GameManager.LEVELS_PER_CHAPTER:
        popup_title.text = "CHAPTER %d SELESAI!" % chapter_num
        popup_desc.text = "Nektar: %d/%d | Waktu: %.1fs" % [collected_chips, total_chips, elapsed_time]
        next_btn.text = "Cerita Akhir"
    else:
        popup_title.text = "LEVEL %d-%02d LULUS!" % [chapter_num, level_num]
        popup_desc.text = "Nektar: %d/%d | Waktu: %.1fs" % [collected_chips, total_chips, elapsed_time]
        next_btn.text = "Lanjut"
    popup_stars.text = "★".repeat(stars) + "☆".repeat(3 - stars)

    # Jalankan Black Screen Iris Spotlight fokus ke Momo yang sedang menari riang!
    if victory_confetti:
        victory_confetti.position = player.global_position + Vector2(0.0, -14.0)
        victory_confetti.emitting = true

    var screen_pos: Vector2 = player.get_global_transform_with_canvas().origin
    var uv_c := Vector2(clampf(screen_pos.x / 480.0, 0.08, 0.92), clampf((screen_pos.y - 4.0) / 270.0, 0.10, 0.90))
    victory_iris_mat.set_shader_parameter("center", uv_c)
    victory_iris_mat.set_shader_parameter("active", 1.0)
    victory_iris_mat.set_shader_parameter("radius", 2.15)

    var iris_tw := create_tween()
    iris_tw.tween_method(_set_victory_iris_radius, 2.15, 0.21, 0.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
    iris_tw.tween_interval(1.15)
    iris_tw.tween_callback(_show_victory_popup)

func _on_player_died() -> void:
    if level_finished or level_failed:
        return
    level_failed = true
    if mobile_layer:
        mobile_layer.visible = false
    AudioManager.play_sfx("lose")
    popup_panel.position = Vector2(120, 74)
    popup_panel.visible = true
    popup_title.text = "COBA LAGI"
    popup_stars.text = "☆☆☆"
    popup_desc.text = "Minimal 1 Bintang untuk lanjut."
    next_btn.visible = false

func _on_next_pressed() -> void:
    AudioManager.play_sfx("click")
    if level_num == GameManager.LEVELS_PER_CHAPTER:
        emit_signal("request_chapter_outro", chapter_num)
    else:
        emit_signal("request_level", chapter_num, level_num + 1)