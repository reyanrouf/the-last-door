extends Node
## THE LAST DOOR - global game state.
## Add this file as an Autoload named "GameManager".

signal health_changed(value: int)
signal keys_changed(value: int, total: int)
signal objective_changed(message: String)
signal message_requested(message: String, duration: float)
signal game_won
signal game_lost
signal game_started

const MAX_HEALTH: int = 100
const REQUIRED_KEYS: int = 3

var health: int = MAX_HEALTH
var keys_collected: int = 0
var is_running: bool = false
var is_paused: bool = false
var is_won: bool = false
var is_lost: bool = false
var elapsed_seconds: float = 0.0
var last_message: String = ""
var difficulty: String = "Normal"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	reset_state()
	
func _process(delta: float) -> void:
	if is_running and not is_paused and not is_won and not is_lost:
		elapsed_seconds += delta
func reset_state() -> void:
				health = MAX_HEALTH
				keys_collected = 0
				is_running = false
				is_paused = false
				is_won = false
				is_lost = false
				elapsed_seconds = 0.0
				last_message = ""
				get_tree().paused = false
				health_changed.emit(health)
				keys_changed.emit(keys_collected, REQUIRED_KEYS)
				objective_changed.emit("Find all three keys and escape.")
				
func start_game() -> void:
					reset_state()
					is_running = true
					game_started.emit()
					show_message("Find three keys. Do not let it catch you.", 4.0)
					
func pause_game(value: bool) -> void:
						if is_won or is_lost or not is_running:
							return
						is_paused = value 
						get_tree().paused = value
func collect_key(key_label: String = "Key") -> void:
								if not is_running or is_won or is_lost:
									return
									if keys_collected >= REQUIRED_KEYS:
										return keys_collected += 1
										keys_changed.emit(keys_collected, REQUIRED_KEYS)
										show_message("%s collected (%d/%d)" % [
											key_label, keys_collected, REQUIRED_KEYS
											], 2.5)
											if keys_collected == REQUIRED_KEYS:
												objective_changed.emit("All keys found. Reach the exit!")
												show_message("You have all the keys. Find the exit!", 4.0)
												
												func has_all_keys() -> bool:
													return keys_collected >= REQUIRED_KEYS
													func damage_player(amount: int, source: String = "The creature") -> void:
														if not is_running or is_won or is_lost:
															
										
