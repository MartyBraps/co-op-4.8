extends Control
class_name GUI

@onready var hud: Control = $HUD
@onready var health_bar: ProgressBar = $HUD/MarginContainer/HealthBarContainer/HealthBar
@onready var multiplayer_id: Label = $HUD/MarginContainer/MultiplayerID


func update_health_bar(health_value):
	health_bar.value = health_value
