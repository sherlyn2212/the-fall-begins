extends CharacterBody2D

@export var speed := 180.0
var player
var original_speed

func _ready():
	player = get_parent().get_node("Player")
	$AnimatedSprite2D.play("walk")
	original_speed = speed

func slow_down():
	speed *= 0.5

func restore_speed():
	speed = original_speed

func _physics_process(delta):
	if player:
		var dir = (player.global_position - global_position).normalized()
		velocity = dir * speed
		move_and_slide()

func reduce_speed():
	speed *= 0.5
