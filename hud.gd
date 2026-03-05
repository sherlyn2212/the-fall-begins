extends CanvasLayer
var score 
# Notifies `Main` node that the button has been pressed
signal start_game
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func show_message(text):
	$Message.text = text
	$Message.show()
	$MessageTimer.start()

func show_game_over(final_score):
	#ahora tengo unproblema lo de las print("⚠️ HUD.show_game_over LLAMADO")
	$GameOverMenu.visible = true
	$GameOverMenu/FinalScoreLabel.text = "Score: " + str(final_score)
	
func update_score(score):
	$ScoreLabel.text = str(score)
	
func _on_start_button_pressed():
	$StartButton.hide()
	start_game.emit()

func _on_message_timer_timeout():
	$Message.hide()


func _on_reanudar_pressed() -> void:
	get_tree().paused = false
	$PauseMenu.visible = false
	
func _input(event):
	if event.is_action_pressed("ui_cancel"):
		toggle_pause()

func toggle_pause():
	print("TOGGLE PAUSE EJECUTADO")
	if get_tree().paused:
		get_tree().paused = false
		$PauseMenu.visible = false
	else:
		get_tree().paused = true
		$PauseMenu.visible = true
	"""
func show_game_over_screen(final_score):
	$GameOverMenu.visible = true
	$GameOverMenu/FinalScoreLabel.text = "Score: " + str(final_score)

"""	
func _on_retry_button_pressed():
	get_tree().paused = false
	get_tree().reload_current_scene()
	
func update_lives(lives):
	$LivesLabel.text = "Lives: " + str(lives)
