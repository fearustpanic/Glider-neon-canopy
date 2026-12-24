class_name Player
extends CharacterBody2D

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

@export var move_speed := 138.0
@export var jump_velocity := -282.0
@export var gravity := 760.0
@export var glide_max_fall_speed := 36.0
@export var glide_horizontal_boost := 1.28
@export var wall_slide_speed := 34.0
@export var max_hp := 3
@export var max_stamina := 100.0

var hp: int = max_hp
var stamina: float = max_stamina
var took_damage: bool = false
var wind_vector: Vector2 = Vector2.ZERO
var ambient_crosswind: float = 0.0
var is_gliding: bool = false
var was_gliding: bool = false
var is_diving: bool = false
var can_dash: bool = true
var dash_timer: float = 0.0
var dash_cooldown: float = 0.0
var dash_dir: float = 1.0
var afterimage_timer: float = 0.0

var coyote_timer: float = 0.0
var jump_buffer: float = 0.0
var wall_jump_lock: float = 0.0
var invuln_timer: float = 0.0
var shake_strength: float = 0.0
var is_dead: bool = false
var is_victory: bool = false
var dance_timer: float = 0.0
var dance_hop_cd: float = 0.25

var sprite: AnimatedSprite2D
var glide_particles: CPUParticles2D
var cam: Camera2D
var wing_glow_color: Color = Color(0.5, 0.98, 1.0)

signal health_changed(current_hp: int)
signal stamina_changed(current_stamina: float, dash_ready: bool)
signal player_died
signal ground_slammed

func _ready() -> void:
    add_to_group("player")
    collision_layer = 2
    collision_mask = 1

    wing_glow_color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.5, 0.98, 1.0))

    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(10, 14)
    col.shape = shape
    col.position = Vector2(0, 2)
    add_child(col)

    sprite = AnimatedSprite2D.new()
    sprite.sprite_frames = PixelArtLib.create_player_frames(GameManager.custom_glider)
    sprite.play("idle")
    add_child(sprite)

    glide_particles = CPUParticles2D.new()
    glide_particles.emitting = false
    glide_particles.amount = 18
    glide_particles.lifetime = 0.35
    glide_particles.direction = Vector2(-1, 0.2)
    glide_particles.spread = 25.0
    glide_particles.initial_velocity_min = 12.0
    glide_particles.initial_velocity_max = 35.0
    glide_particles.gravity = Vector2.ZERO
    glide_particles.scale_amount_min = 1.5
    glide_particles.scale_amount_max = 2.5
    glide_particles.color = wing_glow_color
    add_child(glide_particles)

    cam = Camera2D.new()
    cam.position_smoothing_enabled = true
    cam.position_smoothing_speed = 7.0
    cam.limit_left = 0
    cam.limit_top = -120
    cam.limit_bottom = 354
    add_child(cam)

func _physics_process(delta: float) -> void:
    if is_dead:
        return

    if is_victory:
        dance_timer += delta
        sprite.modulate.a = 1.0
        cam.offset = Vector2.ZERO
        velocity.x = move_toward(velocity.x, 0.0, 700.0 * delta)
        if not is_on_floor():
            velocity.y += gravity * delta
        else:
            dance_hop_cd -= delta
            if dance_hop_cd <= 0.0:
                dance_hop_cd = 0.42
                velocity.y = -115.0
                sprite.flip_h = not sprite.flip_h
                _squash(Vector2(0.86, 1.18))
        move_and_slide()
        sprite.play("victory")
        sprite.rotation = sin(dance_timer * 10.0) * 0.12
        glide_particles.emitting = true
        glide_particles.direction = Vector2(0, -1)
        glide_particles.spread = 160.0
        return

    if invuln_timer > 0.0:
        invuln_timer -= delta
        sprite.modulate.a = 0.35 if int(invuln_timer * 20) % 2 == 0 else 1.0
    else:
        sprite.modulate.a = 1.0

    if shake_strength > 0.0:
        shake_strength = maxf(0.0, shake_strength - 18.0 * delta)
        cam.offset = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
    else:
        cam.offset = Vector2.ZERO

    if dash_cooldown > 0.0:
        dash_cooldown -= delta

    var direction: float = Input.get_axis("move_left", "move_right")

    # --- 1. EKSEKUSI AIR DASH / WIND SWOOP (Shift / X / J) ---
    if Input.is_action_just_pressed("dash") and can_dash and dash_cooldown <= 0.0:
        can_dash = false
        dash_timer = 0.16
        dash_cooldown = 0.30
        is_diving = false
        is_gliding = false
        if direction != 0.0:
            dash_dir = signf(direction)
        else:
            dash_dir = -1.0 if sprite.flip_h else 1.0
        sprite.flip_h = dash_dir < 0.0
        velocity = Vector2(dash_dir * 325.0, -10.0)
        shake_strength = 2.2
        _squash(Vector2(1.38, 0.72))
        AudioManager.play_sfx("dash")
        emit_signal("stamina_changed", stamina, can_dash)

    if dash_timer > 0.0:
        dash_timer -= delta
        velocity = Vector2(dash_dir * 325.0, 0.0)
        afterimage_timer -= delta
        if afterimage_timer <= 0.0:
            afterimage_timer = 0.032
            _spawn_afterimage()
        move_and_slide()
        sprite.play("dash")
        glide_particles.emitting = true
        return

    # --- 2. STATUS LANTAI, COYOTE TIME & RESET SKILL ---
    if is_on_floor():
        coyote_timer = 0.12
        stamina = max_stamina
        can_dash = true
    else:
        coyote_timer -= delta

    if Input.is_action_just_pressed("jump"):
        jump_buffer = 0.12
    else:
        jump_buffer -= delta

    if wall_jump_lock > 0.0:
        wall_jump_lock -= delta

    # Turun mulus dari pijakan kayu 1-arah (Lantai 2 -> Lantai 1) saat tekan S / Bawah di atas pijakan
    if is_on_floor() and Input.is_action_just_pressed("dive"):
        var on_one_way: bool = false
        for ci in range(get_slide_collision_count()):
            var c := get_slide_collision(ci)
            if c and c.get_collider() and c.get_collider().is_in_group("one_way_plat"):
                on_one_way = true
                break
        if on_one_way:
            position.y += 5.0
            velocity.y = 45.0
            return

    # --- 3. DIVE SMASH / TUKIK TAJAM (S / Panah Bawah di udara) ---
    if not is_on_floor() and Input.is_action_just_pressed("dive") and not is_diving:
        is_diving = true
        is_gliding = false
        velocity.y = 355.0
        velocity.x *= 0.35
        _squash(Vector2(0.70, 1.38))
        AudioManager.play_sfx("dive")

    var on_climbable_wall: bool = false
    if is_on_wall() and not is_on_floor() and direction != 0.0 and not is_diving:
        var wall_col := get_last_slide_collision()
        if wall_col == null or not wall_col.get_collider().is_in_group("ice_wall"):
            on_climbable_wall = true

    # Lompat & Wall Jump
    if jump_buffer > 0.0 and coyote_timer > 0.0:
        velocity.y = jump_velocity
        coyote_timer = 0.0
        jump_buffer = 0.0
        is_diving = false
        _squash(Vector2(0.8, 1.25))
        AudioManager.play_sfx("jump")
    elif jump_buffer > 0.0 and on_climbable_wall:
        var n := get_wall_normal()
        velocity.x = n.x * move_speed * 1.35
        velocity.y = jump_velocity * 0.94
        wall_jump_lock = 0.14
        jump_buffer = 0.0
        stamina = minf(max_stamina, stamina + 28.0)
        _squash(Vector2(0.8, 1.25))
        AudioManager.play_sfx("jump")

    # --- 4. MELUNCUR DENGAN STAMINA ---
    is_gliding = (not is_on_floor()) and (not is_diving) and Input.is_action_pressed("jump") and (velocity.y > -20.0 or wind_vector.y < 0.0) and stamina > 0.0
    if is_gliding and not was_gliding:
        AudioManager.play_sfx("glide")
    was_gliding = is_gliding

    if not is_on_floor():
        if is_diving:
            velocity.y = minf(velocity.y + gravity * 1.5 * delta, 420.0)
            afterimage_timer -= delta
            if afterimage_timer <= 0.0:
                afterimage_timer = 0.04
                _spawn_afterimage()
        else:
            velocity.y += gravity * delta
            if is_gliding:
                velocity.y = minf(velocity.y, glide_max_fall_speed)
                if wind_vector.y < 0.0:
                    stamina = minf(max_stamina, stamina + 55.0 * delta)
                else:
                    stamina = maxf(0.0, stamina - 34.0 * delta)
                if wind_vector != Vector2.ZERO:
                    velocity += wind_vector * delta
                    velocity.y = maxf(velocity.y, -200.0)
                velocity.x += ambient_crosswind * delta
            elif on_climbable_wall and velocity.y > 0.0:
                velocity.y = minf(velocity.y, wall_slide_speed)

    # Gerakan Horizontal
    if wall_jump_lock <= 0.0 and not is_diving:
        var target_speed: float = move_speed * (glide_horizontal_boost if is_gliding else 1.0)
        if direction != 0.0:
            velocity.x = move_toward(velocity.x, direction * target_speed, 980.0 * delta)
            sprite.flip_h = direction < 0.0
        else:
            velocity.x = move_toward(velocity.x, 0.0, 680.0 * delta)

    var was_in_air: bool = not is_on_floor()
    var was_diving_before: bool = is_diving
    move_and_slide()

    if was_in_air and is_on_floor():
        if was_diving_before:
            is_diving = false
            shake_strength = 3.2
            _squash(Vector2(1.38, 0.68))
            emit_signal("ground_slammed")
        else:
            _squash(Vector2(1.22, 0.82))

    if global_position.y > 346.0:
        apply_damage(99)

    emit_signal("stamina_changed", stamina, can_dash)
    _update_visuals(on_climbable_wall)

func _spawn_afterimage() -> void:
    if not get_parent() or not sprite.sprite_frames:
        return
    var ghost := Sprite2D.new()
    ghost.texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
    ghost.global_position = global_position
    ghost.flip_h = sprite.flip_h
    ghost.modulate = wing_glow_color * Color(1.1, 1.1, 1.1, 0.65)
    ghost.z_index = -1
    get_parent().add_child(ghost)
    var tw := ghost.create_tween()
    tw.tween_property(ghost, "modulate:a", 0.0, 0.18)
    tw.tween_callback(ghost.queue_free)

func _update_visuals(on_wall: bool) -> void:
    glide_particles.emitting = is_gliding or is_diving
    glide_particles.direction = Vector2(1.0 if sprite.flip_h else -1.0, 0.25)
    if is_diving:
        sprite.play("dive")
    elif is_gliding:
        sprite.play("glide")
    elif on_wall:
        sprite.play("wall")
    elif not is_on_floor():
        sprite.play("jump")
    elif absf(velocity.x) > 8.0:
        sprite.play("run")
    else:
        sprite.play("idle")

func _squash(target_scale: Vector2) -> void:
    sprite.scale = target_scale
    var tw := create_tween()
    tw.tween_property(sprite, "scale", Vector2.ONE, 0.14)

func is_dashing() -> bool:
    return dash_timer > 0.0

func is_attacking() -> bool:
    return dash_timer > 0.0 or is_diving

func refill_air_abilities() -> void:
    stamina = max_stamina
    can_dash = true
    dash_cooldown = 0.0
    emit_signal("stamina_changed", stamina, can_dash)

func boost_ring(boost_vel: Vector2) -> void:
    velocity = boost_vel
    is_diving = false
    dash_timer = 0.0
    refill_air_abilities()
    shake_strength = 2.6
    _squash(Vector2(1.32, 0.74))

func bounce(force: float = -340.0) -> void:
    velocity.y = force
    is_gliding = false
    is_diving = false
    refill_air_abilities()
    _squash(Vector2(0.75, 1.3))

func add_wind(force: Vector2) -> void:
    wind_vector += force

func remove_wind(force: Vector2) -> void:
    wind_vector -= force

func apply_damage(amount: int = 1) -> void:
    if is_dead or is_victory:
        return
    if amount < 50 and (invuln_timer > 0.0 or dash_timer > 0.0):
        return
    hp = maxi(0, hp - amount)
    took_damage = true
    is_diving = false
    invuln_timer = 1.15
    shake_strength = 4.8
    AudioManager.play_sfx("hurt")
    emit_signal("health_changed", hp)
    if hp <= 0:
        is_dead = true
        emit_signal("player_died")

func play_victory() -> void:
    is_victory = true
    is_gliding = false
    is_diving = false
    dash_timer = 0.0
    sprite.modulate.a = 1.0
    velocity = Vector2(0.0, -140.0)
    sprite.play("victory")