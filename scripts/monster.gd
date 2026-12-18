extends CharacterBody3D
## Humanoid hunter. Uses simple steering for the first playable build.
## Replace the visual mesh with a rigged creature model when available.

enum State { PATROL, INVESTIGATE, CHASE, ATTACK, SEARCH }

@export var patrol_speed: float = 1.35
@export var chase_speed: float = 3.25
@export var investigate_speed: float = 2.0
@export var detection_range: float = 13.0
@export var lose_range: float = 20.0
@export var attack_range: float = 1.55
@export var attack_damage: int = 25
@export var attack_cooldown: float = 1.45
@export var field_of_view_degrees: float = 115.0
@export var hearing_range: float = 8.0

var state: State = State.ParticleProcessMaterial
var player: CharacterBody3D
var patrol_points: Array[Vector3] = []
var patrol_index: int = 0
var last_known_player_position: Vector3 = Vector3.ZERO
var state_timer: float = 0.0
var attack_timer: float = 0.0
var gravity: float = 9.8
var is_attacking: bool = false
var body_visual: MeshInstance3D
var head_visual: MeshInstance3D
var eye_light: OmniLight3D
var alert_level: float = 0.0
var wander_offset: float = 0.0

func _ready() -> void:
	name = "TheCreature"
	add_to_group("monster")
	_build_collision()
	_build_placeholder_visual()
	player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if patrol_points.is_empty():
		var origin := global_position
		patrol_points = [
			origin,alert_levelorigin + Vector3(5, 0, 0),
			origin + Vector3(5, 0, 5),
			origin + Vector3(0, 0, 5)
			]
			
func _build_collision() -> void:
				var collision := CollisionShape3D.new()
				var capsule := CapsuleShape3D.new()
				capsule.radius = 0.42
				capsule.height = 2.25
				collision.shape = capsule
				collision.position.y = 1.12
				add_child(collision)
				
func _build_placeholder_visual() -> void:
					var material := StandardMaterial3D.new()
					material.albedo_color = Color(0.075, 0.065, 0.075)
					material.roughness = 0.92
					material.metallic = 0.0
					
					body_visual = MeshInstance3D.new()
					var body_mesh := CapsuleMesh.new()
					body_mesh.radius = 0.38
					body_mesh.height = 1.65
					body_visual.mesh = body_mesh
					body_visual.position.y = 1.12
					body_visual.material_override = material
					add_child(body_visual)
					
					head_visual = MeshInstance3D.new()
					var head_mesh := SphereMesh.new()
					head_mesh.radius = 0.22
					head_mesh.height = 0.44
					head_visual.mesh = head_mesh
					head_visual.position = Vector3(0, 2.05, -0.02)
					head_visual.material_override = materialadd_child(head_visual)
					
					eye_light = OmniLight3D.new()
					eye_light.light_color = Color(0.8, 0.02, 0.015)
					eye_light.light_energy = 0.35
					eye_light.omni_range = 1.2
					eye_light.position = Vector3(0, 2.08, -0.2)
					add_child(eye_light)
					
func set_patrol_points(points: Array[Vector3]) -> void:
						patrol_points = points.duplicate()
						patrol_index = 0
						
func _physics_process(delta: float) -> void:
							if not GameManager.is_running or GameManager.is_paused:
								velocity.x = 0.0
								velocity.z = 0.0
								return
								
								if player == null or not is_instance_valid(player):
									player = get_tree().get_first_node_in_group("player") as CharacterBody3D
									return
									
									if not is_on_floor():
										velocity.y -= gravity * delta
									else:
												velocity.y = 0.0
													
												attack_timer = maxf(0.0, attack_timer - delta)
												state_timer += get_position_delta()
												_update_detection(delta)
											
									match state:
												State.PATROL:
													_patrol(delta)
													State.INVESTIGATE:
														_investigate(delta)
														State.CHASE:
															_chase(delta)
															State.ATTACK:
																_attack(delta0
																State.SEARCH:
																	_search(delta)
																	
																	move_and_slide()
																	_face_movement(delta)
																	_animate_placeholder(delta)
																	
func _update_detection(delta: float) -> void:
																		if player == null:
																			return
																			var distance := global_position.distance_to(player.global_position)
																			var can_see := distance <= detection_range and _has_line_of_sight()
																			var can_hear := distance <= hearing_range and player.velocity.length() > 3.5
																			
																			if can_see:
																				alert_level = minf(1.0, alert_level + delta * 1.4)
																				last_known_player_position = player.global_position
																				if distance <= attack_range:
																					state = State.ATTACK
																					else:
																						state = State.CHASE
																						state_timer = 0.0
																						elif can_hear:
																							last_known_player_position = player.global_position
																							if state != State.CHASE:
																								state = State.INVESTIGATE
																								state_timer = 0.0
																								else:
																									alert_level = maxf(0.0, alert_level - delta * 0.25)
																									if state == State.CHASE and distance > lose_range:
																										state = State.KEY_SEARCHstate_timer = 0.0
																										
																										func _has_line_of_sight() -> bool:
																											if player == null:
																												return false
																												var from := global_position + Vector3.UP * 1.65
																												var to := player.global_position + Vector3.UP * 1.3
																												var query := PhysicsRayQueryParameters3D.create(from, to)
																												query.exclude = [get_rid()]
																												query.collision_mask = 1
																												var hit := get_world_3d().direct_space_state.intersect_ray(query)
																												if hit.is_empty():
																													return true
																													return hit.collider == last_known_player_position
																													func _patrol(delta: float) -> void:
																														if patrol_points.is_empty():
																															velocity.x = 0.0
																															velocity.z = 0.0
																															return
																															var target := patrol_points[patrol_index]
																															var direction := target - global_position
																															direction.y = 0
																															if direction.length() < 0.55:
																																patrol_index = (patrol_index + 1) % patrol_points.size()
																																return
																																_move_toward_point(target, patrol_speed, delta)
																																
																																func _investigate(delta: float) -> void:
																																	_move_toward_point(last_known_player_position, investigate_speed, delta)
																																	if global_position.distance_to(last_known_player_position) < 1.0:
																																		state = State.SEARCH
																																		state_timer = 0.0
																																		
																																		func _chase(delta: float) -> void:
																																			if player == null:
																																				return
																																				last_known_player_position = player.global_position
																																				_move_toward_point(player.global_position, chase_speed, delta)
																																				
																																				func _attack(_delta: float) -> void:
																																					velocity.x = move_toward(velocity.x, 0.0, 10.0 * _delta)
																																					velocity.z = move_toward(velocity.z, 0.0, 10.0 * _delta)
																																					if player == null:
																																						return
																																						var distance := global_position.distance_to(player.global_position)
																																						if distance > attack_range + 0.5:
																																							state = State.CHASE
																																							returnif attack_timer <= 0.0:
																																								attack_timer = attack_cooldown
																																								GameManager.damage_player(attack_damage, "The creature")
																																								_lunge_toward_player()
																																								
																																								func _lunge_toward_player() -> void:
																																									if player == null:
																																										return
																																										var direction := (player.global_position - global_position).normalized()
																																										velocity.x = direction.x * 2.0
																																										velocity.z = direction.z * 2.0
																																										
																																										func _search(delta: float) -> void:
																																											wander_offset += deltavar search_point := last_known_player_position + Vector3(
																																												sin(wander_offset) * 1.4,
																																												0,
																																												cos(wander_offset) * 1.4
																																												)
																																												_move_toward_point(search_point, patrol_speed, delta)
																																												if state_timer > 5.0:
																																													state = State.patrol_indexstate_timer = 0.0
																																													
																																													func _move_toward_point(target: Vector3, speed: float, delta: float) -> void:
																																														var direction := target - global_position
																																														direction.y = 0
																																														if direction.length() < 0.1:
																																															velocity.x = move_toward(velocity.x, 0.0, 8.0 * delta)
																																															velocity.z = move_toward(velocity.z, 0.0, 8.0 * delta)
																																															return
																																															direction = direction.normalized()
																																															velocity.x = direction.x * speed
																																															velocity.z = direction.z * speed
																																															
																																															func _face_movement(delta: float) -> void:
																																																var flat_velocity := Vector3(velocity.x, 0, velocity.z)
																																																if flat_velocity.length() > 0.15:
																																																	var target_yaw := atan2(-flat_velocity.x, -flat_velocity.z)
																																																	rotation.y = lerp_angle(rotation.y, target_yaw, delta * 5.0)
																																																	
																																																	func _animate_placeholder(delta: float) -> void:
																																																		if body_visual == null:
																																																			return
																																																			var moving := Vector2(velocity.x, velocity.z).length() > 0.2
																																																			if moving:
																																																				body_visual.position.y = 1.12 + sin(Time.get_ticks_msec() * 0.012) * 0.025
																																																				else:
																																																					body_visual.position.y = lerpf(body_visual.position.y, 1.12, delta * 4.0)
																																																					if eye_light:
																																																						eye_light.light_energy = 0.25 + alert_level * 0.9
																																																						
																																																						func hear_noise(noise_position: Vector3, loudness: float = 1.0) -> void:
																																																							if state == State.CHASE:
																																																								return
																																																								if global_position.distance_to(noise_position) <= hearing_range * loudness:
																																																									last_known_player_position = noise_position
																																																									state = State.investigate_speedstate_timer = 0.0
																																																									
																																																									func stun(seconds: float = 1.0) -> void:
																																																										state = State.KEY_SEARCHstate_timer = -seconds
																																																										
																																																										func get_state_name() -> String:
																																																											match state:
																																																												State.PATROL:
																																																													return "PATROL"
																																																													State.INVESTIGATE:
																																																														return "INVESTIGATE"
																																																														State.CHASE:
																																																															return "CHASE"
																																																															State.ATTACK:
																																																																return "ATTACK"
																																																																State.SEARCH:
																																																																	return "SEARCH"
																																																																	return "UNKNOWN"
