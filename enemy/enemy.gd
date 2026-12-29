extends Area2D

const SPEED := 40.0

@export var patrol_distance := 48.0  # how far it walks each side of its start

var direction := 1.0

@onready var start_x := position.x
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	sprite.play("walk")


func _physics_process(delta: float) -> void:
	position.x += direction * SPEED * delta
	var offset := position.x - start_x
	if absf(offset) >= patrol_distance:
		direction = -signf(offset)
	sprite.flip_h = direction < 0


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("die"):
		body.die()
