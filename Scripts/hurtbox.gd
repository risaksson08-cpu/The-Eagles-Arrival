extends Area2D

class_name Hurtbox

# Låter skripten skicka signaler
signal health_change

# Definerar maxhälsa och nuvarande hälsa
@export var max_health = 100
@onready var current_health: int = max_health

# Tidvariabel
@export var time = 0.0

# Variabel för att bestämma om man ska ta skada eller inte
var is_in_obstacle = false

# Kallas på när noden laddas in i trädet
func _ready() -> void:
	body_entered.connect(_on_body_entered)
	
	body_exited.connect(_on_body_exited)
	
	health_change.emit()

# Gör att man tar skada av att göra kontakt med ett hinder
func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		is_in_obstacle = true
		_take_damage()

# Gör att man slutar ta skada när man slutar göra kontakt med ett hinder
func _on_body_exited(body: Node2D) -> void:
	if body is TileMapLayer:
		is_in_obstacle = false

# Funktion som signalerar att man tagit skada och hur mycket
func _take_damage():
	current_health -= 1
	health_change.emit()
	if current_health == 0:
		get_tree().change_scene_to_file("res://Scenes/game_over.tscn")
		is_in_obstacle = false

# Gör att man tar skada när man står i ett hinder
func _physics_process(delta: float) -> void:
	if is_in_obstacle:
		time += delta 
		if time > 1:
			time = 0
			_take_damage()
	else:
		time = 0.0
	
