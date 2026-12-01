extends CanvasLayer

@onready var timer_label: Label = $TimerLabel

# Håller koll på klockan
var time_passed: float = 0.0
var is_running: bool = true



func _process(delta: float) -> void:
	
	# Kör klockan
	if not is_running:
		return
		
	time_passed += delta
	
	# Omvandlar tiden till minuter och sekunder
	var minutes: int = int(time_passed) / 60
	var seconds: int = int(time_passed) % 60
	
	# Placerar antal minuter och sekunder i timerns display
	timer_label.text = "%02d:%02d" % [minutes, seconds]

# Stoppar timern om man byter scen
func _exit_tree() -> void:
	stop_timer()

# Stoppar klockan och sparar tiden
func stop_timer() -> void:
	is_running = false
	Global.sparad_tid = timer_label.text

# Startar klockan
func start_timer() -> void:
	is_running = true
