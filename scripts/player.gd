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
																					mobile_move = Vector2.is_zero_approx(if event.index == right_touch_id:
																						right_touch_id = -1
																						
func _9
