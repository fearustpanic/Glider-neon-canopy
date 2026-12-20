extends CharacterBody2D

@export var move_speed := 130.0
@export var jump_velocity := -260.0
@export var gravity := 780.0
@export var glide_max_fall_speed := 42.0
@export var glide_horizontal_boost := 1.25
@export var wall_slide_speed := 30.0
@export var max_hp := 3

var hp: int = max_hp
var took_damage: bool = false
var wind_vector: Vector2 = Vector2.ZERO
var is_gliding: bool = false
var coyote_timer: float = 0.0
const COYOTE_TIME := 0.12

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var glide_particles: GPUParticles2D = $GlideParticles

signal health_changed(current_hp: int)
signal player_died

func _physics_process(delta: float) -> void:
	var direction := Input.get_axis("ui_left", "ui_right")

	# Coyote time agar lompatan di tepi platform terasa responsif
	if is_on_floor():
		coyote_timer = COYOTE_TIME
	else:
		coyote_timer -= delta

	# Mekanik Lompat
	if Input.is_action_just_pressed("ui_accept") and coyote_timer > 0.0:
		velocity.y = jump_velocity
		coyote_timer = 0.0

	# Mekanik Meluncur (Tahan tombol lompat saat sedang turun di udara)
	is_gliding = (not is_on_floor()) and Input.is_action_pressed("ui_accept") and velocity.y > 0.0

	# Gravitasi & Arus Angin Neon Canopy
	if not is_on_floor():
		velocity.y += gravity * delta
		if is_gliding:
			velocity.y = minf(velocity.y, glide_max_fall_speed)
			velocity += wind_vector * delta
		elif is_on_wall() and direction != 0:
			velocity.y = minf(velocity.y, wall_slide_speed)

	# Gerakan Horizontal
	var current_speed := move_speed * (glide_horizontal_boost if is_gliding else 1.0)
	if direction != 0:
		velocity.x = move_toward(velocity.x, direction * current_speed, 900.0 * delta)
		sprite.flip_h = direction < 0
	else:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)

	move_and_slide()
	_update_visuals()

func _update_visuals() -> void:
	glide_particles.emitting = is_gliding
	if not sprite.sprite_frames:
		return
	if is_gliding and sprite.sprite_frames.has_animation("glide"):
		sprite.play("glide")
	elif not is_on_floor() and sprite.sprite_frames.has_animation("jump"):
		sprite.play("jump")
	elif absf(velocity.x) > 5.0 and sprite.sprite_frames.has_animation("run"):
		sprite.play("run")
	elif sprite.sprite_frames.has_animation("idle"):
		sprite.play("idle")

func apply_damage(amount: int = 1) -> void:
	hp -= amount
	took_damage = true
	emit_signal("health_changed", hp)
	if hp <= 0:
		emit_signal("player_died")