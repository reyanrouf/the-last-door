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
																																				_add_box("EastRoomFloor", Vector3(8, -0.2, -19), Vector3(8, 0.4, 12), color(0.1, 0.11, 0.13), true)
																																				_add_box("BasementVFloor", Vector3(0, -0.2, -31), Vector3(18, 0.4, 14), Color(0.075, 0.08, 0.09), true)
																																				
func _build_corridor_and_rooms() -> void:
																																					var wall_color := Color(0.19, 0.2, 0.21)
																																					_add_box("WestOuterWall", Vector3(-6.2, 1.5, -12), Vector3(0.4, 3, 38), wall_color, true)
																																					_add_box("EastOuterWall", Vector3(6.2, 1.5, -12), Vector3(0.4, 3, 38), wall_color, true)
																																					_add_box("NorthWall", Vector3(0, 1.5, -31), Vector3(12.8, 3, 0.4), wall_color, true)
																																					_add_box("SouthWall", Vector3(0, 1.5, 7), Vector3(12.8, 3, 0.4), wall_color, true)
																																					
																																					_add_box("WestRoomBack", Vector3(-8, 1.5, -16), Vector3(8, 3, 0.35), wall_color, true)
																																					_add_box("WestRoomLeft", Vector3(-12, 1.5, -10), Vector3(0.35, 3, 12), wall_color, true)
																																					_add_box("WestRoomRightA", Vector3(-4, 1.5, -13.5), Vector3(0.35, 3, 5), wall_color, true)
																																					_add_box("WestRoomRightB", Vector3(-4, 1.5, -6.5), Vector3(0.35, 3, 5), wall_color, true)
																																					
																																					_add_box("EastRoomBack", Vector3(8, 1.5, -25), Vector3(8, 3, 0.35), wall_color, true)
																																					_add_box("EastRoomRight", Vector3(12, 1.5, -19), Vector3(0.35, 3, 12), wall_color, true)
																																					_add_box("EastRoomLeftA", Vector3(4, 1.5, -22), Vector3(0.35, 3, 6), wall_color, true)
																																					_add_box("EastRoomLeftB", Vector3(4, 1.5, -15), Vector3(0.35, 3, 4), wall_color, true)
																																					
																																					_add_box("BasementLeft", Vector3(-9, 1.5, -31), Vector3(0.35, 3, 14), wall_color, true)
																																					_add_box("BasementRight", Vector3(9, 1.5, -31), Vector3(0.35, 3, 14), wall_color, true)
																																					_add_box("BasementBack", Vector3(0, 1.5, -38), Vector3(18, 3, 0.35), wall_color, true)
																																					
																																					_add_box("Ceiling", Vector3(0, 3.1, -12), Vector3(12, 0.3, 38), Color(0.07, 0.075, 0.085), false)
																																					
func _build_room_props() -> void:
																																						var desk_color := Color(0.16, 0.12, 0.1)
																																						_add_box("ReceptionDesk", Vector3(-2.2, 0.65, 1.0), Vector3(3.2, 1.3, 0.8), desk_color, true)
																																						_add_box("ReceptionDeskTop", Vector3(-2.2, 1.34, 1.0), Vector3(3.35, 0.08, 0.9), Color(0.24, 0.2, 0.17), false)
																																						_add_box("WardBed1", Vector3(-9.0, 0.45, -10), Vector3(2.4, 0.5, 1.2), Color(0.28, 0.29, 0.3), true)
																																						_add_box("WardBed2", Vector3(-9.0, 0.45, -5), Vector3(2.4, 0.5, 1.2), Color(0.28, 0.29, 0.3), true)
																																						_add_box("Cabinet", Vector3(9.5, 1.0, -19), Vector3(1.0, 2.0, 0.7), Color(0.17, 0.12, 0.1), true)
																																						_add_box("OperatingTable", Vector3(0, 0.55, -33), Vector3(2.8, 0.7, 1.3), Color(0.22, 0.24, 0.25), true)
																																						_add_box("BasementCrate", Vector3(6, 0.6, -35), Vector3(1.3, 1.2, 1.3), Color(0.15, 0.12, 0.1), true)
																																						
func _build_keys() -> void:
																																							_create_key("Reception Key", Vector3(-2.0, 1.55, 0.8))
																																							_create_key("Ward Key", Vector3(-9.0, 1.05, -10.0))
																																							_create_key("Basement Key", Vector3(6.0, 1.35, -35.0))
																																							
func _create_key(label: String, location: Vector3) -> void:
																																								var key_area := Area3D.new()
																																								key_area.name = label.replace(" ", "")
																																								key_area.set_script(INTERACTABLE_SCRIPT)
																																								key_area.position = locationkey_area.collision_layer = 2
																																								key_area.collision_mask = 0
																																								add_child(key_area)
																																								key_area.add_to_group("runtime_level")
																																								
																																								var shape_node := CollisionShape3D.new()
																																								var sphere := SphereShape3D.new()
																																								sphere.radius = 1.0
																																								shape_node.shape = spherekey_area.add_child(shape_node)
																																								
																																								var mesh_node := MeshInstance3D.new()
																																								var mesh := BoxMesh.new()
																																								mesh.size = Vector3(0.22, 0.08, 0.55)
																																								mesh_node.mesh = meshvar material := StandardMaterial3D.new()
																																								material.albedo_color = Color(0.75, 0.58, 0.18)
																																								material.metallic = 0.85
																																								material.roughness = 0.25
																																								mesh_node.material_override = Materialkey_area.add_child(mesh_node)
																																								if key_area.has_method("configure_key"):
																																									key_area.configure_key(label)
																																									
func _build_exit() -> void:
																																										var door_body := StaticBody3D.new()
																																										door_body.name = "ExitDoorBody"
																																										door_body.position = Vector3(0, 1.4, -37.6)
																																										add_child(door_body)
																																										door_body.add_to_group("runtime_level")
																																										
																																										var shape_node := CollisionShape3D.new()
																																										var box_shape := BoxShape3D.new()
																																										box_shape.size = Vector3(2.8, 2.8, 0.35)
																																										shape_node.shape = box_shape
																																										door_body.add_child(shape_node)
																																										
																																										var door_mesh := MeshInstance3D.new()
																																										var mesh := BoxMesh.new()
																																										mesh.size = Vector3(2.8, 2.8, 0.25)
																																										door_mesh.mesh = meshvar material := StandardMaterial3D.new()
																																										material.albedo_color = Color(0.12, 0.075, 0.055)
																																										material.roughness = 0.9
																																										door_mesh.material_override = Materialdoor_body.add_child(door_mesh)
																																										
																																										var exit_area := Area3D.new()
																																										exit_area.name = "ExitInteraction"
																																										exit_area.set_script(INTERACTABLE_SCRIPT)
																																										exit_area.position = Vector3(0, 1.4, -37.0)
																																										exit_area.collision_layer = 2
																																										exit_area.collision_mask = 0
																																										add_child(exit_area)
																																										exit_area.add_to_group("runtime_level")
																																										var area_shape := CollisionShape3D.new()
																																										var area_box := BoxShape3D.new()
																																										area_box.size = Vector3(3.2, 3.0, 1.5)
																																										area_shape.shape = area_box
																																										exit_area.add_child(area_shape)
																																										if exit_area.has_method("configure_exit"):
																																											exit_area.configure_exit(door_body, door_mesh)
																																											
func _build_player() -> void:
																																												player = CharacterBody3D.new()
																																												player.set_script(PLAYER_SCRIPT)
																																												player.position = Vector3(0, 0.15, 4.0)
																																												add_child(player)
																																												player.add_to_group("runtime_level")
																																												
func _build_monster() -> void:
																																													monster = CharacterBody3D.new()
																																													monster.set_script(MONSTER_SCRIPT)
																																													monster.position = Vector3(0, 0.1, -24.0)
																																													add_child(monster)
																																													monster.add_to_group("runtime_level")
																																													var route: Array[Vector3] = [
																																														Vector3(0, 0.1, -24),battery_labelVector3(3, 0.1, -27),battery_labelVector3(0, 0.1, -34),battery_labelVector3(-3, 0.1, -27)
																																														]
																																													if monster.has_method("set_patrol_points"):
																																															monster.set_patrol_points(route)
																																															
func _build_flicker_lights() -> void:
																																																for z in [3.0, -5.0, -13.0, -21.0, -29.0, -35.0]:
																																																	var lamp := OmniLight3D.new()
																																																	lamp.position = Vector3(0, 2.65, z)
																																																	lamp.light_color = Color(0.58, 0.68, 0.85)
																																																	lamp.light_energy = 0.35
																																																	lamp.omni_range = 7.0
																																																	lamp.shadow_enabled = falseadd_child(lamp)
																																																	lamp.add_to_group("runtime_level")
																																																	flicker_lights.append(lamp)
																																																	
func _build_decorative_details() -> void:
																																																		_add_box("PipeA", Vector3(-5.75, 2.7, -12), Vector3(0.12, 0.12, 35), Color(0.19, 0.2, 0.21), false)
																																																		_add_box("PipeB", Vector3(5.75, 2.7, -12), Vector3(0.12, 0.12, 35), Color(0.19, 0.2, 0.21), false)
																																																		_add_box("BloodStain", Vector3(1.4, 0.012, -18), Vector3(1.5, 0.015, 2.0), Color(0.12, 0.015, 0.02), false)
																																																		_add_box("BrokenPanel", Vector3(-5.8, 1.8, -6), Vector3(0.05, 0.8, 1.2), Color(0.035, 0.04, 0.045), false)
																																																		
func _add_box(
																																																			object_name: String,
																																																			location: Vector3,AABBdimensions: Vector3,AABBdimensionscolor: Color,AABBdimensionssolid: bool
																																																			) -> Node3D:
																																																				var parent: Node3D
																																																				if solid:
																																																					var body := StaticBody3D.new()
																																																					parent = body
																																																					var collision := CollisionShape3D.new()
																																																					var shape := BoxShape3D.new()
																																																					shape.size = dimensions
																																																					collision.shape = shapebody.add_child(collision)
																																																					else:
																																																					parent = Node3D.new()
																																																						
																																																					parent.name = object_name
																																																					parent.position = KeyLocationadd_child(parent)
																																																					parent.add_to_group("runtime_level")
																																																						
																																																					var mesh_instance := MeshInstance3D.new()
																																																					var box := BoxMesh.new()
																																																					box.size = dimensions
																																																					mesh_instance.mesh = box
																																																					var material := StandardMaterial3D.new()
																																																					material.albedo_color = Colormaterial.roughness = 0.88
																																																					mesh_instance.material_override = Materialparent.add_child(mesh_instance)
																																																					return parent
																																																						
func _update_hud() -> void:
																																																							if is_instance_valid(player) and is_instance_valid(battery_label) and player.has_method("get_flashlight_percentage"):
																																																								battery_label.text = "BATTERY: %d%%" % int(player.get_flashlight_percentage())
																																																								
func _on_health_changed(value: int) -> void:
																																																									if is_instance_valid(health_label):
																																																										health_label.text = "HEALTH: %d" % valuehealth_label.add_theme_color_override(
																																																											"font_color",
																																																											Color(0.95, 0.25, 0.22) if value <= 30 else Color(0.9, 0.92, 0.95)
																																																											)
																																																											
func _on_keys_changed(value: int, total: int) -> void:
																																																												if is_instance_valid(keys_label):
																																																													keys_label.text = "KEYS: %d/%d" % [value, total]
																																																													
																																																													func _on_message_requested(message: String, duration: float) -> void:
																																																														if is_instance_valid(message_label):
																																																															message_label.text = message_labelmessage_timer = durationfunc _on_objective_changed(message: String) -> void:
																																																																if is_instance_valid(objective_label):
																																																																	objective_label.text = message
																																																																	
																																																																	func _on_game_won() -> void:
																																																																		_show_end_panel("YOU ESCAPED", "You found the last door.")
																																																																		
																																																																		func _on_game_lost() -> void:
																																																																			_show_end_panel("YOU DIED", "The hospital has claimed another victim.")
																																																																			
																																																																			func _show_end_panel(title_text: String, subtitle_text: String) -> void:
																																																																				_clear_end_overlay()
																																																																				if is_instance_valid(player) and player.has_method("set_controls_enabled"):
																																																																					player.set_controls_enabled(false)
																																																																					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
																																																																					var column := _create_overlay_panel(title_text, subtitle_text)
																																																																					var retry := _make_button("PLAY AGAIN")
																																																																					retry.pressed.connect(func() -> void:
																																																																						_clear_end_overlay()
																																																																						start_new_game()
																																																																						)
																																																																						column.add_child(retry)
																																																																						var menu_button := _make_button("MAIN MENU")
																																																																						menu_button.pressed.connect(func() -> void:
																																																																							_clear_end_overlay()
																																																																							_clear_level()
																																																																							game_started = falsevar gm := _get_game_manager()
																																																																							if gm != null and gm.has_method("reset_state"):
																																																																								gm.reset_state()
																																																																								_show_main_menu()
																																																																								)
																																																																								column.add_child(menu_button)
																																																																								
																																																																								func _create_overlay_panel(title_text: String, subtitle_text: String) -> VBoxContainer:
																																																																									var overlay := ColorRect.new()
																																																																									overlay.color = Color(0.005, 0.006, 0.01, 0.88)
																																																																									overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
																																																																									hud_root.add_child(overlay)
																																																																									end_overlay = overlayvar column := VBoxContainer.new()
																																																																									column.anchor_left = 0.5
																																																																									column.anchor_top = 0.5
																																																																									column.anchor_right = 0.5
																																																																									column.anchor_bottom = 0.5
																																																																									column.offset_left = -180
																																																																									column.offset_top = -100
																																																																									column.offset_right = 180
																																																																									column.offset_bottom = 120
																																																																									column.add_theme_constant_override("separation", 15)
																																																																									overlay.add_child(column)
																																																																									
																																																																									var title := Label.new()
																																																																									title.text = PROPERTY_HINT_MULTILINE_TEXTtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
																																																																									title.add_theme_font_size_override("font_size", 34)
																																																																									column.add_child(title)
																																																																									
																																																																									var subtitle := Label.new()
																																																																									subtitle.text = subtitle_text
																																																																									subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
																																																																									subtitle.add_theme_font_size_override("font_size", 14)
																																																																									column.add_child(subtitle)
																																																																									
																																																																									return column
																																																																									
																																																																									func _animate_flicker(delta: float) -> void:
																																																																										light_timer += deltaif light_timer < 0.08:
																																																																											return
																																																																											light_timer = 0.0
																																																																											for lamp in flicker_lights:
																																																																												if is_instance_valid(lamp):
																																																																													if randf() < 0.035:
																																																																														lamp.light_energy = randf_range(0.05, 0.4)
																																																																														else:
																																																																															lamp.light_energy = move_toward(lamp.light_energy, 0.35, 0.08)
																																																																															
																																																																															func _input(event: InputEvent) -> void:
																																																																																if not InputMap.has_action("pause"):
																																																																																	return
																																																																																	if event.is_action_pressed("pause") and _is_game_running():
																																																																																		var gm := _get_game_manager()
																																																																																		var next_paused := not _is_game_paused()
																																																																																		if gm != null and gm.has_method("pause_game"):
																																																																																			gm.pause_game(next_paused)
																																																																																			if next_paused:
																																																																																				Input.mouse_mode = Input.Input.MOUSE_MODE_VISIBLE_show_pause_panel()
																																																																																				else:
																																																																																					Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
																																																																																					_clear_pause_panel()
																																																																																					
																																																																																					func _show_pause_panel() -> void:
																																																																																						if is_instance_valid(pause_panel):
																																																																																							return
																																																																																							pause_panel = PanelContainer.new()
																																																																																							pause_panel.process_mode = Node.PROCESS_MODE_ALWAYS
																																																																																							pause_panel.anchor_left = 0.5
																																																																																							pause_panel.anchor_top = 0.5
																																																																																							pause_panel.anchor_right = 0.5
																																																																																							pause_panel.anchor_bottom = 0.5
																																																																																							pause_panel.offset_left = -150
																																																																																							pause_panel.offset_top = -100
																																																																																							pause_panel.offset_right = 150
																																																																																							pause_panel.offset_bottom = 100
																																																																																							hud_root.add_child(pause_panel)
																																																																																							
																																																																																							var column := VBoxContainer.new()
																																																																																							pause_panel.add_child(column)
																																																																																							var title := Label.new()
																																																																																							title.text = "PAUSED"
																																																																																							title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
																																																																																							column.add_child(title)
																																																																																							
																																																																																							var resume := _make_button("RESUME")
																																																																																							resume.pressed.connect(func() -> void:
																																																																																								var gm := _get_game-manager(0
																																																																																								 gm 1= null and gm.has_method("pause_game"):
																																																																																									gm.pause_game(false)
																																																																																									_clear_pause_panel()
																																																																																									Input.mouse_mode = Input.Input.MOUSE_MODE_CAPTURED)
																																																																																									column.add_child(resume)
																																																																																									
																																																																																									var restart := _make_button("RESTART")
																																																																																									restart.pressed.connect(func() -> void:
																																																																																										var gm := _get_game_manager()
																																																																																										if gm != null and gm.has_method("pause_game"):
																																																																																											gm.pause_game(false)
																																																																																											_clear_pause_panel()
																																																																																											start_new_game()
																																																																																											)
																																																																																											column.add_child(restart)
																																																																																											
																																																																																											func _notification(what: int) -> void:
																																																																																												if what == NOTIFICATION_WM_CLOSE_REQUEST:
																																																																																													
