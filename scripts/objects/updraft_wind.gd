extends Area2D

@export var wind_force := Vector2(0, -1400.0) # Dorong ke atas saat Pip meluncur

func _ready() -> void:
    body_entered.connect(_on_body_entered)
    body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
    if body.is_in_group("player"):
        body.wind_vector += wind_force

func _on_body_exited(body: Node2D) -> void:
    if body.is_in_group("player"):
        body.wind_vector -= wind_force