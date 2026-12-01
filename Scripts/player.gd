extends CharacterBody2D

@onready var animated_sprite = $AnimatedSprite2D

# Export variabler låter dig ändra på de medans programmet är igång
# utan att ändra på koden, vilket gör det smidigare att testa olika värden.

# Variabler för gånghastighet samt acceleration och deceleration
@export var walk_speed: float = 150.0
@export_range(0.0, 1.0) var deceleration: float = 0.5
@export_range(0.0, 1.0) var acceleration: float = 0.5

@export var max_fallspeed: float = 500

# Variabler för hopp-hastighet samt double-jump
@export var jump_force: float = -500
@export_range(0, 1) var decelerate_on_jump_release: float = 0.5
@export var double_jump_amount = 1
var double_jump = 0

# Variabler för dash egenskaper
@export var dash_speed: float = 1000
@export var dash_max_distance: float = 300
@export var dash_curve : Curve
@export var dash_cooldown: float = 1

# Dash variabler
var is_dashing = false
var dash_start_position = 0
var dash_direction = 0
var dash_timer = 0



# Byter scenen till Game over screen
func game_over():
	get_tree().change_scene_to_file("res://Scenes/game_over.tscn")




# Kontra _process(delta) är _physics_process(delta) inte beroende av hårdvarans framerate 
# utan har en egen fast uppdateringshastighet vilket ger förutsägbara resultat när man simulerar fysik.

# Innehåller fysiken för alla handlingar man kan göra.
func _physics_process(delta: float) -> void:
	
	# Gravitation
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	# Bestämmer vilken riktning man rör sig åt
	var direction := Input.get_axis("Move_left", "Move_right")
	
	# Max fallhastighet
	if velocity.y > max_fallspeed:
		velocity.y = max_fallspeed
	
	# Hanterar rörelse i sidled
	if direction:
		#velocity.x = direction * walk_speed * acceleration
		velocity.x = move_toward(velocity.x, direction*walk_speed, walk_speed * acceleration)
		
	else:
		velocity.x = move_toward(velocity.x, 0, walk_speed * deceleration)
	

	# Hoppar
	if Input.is_action_just_pressed("Jump") and is_on_floor():
		velocity.y = jump_force
	
	# Fyller på double jump
	if is_on_floor():
		double_jump = double_jump_amount
	
	# Double jump
	if Input.is_action_just_pressed("Jump") and !is_on_floor() and !is_dashing:
		if double_jump > 0:
			velocity.y = jump_force
			double_jump -= 1
	
	# Hoppet blir kortare om man släpper knappen
	if Input.is_action_just_released("Jump") and velocity.y < 0:
		velocity.y *= decelerate_on_jump_release

	
	# Check för uppfyllande kriterier och aktivering av dash
	if Input.is_action_just_pressed("Dash") and direction and not is_dashing and dash_timer <= 0:
		# Om dashen aktiveras, definera dessa variabler.
		is_dashing = true
		dash_start_position = position.x
		dash_direction = direction
		dash_timer = dash_cooldown
	
	#Utför dashen
	if is_dashing:
		
		# Beräknar den färdade distansen från startpositionen. abs gör att värdet alltid är positivt
		var current_distance = abs(position.x - dash_start_position)
		
		# Avbryter dashen om ett av villkåren uppnås
		if current_distance >= dash_max_distance or is_on_wall():
			is_dashing = false
		
		# Beräknar hastighet och riktning för dashen
		else :
			velocity.x = dash_direction * dash_speed * dash_curve.sample(current_distance/dash_max_distance)
			velocity.y = 0
	
	# Nedräkning tills man kan dasha igen
	if dash_timer > 0:
		dash_timer -= delta
	
	# Temporär check för förlust
	if position.y > 1000:
		print("dead")
		game_over()
		
	# Temporär check för vinst
	if position.x > 2000:
		get_tree().change_scene_to_file("res://Scenes/game_won.tscn")
		
	print(velocity.x)

	move_and_slide()
	
# Styr spelarens animationer
	update_animations(direction)
func update_animations(direction: float) -> void:
	
	#Spelaren tittar åt rätt håll
	if direction != 0:
		animated_sprite.flip_h = direction < 0

# Villkor för olika animationer
	if is_dashing:
		animated_sprite.play("Dash")
	elif not is_on_floor():
		animated_sprite.play("Fall")
	elif direction != 0:
		animated_sprite.play("Walk")
	else:
		animated_sprite.play("Idle")
