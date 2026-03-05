extends Area2D
signal hit
@export var explosion_scene : PackedScene
@export var speed = 400 # velocidad normal
@export var dash_speed := 800.0
@export var double_tap_time := 0.50
@export var dash_duration := 0.2
@export var projectile_scene : PackedScene
@export var max_shots = 7
@export var cooldown_time = 0.25
@export var reload_time = 2.0
var current_power: String = "none"
var power_time_left: float = 0.0
var current_shots = 7
var can_shoot = true
var reloading = false

var screen_size

var last_tap_right := 0.0
var last_tap_left := 0.0
var is_dashing := false
var dash_timer := 0.0
var dash_direction := 0

func _ready():
	print("Player listo")
	screen_size = get_viewport().get_visible_rect().size
	print("Screen size: ", screen_size)

func _process(delta):
	var velocity = Vector2.ZERO
	var current_time = Time.get_ticks_msec() / 1000.0
	if Input.is_action_just_pressed("shoot") and can_shoot and current_shots > 0:
		shoot()
		
	if current_power != "none":
		power_time_left -= delta
	if power_time_left <= 0:
		deactivate_power()
		
	# -------- DETECCIÓN DOUBLE TAP --------
	if Input.is_action_just_pressed("move_right"):
		if current_time - last_tap_right <= double_tap_time:
			start_dash(1)
		last_tap_right = current_time

	if Input.is_action_just_pressed("move_left"):
		if current_time - last_tap_left <= double_tap_time:
			start_dash(-1)
		last_tap_left = current_time

	# -------- MOVIMIENTO NORMAL --------
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1

	# -------- APLICAR DASH --------
	if is_dashing:
		velocity.x = dash_direction
		dash_timer -= delta
		if dash_timer <= 0:
			is_dashing = false

	# -------- NORMALIZAR --------
	if velocity.length() > 0:
		if is_dashing:
			velocity = velocity.normalized() * dash_speed
		else:
			velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()

	position += velocity * delta
	position = position.clamp(Vector2.ZERO, screen_size)

	# -------- ANIMACIONES --------
	if current_power == "ira":
		$AnimatedSprite2D.animation = "horns"
		$AnimatedSprite2D.play()
	else:
		if velocity.x != 0:
			$AnimatedSprite2D.animation = "walk"
			$AnimatedSprite2D.flip_v = false
			$AnimatedSprite2D.flip_h = velocity.x < 0
			$AnimatedSprite2D.play()
		elif velocity.y != 0:
			$AnimatedSprite2D.animation = "up"
			$AnimatedSprite2D.flip_v = velocity.y > 0
			$AnimatedSprite2D.play()
		else:
			$AnimatedSprite2D.stop()

func start_dash(direction):
	is_dashing = true
	dash_timer = dash_duration
	dash_direction = direction

func _on_body_entered(body):
	if body.is_in_group("enemy"):
		if current_power == "rebelion":
			var explosion = explosion_scene.instantiate()
			explosion.global_position = body.global_position
			get_tree().current_scene.add_child(explosion)
			body.queue_free()
			return
		hide()
		hit.emit()
		$CollisionShape2D.set_deferred("disabled", true)

func start(pos):
	position = pos
	show()
	$CollisionShape2D.set_deferred("disabled", false)
	"""
func shoot():
	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	var mouse_pos = get_global_mouse_position()
	var dir = (mouse_pos - global_position).normalized()
	projectile.direction = dir
	get_tree().current_scene.add_child(projectile)


	"""	
func shoot():
	can_shoot = false
	current_shots -= 1

	var mouse_pos = get_global_mouse_position()
	var base_dir = (mouse_pos - global_position).normalized()

	if current_power == "ira":
		shoot_triple(base_dir)
	else:
		spawn_projectile(base_dir)

	await get_tree().create_timer(cooldown_time).timeout
	can_shoot = true

	if current_shots <= 0 and not reloading:
		reload()
		
func reload():
	reloading = true
	print("Recargando...")
	
	await get_tree().create_timer(reload_time).timeout
	current_shots = max_shots
	reloading = false
	print("7 pecados restaurados")
	
func spawn_projectile(direction: Vector2):
	var projectile = projectile_scene.instantiate()
	projectile.global_position = global_position
	projectile.direction = direction
	get_tree().current_scene.add_child(projectile)

func shoot_triple(base_dir: Vector2):
	var angle_offset = 0.25
	
	spawn_projectile(base_dir)
	spawn_projectile(base_dir.rotated(angle_offset))
	spawn_projectile(base_dir.rotated(-angle_offset))
	
func activate_power(power_name: String, duration: float):
	#print("Poder activado:", power_name)
	if current_power != "none":
		return
	current_power = power_name
	power_time_left = duration
	if power_name == "rebelion":
		$PointLight2D.enabled = true
	if power_name == "dominio":
		$AuraVerde.visible = true
		slow_enemies()

func deactivate_power():
	if current_power == "rebelion":
		$PointLight2D.enabled = false
	if current_power == "dominio":
		$AuraVerde.visible = false
		restore_enemies_speed()
	current_power = "none"
func slow_enemies():
	var enemies = get_tree().get_nodes_in_group("enemy")
	for e in enemies:
		e.slow_down()
		
func restore_enemies_speed():
	var enemies = get_tree().get_nodes_in_group("enemy")
	for e in enemies:
		e.restore_speed()
