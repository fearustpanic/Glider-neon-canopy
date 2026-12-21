class_name Player
extends CharacterBody2D

const PixelArtLib = preload("res://scripts/graphics/pixel_art.gd")

@export var move_speed := 135.0
@export var jump_velocity := -265.0
@export var gravity := 760.0
@export var glide_max_fall_speed := 38.0
@export var glide_horizontal_boost := 1.25
@export var wall_slide_speed := 34.0
@export var max_hp := 3

var hp: int = max_hp
var took_damage: bool = false
var wind_vector: Vector2 = Vector2.ZERO
var ambient_crosswind: float = 0.0
var is_gliding: bool = false
var was_gliding: bool = false
var coyote_timer: float = 0.0
var jump_buffer: float = 0.0
var wall_jump_lock: float = 0.0
var invuln_timer: float = 0.0
var shake_strength: float = 0.0
var is_dead: bool = false

var sprite: AnimatedSprite2D
var glide_particles: CPUParticles2D
var cam: Camera2D

signal health_changed(current_hp: int)
signal player_died

func _ready() -> void:
    add_to_group("player")
    collision_layer = 2
    collision_mask = 1

    var col := CollisionShape2D.new()
    var shape := RectangleShape2D.new()
    shape.size = Vector2(10, 12)
    col.shape = shape
    col.position = Vector2(0, 1)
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
    glide_particles.color = Color.from_string(str(GameManager.custom_glider.get("glow", "#7ef9ff")), Color(0.5, 0.98, 1.0))
    add_child(glide_particles)

    cam = Camera2D.new()
    cam.position_smoothing_enabled = true
    cam.position_smoothing_speed = 7.0
    cam.limit_left = 0
    cam.limit_top = -140
    cam.limit_bottom = 310
    add_child(cam)

func _physics_process(delta: float) -> void:
    if is_dead:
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

    var direction: float = Input.get_axis("move_left", "move_right")

    if is_on_floor():
        coyote_timer = 0.12
    else:
        coyote_timer -= delta

    if Input.is_action_just_pressed("jump"):
        jump_buffer = 0.12
    else:
        jump_buffer -= delta

    if wall_jump_lock > 0.0:
        wall_jump_lock -= delta

    var on_climbable_wall: bool = false
    if is_on_wall() and not is_on_floor() and direction != 0:
        var wall_col := get_last_slide_collision()
        if wall_col == null or not wall_col.get_collider().is_in_group("ice_wall"):
            on_climbable_wall = true

    if jump_buffer > 0.0 and coyote_timer > 0.0:
        velocity.y = jump_velocity
        coyote_timer = 0.0
        jump_buffer = 0.0
        _squash(Vector2(0.8, 1.25))
        AudioManager.play_sfx("jump")
    elif jump_buffer > 0.0 and on_climbable_wall:
        var n := get_wall_normal()
        velocity.x = n.x * move_speed * 1.35
        velocity.y = jump_velocity * 0.94
        wall_jump_lock = 0.14
        jump_buffer = 0.0
        _squash(Vector2(0.8, 1.25))
        AudioManager.play_sfx("jump")

    is_gliding = (not is_on_floor()) and Input.is_action_pressed("jump") and (velocity.y > -20.0 or wind_vector.y < 0.0)
    if is_gliding and not was_gliding:
        AudioManager.play_sfx("glide")
    was_gliding = is_gliding

    if not is_on_floor():
        velocity.y += gravity * delta
        if is_gliding:
            velocity.y = minf(velocity.y, glide_max_fall_speed)
            if wind_vector != Vector2.ZERO:
                velocity += wind_vector * delta
                velocity.y = maxf(velocity.y, -195.0)
            velocity.x += ambient_crosswind * delta
        elif on_climbable_wall and velocity.y > 0.0:
            velocity.y = minf(velocity.y, wall_slide_speed)

    if wall_jump_lock <= 0.0:
        var target_speed: float = move_speed * (glide_horizontal_boost if is_gliding else 1.0)
        if direction != 0:
            velocity.x = move_toward(velocity.x, direction * target_speed, 950.0 * delta)
            sprite.flip_h = direction < 0
        else:
            velocity.x = move_toward(velocity.x, 0.0, 650.0 * delta)

    var was_in_air: bool = not is_on_floor()
    move_and_slide()
    if was_in_air and is_on_floor():
        _squash(Vector2(1.22, 0.82))

    if global_position.y > 320.0:
        apply_damage(99)

    _update_visuals(on_climbable_wall)

func _update_visuals(on_wall: bool) -> void:
    glide_particles.emitting = is_gliding
    glide_particles.direction = Vector2(1.0 if sprite.flip_h else -1.0, 0.25)
    if is_gliding:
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

func bounce(force: float = -340.0) -> void:
    velocity.y = force
    is_gliding = false
    _squash(Vector2(0.75, 1.3))

func add_wind(force: Vector2) -> void:
    wind_vector += force

func remove_wind(force: Vector2) -> void:
    wind_vector -= force

func apply_damage(amount: int = 1) -> void:
    if is_dead:
        return
    if amount < 50 and invuln_timer > 0.0:
        return
    hp = maxi(0, hp - amount)
    took_damage = true
    invuln_timer = 1.1
    shake_strength = 4.5
    AudioManager.play_sfx("hurt")
    emit_signal("health_changed", hp)
    if hp <= 0:
        is_dead = true
        emit_signal("player_died")