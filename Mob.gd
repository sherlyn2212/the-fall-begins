extends RigidBody2D
var slow_factor := 1.0
var base_velocity: Vector2
var original_speed := 0.0
# Called when the node enters the scene tree for the first time.
func _ready():
	original_speed = linear_velocity.length()
	var mob_types = Array($AnimatedSprite2D.sprite_frames.get_animation_names())
	$AnimatedSprite2D.animation = mob_types.pick_random()
	$AnimatedSprite2D.play()
	base_velocity = linear_velocity


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
func _on_visible_on_screen_notifier_2d_screen_exited():
	queue_free()
	
func slow_down():
	slow_factor = 0.2
	$AnimatedSprite2D.speed_scale = 0.5

func restore_speed():
	slow_factor = 1.0
	$AnimatedSprite2D.speed_scale = 1.0

func _physics_process(delta):
	if linear_velocity.length() > 0:
		var dir = linear_velocity.normalized()
		linear_velocity = dir * original_speed * slow_factor
