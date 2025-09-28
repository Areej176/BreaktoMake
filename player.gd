extends CharacterBody2D

const SPEED: float = 160.0

func _ready() -> void:
	collision_layer = 1
	collision_mask  = 1
	add_to_group("player")
	var shape: CollisionShape2D = $CollisionShape2D
	if shape:
		shape.disabled = false

func _physics_process(_delta: float) -> void:
	var dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = dir * SPEED
	move_and_slide()
