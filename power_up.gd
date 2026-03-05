extends Area2D

@export var power_type: String = "ira"
@export var duration: float = 6.0
@export var texture_ira: Texture2D
@export var texture_dominio: Texture2D
@export var texture_rebelion: Texture2D

func _ready():
	
	setup_visual()

func setup_visual():
	if power_type == "ira":
		$Sprite2D.texture = texture_ira
	elif power_type == "dominio":
		$Sprite2D.texture = texture_dominio
	elif power_type == "rebelion":
		$Sprite2D.texture = texture_rebelion
		'''
func _on_body_entered(body):
	if body.is_in_group("player"):
		body.activate_power(power_type, duration)
		queue_free()'''
func _on_area_entered(area):
	if area.is_in_group("player"):
		$AudioStreamPlayer2D.play()
		area.activate_power(power_type, duration)
		await $AudioStreamPlayer2D.finished
		get_parent().powerup_instance = null
		queue_free()
