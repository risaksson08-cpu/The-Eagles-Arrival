extends ProgressBar

# Hämtar variabler från Hurtboxen
@onready var hurtbox: Hurtbox = $"../../Player/Hurtbox"

# Tar emot signaler
func _ready():
	hurtbox.health_change.connect(update)
	
	update()

# Updaterar healthbaren visuellt
func update():
	@warning_ignore("integer_division")
	value = hurtbox.current_health * 100 / hurtbox.max_health
