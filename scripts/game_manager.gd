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
										return 
										keys_collected += 1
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
												return
												health = clampi(health - maxi(amount, 0), 0, MAX_HEALTH)
												health_changed.emit(health)
												show_message("%s attacked you! -%d health" % [source, amount], 1.5)
												if health <= 0:
																lose_game()
																
												func heal_player(amount: int) -> void:
												if is_won or is_lost:
												return
												health = clampi(health + maxi(amount, 0), 0, MAX_HEALTH)
												health_changed.emit(health)
																		
												func win_game() -> void:
												if is_won or is_lost:
												return
												is_won = true
												is_running = false
												get_tree().paused = false
												game_won.emit()
												show_message("You escaped... this time.", 5.0)
																				
												func lose_game() -> void:
												if is_won or is_lost:
												return
												is_lost = true
												is_running = false
												get_tree().paused = false
												game_lost.emit()
																						
												func show_message(message: String, duration: float = 2.0) -> void:
												last_message = messagemessage_requested.emit(message, duration)
																							
												func set_difficulty(value: String) -> void:
												difficulty = value
												match difficulty:
													"Easy":
														MAX_HEALTH
													"Hard":
														pass
													_:
														pass
																												
												func get_health_ratio() -> float:
												return float(health) / float(MAX_HEALTH)
																													
												func get_key_ratio() -> float:
												return float(keys_collected) / float(REQUIRED_KEYS)
																														
												func get_formatted_time() -> String:
												var minutes := int(elapsed_seconds) / 60
												var seconds := int(elapsed_seconds) % 60
												return "%02d:%02d" % [minutes, seconds]
																															
												func debug_add_key() -> void:
												collect_key("Debug key")
																																
												func debug_damage() -> void:
												damage_player(10, "Debug test")
										
