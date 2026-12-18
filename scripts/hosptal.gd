extends Node3D## Procedurally buis a compact playable hospital level for THE LAST DOOR.
## Create an empty Node3D scene, attach this script, and run it.

const PLAYER_SCRIPT = preload("res://scripts/player.gd")
const MONSTER_SCRIPT = preload("res://scripts/monster.gd")
const INTERACTABLE_SCRIPT = preload("res://scripts/interactable.gd")

var player: CharacterBody3D
var monster: CharacterBody3D
var hud_layer: CanvasLayer
var hud_root: Control
var health_label: Label
var keys_label: Label
var battery_label: Label
var message_label: Label
var objective_label: Label
var center_label: Label
var menu_layer: CanvasLayer
var menu_root: Control
var pause_panel: PanelContainer
var end_overlay: ColorRect
var game_started: bool = false
var message_timer: float = 0.0
var flicker_lights: Array[OmniLight3D] = []
var light_timer: float = 0.0
var mobile_controls: bool = false

func _ready() -> void:
	name = "Hospital"
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_world_environment()
	_connect_game_signals()
	_create_menu()
	_create_hud()
	_show_main_menu()
	
func _process(delta: float) -> void:
		if message_timer > 0.0:
			message_timer -= delta
		if message_timer <= 0.0 and is_instance_valid(message_label):
			message_label.text = ""
		if not game_started or _is_game_paused():
			return
		_update_hud()
		_animate_flicker(delta)
func _is_game_paused() -> bool:
	var gm := _get_game-manager()
	return gm != null and "is_paused" in gm and bool(gm.is_paused)
	
func _is_game_running() -> bool:
		var gm := _get_game_manager()
		return gm != null and "is_running" in gm and bool(gm.is_running)
		
func _get_game_manager() -> Node:
			return get_node_or_null("/root/GameManager")
			
func _connect_game_signals() -> void:
				var gm := _get_game_manager()
				if gm == null:
					push_warning("GameManager autoload not found at /root/GameManager.")
					return
					_safe_connect(gm, "health_changed", _on_health_changed)
					_safe_connect(gm, "keys_changed", _on_keys_changed)
					_safe_connect(gm, "message_requested", _on_message_requested)
					_safe_connect(gm, "objective_changed", _on_objective_changed)
					_safe_connect(gm, "game_won", _on_game_won)
					_safe_connect(gm, "game_lost", _on_game_lost)
					
func _safe_connect(source: Object, signal_name: StringName, target:Callable) -> void:
						if source.has_signal(signal_name) and not source.is_connected(signal_name, target):
							source.connect(signal_name, target)
							
func _setup_world_environment() -> void:
								var world := WorldEnvironment.new()
								world.name = "WorldEnvironment"
								var environment := Environment.new()
								environment.background_mode = Environment.BG_SKY
								var sky := Sky.new()
								var sky_material := ProceduralSkyMaterial.new()
								sky_material.sky_top_color = Color(0.012, 0.016, 0.03)
								sky_material.sky_horizon_color = Color(0.025, 0.028, 0.04)
								sky_material.ground_bottom_color = Color(0.008, 0.009, 0.014)
								sky_material.ground_horizon_color = Color(0.025, 0.028, 0.04)
								sky.sky_material = sky_material
								environment.sky = sky
								environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
								environment.ambient_light_color = Color(0.12, 0.14, 0.19)
								environment.ambient_light_energy = 0.22
								environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
								environment.tonemap_exposure = 0.85
								environment.glow_enabled = true
								environment.glow_intensity = 0.25
								world.environment = environment
								add_child(world)
								
								var moon := DirectionalLight3D.new()
								moon.name = "ColdMoonLight"
								moon.rotation_degrees = Vector3(-35, -25, 0)
								moon.light_color = Color(0.38, 0.48, 0.7)
								moon.light_energy = 0.18
								moon.shadow_enabled = true
								add_child(moon)
								
func _createmenu() -> void:
									menu_layer = CanvasLayer.new()
									menu_layer.name = "MenuLayer"
									menu_layer.process_mode = Node.PROCESS_MODE_ALWAYS
									add_child(menu_layer)
									
									menu_root = Control.new()
									menu_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
									menu_layer.add_child(menu_root)
									
									var shade := ColorRect.new()
									shade.color = Color(0.005, 0.008, 0.015, 0.94)
									shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
									menu_root.add_child(shade)
									
									var column := VBoxContainer.new()
									column.anchor_left = 0.5
									column.anchor_top = 0.5
									column.anchor_right = 0.5
									column.anchor_bottom = 0.5
									column.offset_left = -190
									column.offset_top = -170
									column.offset_right = 190
									column.offset_bottom = 170
									column.add_theme_constant_override("separation", 18)
									menu_root.add_child(column)
									
									var title := Label.new()
									title.text = "THE LAST DOOR"
									title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
									title.add_theme_font_size_override("font_size", 38)
									title.add_theme_color_override("font_color", Color(0.82, 0.86, 0.92))
									column.add_child(title)
									
									var subtitle := Label.new()
									subtitle.text = "THE HOSPITAL IS NOT EMPTY"
									subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
									subtitle.add_theme_font_size_override("font_size", 12)
									subtitle.add_theme_color_override("font_color", Color(0.65, 0.16, 0.16))
									column.add_child(subtitle)
									
									var start_button := _make_button("ENTER THE HOSPITAL")
									start_button.pressed.connect(start_new_game)
									column.add_child(start_button)
									
									var controls := Label.new()
									controls.text = "WASD: MOVE     SHIFT: RUN\nMOUSE: LOOK     E: INTERACT     F: FLASHLIGHT"
									controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
									controls.add_theme_font_size_override("font_size", 12)
									controls.add_theme_color_override("font_color", Color(0.62, 0.65, 0.7))
									column.add_child(controls)
									
									var footer := Label.new()
									footer.text = "A short survival horror experience"
									footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
									footer.add_theme_font_size_override("font_size", 11)
									footer.add_theme_color_override("font_color", Color(0.38, 0.4, 0.45))
									column.add_child(footer)
									
func _create_hud() -> void:
										hud_layer = CanvasLayer.new()
										hud_layer.name = "HUD"
										hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
										add_child(hud_layer)
										
										hud_root = Control.new()
										hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
										hud_layer.add_child(hud_root)
										
										health_label = _make_hud_label("HEALTH: 100", Vector2(24, 20), 18)
										hud_root.add_child(health_label)
										
										keys_label = _make_hud_label("KEYS: 0/3", Vector2.ZERO, 18)
										keys_label.anchor_left = 1.0
										keys_label.anchor_right = 1.0
										keys_label.offset_left = -170
										keys_label.offset_top = 20
										keys_label.offset_right = -20
										hud_root.add_child(keys_label)
										
										battery_label = _make_hud_label("BATTERY: 100%", Vector2(24, 48), 13)
										hud_root.add_child(battery_label)
										
										objective_label = _make_hud_label(
											"Find all three keys and escape.",
											Vector2(0, 24),
											15
											)
										objective_label.anchor_left = 0.5
										objective_label.anchor_right = 0.5
										objective_label.offset_left = -220
										objective_label.offset_right = 220
										objective_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
										hud_root.add_child(objective_label)
											
										message_label = _make_hud_label("", Vector2(0, 80), 20)
										message_label.anchor_left = 0.5
										message_label.anchor_right = 0.5
										message_label.offset_left = -260
										message_label.offset_right = 260
										message_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
										hud_root.add_child(message_label)
											
										center_label = _make_hud_label("+", Vector2.ZERO, 22)
										center_label.anchor_left = 0.5
										center_label.anchor_top = 0.5
										center_label.anchor_right = 0.5
										center_label.anchor_bottom = 0.5
										center_label.offset_left = -8
										center_label.offset_top = -14
										center_label.offset_right = 8
										center_label.offset_bottom = 14
										center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
										hud_root.add_child(center_label)
											
										if mobile_controls or DisplayServer.is_touchscreen_available() or OS.has_feature("mobile"):
												_create_mobile_buttons()
												
func _make_hud_label(text_value: String, position: Vector2, size: int) -> Label:
													var label := Label.new()
													label.text = text_value
													label.position = position
													label.add_theme_font_size_override("font_size", size)
													label.add_theme_color_override("font_color", Color(0.9, 0.92, 0.95))
													label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.9))
													label.add_theme_constant_override("shadow_offset_x", 2)
													label.add_theme_constant_override("shadow_offset_y", 2)
													return label
													
func _make_button(text_value: String) -> Button:
														var button := Button.new()
														button.text = text_value
														button.custom_minimum_size = Vector2(280, 54)
														button.focus_mode = Control.FOCUS_NONE
														button.add_theme_font_size_override("font_size", 16)
														return button
func _create_mobile_buttons() -> void:
															var flash := _make_button("FLASHLIGHT")
															flash.anchor_left = 1.0
															flash.anchor_top = 1.0
															flash.anchor_right = 1.0
															flash.anchor_bottom = 1.0
															flash.offset_left = -150
															flash.offset_top = -145
															flash.offset_right = -20
															flash.offset_bottom = -95
															flash.custom_minimum_size = Vector2(130, 48)
															flash.pressed.connect(_on_mobile_flashlight)
															hud_root.add_child(flash)
															
															var interact := _make_button("INTERACT")
															interact.anchor_left = 1.0
															interact.anchor_top = 1.0
															interact.anchor_right = 1.0
															interact.anchor_bottom = 1.0
															interact.offset_left = -150
															interact.offset_top = -85
															interact.offset_right = -20
															interact.offset_bottom = -35
															interact.custom_minimum_size = Vector2(130, 48)
															interact.pressed.connect(_on_mobile_interact)
															hud_root.add_child(interact)
															
															var sprint := _make_button("RUN")
															sprint.anchor_left = 0.0
															sprint.anchor_top = 1.0
															sprint.anchor_right = 0.0
															sprint.anchor_bottom = 1.0
															sprint.offset_left = 24
															sprint.offset_top = -85
															sprint.offset_right = 124
															sprint.offset_bottom = -35
															sprint.custom_minimum_size = Vector2(100, 48)
															sprint.button_down.connect(_on_sprint_down)
															sprint.button_up.connect(_on_sprint_up)
															hud_root.add_child(sprint)
															
															func _on_mobile_flashlight() -> void:
																if is_instance_valid(player) and player.has_method("press_flashlight_button"):
																	player.press_flashlight_button()
																	
																	func _on_mobile_interact() -> void:
																		if is_instance_valid(player) and player.has_method("press_interact_button"):
																			player.press_interact_button()
																			
																			func _on_sprint_down() -> void:
																				if is_instance_valid(player) and player.has_method("set_sprint_button"):
																					player.set_sprint_button(true)
																					
																					func _on_sprint_up() -> void:
																						if is_instance_valid(player) and player.has_method("set_sprint_button"):
																							player.set_sprint_button(false)
																							
																							func _show_main_menu() -> void:
																								_clear_end_overlay()
																								_clear_pause_panel()
																								menu_root.visible = truehud_root.visible = falseInput.mouse_mode = Input.MOUSE_MODE_VISIBLE
																								
																								func start_new_game() -> void:
																									_clear_end_overlay()
																									_clear_pause_panel()
																									if game_started:
																										_clear_level()
																										var gm := _get_game_manager()
																										if gm != null and gm.has_method("start_game"):
																											gm.start_game()
																											menu_root.visible = falsehud_root.visible = true_build_hospital()
																											game_started = trueInput.mouse_mode = Input.MOUSE_MODE_CAPTURED
																											
																											func _clear_level() -> void:
																												for node in get_children():
																													if node.is_in_group("runtime_level"):
																														node.queue_free()
																														flicker_lights.clear()
																														light_timer = 0.0
																														player = nullmonster = null
																														func _clear_end_overlay() -> void:
																															if is_instance_valid(end_overlay):
																																end_overlay.queue_free()
																																end_overlay = null
																																func _clear_pause_panel() -> void:
																																	if is_instance_valid(pause_panel):
																																		pause_panel.queue_free()
																																		pause_panel = null
																																		func _build_hospital() -> void:
																																			_build_floor()
																																			_build_corridor_and_rooms()
																																			_build_room_props()
																																			_build_keys()
																																			_build_exit()
																																			_build_player()
																																			_build_monster()
																																			_build_flicker_lights()
																																			_build_decorative_details()
																																			
																																			func _build_floor() -> void:
																																				_add_box("MainFloor", Vector3(0, -0.2, -12), Vector3(12, 0.4, 38), Color(0.12, 0.13, 0.15), true)
																																				_add_box("WestRoomFloor", Vector3(-8, -0.2, -10), Vector3(8, 0.4, 12), Color(0.1, 0.11, 0.13), true)
																																				_add_box("EastRoomFloor",9
