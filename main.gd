extends Node

@export var mob_scene: PackedScene
@export var powerup_scene: PackedScene
@onready var screen_size = get_viewport().get_visible_rect().size
@export var hunter_scene : PackedScene

var powerup_instance = null
var score
var lives := 3
var spawn_delay := 8.0   # tiempo para que vuelva a aparecer
var visible_time := 5.0  # tiempo que dura en pantalla
var spawn_running := false

# Called when the node enters the scene tree for the first time.
func _ready():
	new_game()
	randomize()
	spawn_powerup()
	#$Player.hit.connect(_on_player_hit)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_player_hit():
	#print("ANTES de restar:", lives)
	lives -= 1
	#print("DESPUÉS de restar:", lives)
	$HUD.update_lives(lives)

	if lives <= 0:
		print("ENTRÓ A GAME_OVER")
		game_over()
	else:
		$Player.call_deferred("start", $StartPosition.position)

func game_over():
	#print("🔥🔥🔥 GAME_OVER LLAMADO DESDE:", get_stack())
	get_tree().paused = true
	$HUD.show_game_over(score)
	
func new_game():
	score = 0
	lives = 3
	$HUD/GameOverMenu.visible = false
	$HUD.update_lives(lives)
	$Player.start($StartPosition.position)
	$StartTimer.start()
	$HUD.update_score(score)
	$HUD.show_message("Get Ready")
	$Music.play()
func _on_start_timer_timeout():
	$MobTimer.start()
	$ScoreTimer.start()


func _on_score_timer_timeout():
	score += 1
	$HUD.update_score(score)
	if score == 3:
		$PowerSpawnTimer.start()


func _on_mob_timer_timeout():

	var mob
	var chance = randf()
	var is_hunter = false

	if chance < 0.08:
		mob = hunter_scene.instantiate()
		is_hunter = true
	else:
		mob = mob_scene.instantiate()

	var mob_spawn_location = $MobPath/MobSpawnLocation
	mob_spawn_location.progress_ratio = randf()

	mob.position = mob_spawn_location.position

	var direction = mob_spawn_location.rotation + PI / 2
	direction += randf_range(-PI / 4, PI / 4)
	mob.rotation = direction

	# SOLO si NO es hunter le damos velocidad inicial
	if not is_hunter:
		var velocity = Vector2(randf_range(150.0, 250.0), 0.0)
		mob.linear_velocity = velocity.rotated(direction)

	add_child(mob)
'''
	'''
func spawn_powerup():
	if spawn_running:
		return 
	spawn_running = true
	await get_tree().create_timer(spawn_delay).timeout
	if powerup_instance == null:
		powerup_instance = powerup_scene.instantiate()
		var powers = ["ira", "rebelion", "dominio"]
		powerup_instance.power_type = powers.pick_random()
		powerup_instance.setup_visual()
		powerup_instance.position = Vector2(
			randf_range(50, screen_size.x - 50),
			randf_range(50, screen_size.y - 50)
		)
		add_child(powerup_instance)
		despawn_timer()
	spawn_running = false
	print("Spawned power:", powerup_instance.power_type)
func _on_power_spawn_timer_timeout() -> void:
	spawn_powerup() # Replace with function body.

func despawn_timer():
	await get_tree().create_timer(visible_time).timeout
	if powerup_instance != null:
		powerup_instance.queue_free()
		powerup_instance = null
	spawn_powerup() # vuelve a iniciar el ciclo
	"""
func spawn_loop():
	while true:
		await get_tree().create_timer(5.0).timeout
		spawn_powerup()
"""
func _on_powerup_removed():
	powerup_instance = null
