extends CharacterBody3D
## First-person controller for keyboard/mouse and Android touch.
## The player builds its own camera, capsule, flashlight and raycast.

signal flashlight_changed(enabled: bool)
signal interaction_hint_changed(text: String)

@export var walk_speed: float = 3.4
@export var sprint_speed: float = 5.3
@export var acceleration: float = 14.0
@export var air_control: float = 4.0
@export var mouse_sensitivity: float = 0.002
@export var touch_sensitivity: float = 0.003
@export var camera_fov: float = 78.0
@export var flashlight_energy: float = 2.2
@export var flashlight_range: float = 19.0
@export var flashlight_battery: float = 100.0
@export var battery_drain: float = 0.7

var head: Node3D
var camera: Camera3D
var flashlight: SpotLight3D
var interaction_ray: RayCast3D
var gravity: float = 9.8
var pitch: float = 0.0
var flashlight_on: bool = true
var sprint_button_down: bool = false
var mobile_move: Vector2 = Vector2.ZERO
var left_touch_id: int = -1
var right_touch_id: int = -1
var left_touch_origin: Vector2 = Vector2.ZERO
var last_hint_target: Object = null
var can_control: bool = true
var footstep_clock: float = 0.0
var step_interval: float= 0.52
var camera_bob_time: float = 0.0
var base_camera_y: float = 1.62
var mobile_look_enabled: bool = true
func _ready() -> void:
	name = "Player"
	add_to_group("player")
	_create_collision()
	_create_camera_rig()
	_ensure_input_actions()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	set_physics_process(true)
	set_process(true)
	
func _create_collision() -> void:
		var collision := CollisionShape3D.new()
		collision.name = "CollisionShape3D"
		var capsule := CapsuleShape3D.new()
		capsule.radius = 0.34
		capsule.height = 1.8
		collision.shape = capsule
		collision.position.y = 0.9
		add_child(collision)
		collision.owner = self
func _create_camera_rig() -> void:
	head = Node3D.new()
	head.name = "Head"
	head.position.y = base_camera_y
	add_child(head)
	
	camera = Camera3D.new()
	camera.name = "Camera3D"
	camera.current = true
	camera.fov = camera_fov
	camera.near = 0.05
	head.add_child(camera)
	
	flashlight = SpotLight3D.new()
	flashlight.name = "Flashlight"
	flashlight.position = Vector3(0.18, -0.12, -0.22)
	flashlight.light_energy = flashlight_energy
	flashlight.spot_range = flashlight_range
	flashlight.spot_angle = 34.0
	flashlight.shadow_enabled = true
	flashlight.light_color = Color(0.82, 0.9, 1.0)
	camera.add_child(flashlight)
	
	interaction_ray = RayCast3D.new()
	interaction_ray.name = "InteractionRay"
	interaction_ray.target_position = Vector3(0, 0, -3.2)
	interaction_ray.enabled = true
	interaction_ray.collide_with_areas = true
	interaction_ray.collide_with_bodies = true
	interaction_ray.collision_mask = 3
	camera.add_child(interaction_ray)
	
func _ensure_input_actions() -> void:
	_add_key_action("move_forward", KEY_W)
	_add_key_action("move_backward", KEY_S)
	_add_key_action("move_left", KEY_A)
	_add_key_action("move_right", KEY_D)
	_add_key_action("sprint", KEY_SHIFT)
	_add_key_action("interact", KEY_E)
	_add_key_action("flashlight", KEY_F)
	_add_key_action("pause", KEY_ESCAPE)
	
func _add_key_action(action: String, key: Key) -> void:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var event := InputEventKey.new()
			event.physical_keycode = KEY
			if not InputMap.action_has_event(action, event):
				InputMap.action_add_event(action, event)
				
func _unhandled_input(event: InputEvent) -> void:
					if event is InputEventMouseMotion:
						if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and can_control:
							_look(event.relative, mouse_sensitivity)
							
							if event is InputEventMouseButton:
								if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
									if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE:
										Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
										
										if event is InputEventKey and event.pressed and not event.echo:
											if event.keycode == KEY_ESCAPE:
												if GameManager.is_running:
													GameManager.pause_game(not GameManager.is_paused)
													Input.mouse_mode = (Input.MOUSE_MODE_CAPTUREDInput.MOUSE_MODE_VISIBLE
													if GameManager.is_paused
													else Input.MOUSE_MODE_CAPTURED
													)
													
													if event is InputEventScreenTouch:
														_handle_screen_touch(event)
														
														if event is InputEventScreenDrag:
															_handle_screen_drag(event)
															
func _handle_screen_touch(event: InputEventScreenTouch) -> void:
																var size := get_viewport().get_visible_rect().size
																if event.pressed:
																	if event.position.x < size.x * 0.48 and left_touch_id == -1:
																		left_touch_id = event.index
																		left_touch_origin = event.position
																		mobile_move = Vector2.ZERO
																	elif event.position.x >= size.x * 0.48 and right_touch_id == -1:
																			right_touch_id = event.index
																	else:
																				if event.index == left_touch_id:
																					left_touch_id = -1
																					mobile_move = Vector2.ZERO
																					if event.index == right_touch_id:
																						right_touch_id = -1
																						
func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index == left_touch_id:
		var delta := event.position - left_touch_origin
		var radius := 75.0
		mobile_move = Vector2(accelerationclampf(delta.x / radius, -1.0, 1.0),
		clampf(delta.y / radius, -1.0, 1.0)
		)
	elif event.index == right_touch_id and mobile_look_enabled:
			_look(event.relative, touch_sensitivity)
			
func _look(relative: Vector2, sensitivity: float) -> void:
				rotate_y(-relative.x * sensitivity)
				pitch -= relative.y * sensitivity
				pitch = clampf(pitch, deg_to_rad(-82.0), deg_to_rad(82.0))
				head.rotation.x = pitch
func _physics_process(delta: float) -> void:
					if not can_control or not GameManager.is_running:
						velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
						velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)
						if not is_on_floor():
							velocity.y -= gravity * delta
							move_and_slide()
							return
							
							if not is_on_floor():
								velocity.y -= gravity * delta
							else:
									velocity.y = 0.0
									
									var keyboard := Input.get_vector
									("move_left", "move_right", "move_forward", "move_backward")
									var input_vector := keyboard
									if mobile_move.length() > 0.05:
										input_vector = mobile_move
										
										var local_direction := Vector3(input_vector.x, 0, input_vector.y)
										var direction := (transform.basis * local_direction).normalized()
										var sprinting := Input.is_action_pressed("sprint") or sprint_button_down
										var speed := sprint_speed if sprinting else walk_speed
										var control := acceleration if is_on_floor() else air_control
										
										velocity.x = move_toward(velocity.x, direction.x * speed, control * delta)
										velocity.z = move_toward(velocity.z, direction.z * speed, control * delta)
										move_and_slide()
										_update_footsteps(delta, direction.length() > 0.1, sprinting)
										_update_camera_bob(delta, direction.length() > 0.1, sprinting)
										
func _process(delta: float) -> void:
											if not GameManager.is_running:
												return
												if Input.is_action_just_pressed("flashlight"):
													toggle_flashlight()
													if Input.is_action_just_pressed("interact"):
														try_interact()
														_drain_battery(delta)
														_update_target_hint()
														
func toggle_flashlight() -> void:
	if flashlight_battery <= 0.0 and not flashlight_on:
		GameManager.show_message("The flashlight battery is empty.", 2.0)
		return
		flashlight_on = not flashlight_on
		flashlight.visible = flashlight_on
		flashlight_changed.emit(flashlight_on)
		
func _drain_battery(delta: float) -> void:
			if flashlight_on:
				flashlight_battery = maxf(0.0, flashlight_battery - battery_drain * delta)
				if flashlight_battery <= 0.0:
					flashlight_on = false
					flashlight.visible = false
					flashlight_changed.emit(false)
					
func recharge_flashlight(amount: float) -> void:
	flashlight_battery = clampf(flashlight_battery + amount, 0.0, 100.0)
	GameManager.show_message("Flashlight battery restored.", 2.0)
	
func try_interact() -> void:
	interaction_ray.force_raycast_update()
	if not interaction_ray.is_colliding():
		GameManager.show_message("Nothing to interact with.", 1.0)
		return
		var target := interaction_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact()
		elif target and target.get_parent() and target.get_parent().has_method("interact"):
				target.get_parent().interact()
				
func _update_target_hint() -> void:
					interaction_ray.force_raycast_update()
					if interaction_ray.is_colliding():
						var target := interaction_ray.get_collider()
						if target != last_hint_target:
							last_hint_target = target
							var hint := "E  INTERACT"
							if target.has_method("get_interaction_hint"):
								hint = target.get_interaction_hint()
								interaction_hint_changed.emit(hint)
							else:
									if last_hint_target != null:
										last_hint_target = null
										interaction_hint_changed.emit("")
										
func set_sprint_button(value: bool) -> void:
	sprint_button_down = value

func press_flashlight_button() -> void:
	toggle_flashlight()

func press_interact_button() -> void:
	try_interact()
			
func _update_footsteps(delta: float, moving: bool, sprinting: bool) -> void:
	if not moving or not is_on_floor():
		footstep_clock = 0.0
		return
		step_interval = 0.36 if sprinting else 0.58
		footstep_clock += delta
		if footstep_clock >= step_interval:
			footstep_clock = 0.0
			# Audio playback is connected in the polish pass.
func _update_camera_bob(delta: float, moving: bool, sprinting: bool) -> void:
				if not moving or not is_on_floor():
					head.position.y = lerpf(head.position.y, base_camera_y, delta * 5.0)
					return
					camera_bob_time += delta * (13.0 if sprinting else 9.0)
					var amount := 0.045 if sprinting else 0.025
					head.position.y = base_camera_y + sin(camera_bob_time) * amount
					
func set_controls_enabled(value: bool) -> void:
						can_control = value
						if not value:
							velocity.x = 0.0
							velocity.z = 0.0
							
func get_flashlight_percentage() -> int:
								return int(round(flashlight_battery))
								
func teleport_to(world_position: Vector3) -> void:
	global_position = world_position
	velocity = Vector3.ZERO
	
func get_camera() -> Camera3D:
		return camera
		
func get_look_direction() -> Vector3:
			return -camera.global_transform.basis.z
