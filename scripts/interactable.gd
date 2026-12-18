extends Area3D
## Reusable interaction component for keys, exit door, notes and batteries.
## The Area3D must be on collision layer 2 so the player's ray can hit it.

enum Kind { KEY, EXIT, NOTE, BATTERY, HEAL }

@export var kind: Kind = Kind.KEY
@export var display_name: String = "Old key"
@export_multiline var note_text: String = "The walls remember what happened here."
@export var battery_amount: float = 35.0
@export var heal_amount: int = 25

var collected: bool = false
var door_body: StaticBody3D
var door_mesh: MeshInstance3D
var door_open: bool = false
var prompt_label: String = "E  INTERACT"
var visual_root: Node3D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 0
	monitoring = false
	monitorable = true
	if not has_node("CollisionShape3D"):
		var shape_node := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = 1.0
		shape_node.shape = sphere
		add_child(shape_node)
		_set_hint_for_kind()
		
func configure_key(label: String) -> void:
	kind = Kind.KEY
	display_name = label_set_hint_for_kind()
			
func configure_exit(body: StaticBody3D, mesh: MeshInstance3D) -> void:
	kind = Kind.EXIT
	door_body = body
	door_mesh = mesh
	display_name = "Exit door"
	_set_hint_for_kind()
	
func configure_note(text: String) -> void:
	kind = Kind.NOTE
	note_text = text
	display_name = "Patient note"
	_set_hint_for_kind()
	
func configure_battery(amount: float = 35.0) -> void:
	kind = Kind.BATTERY
	battery_amount = amount
	display_name = "Battery"
	_set_hint_for_kind()
		
func configure_heal(amount: int = 25) -> void:
	kind = Kind.HEAL
	heal_amount = amount
	display_name = "Medical supplies"
	_set_hint_for_kind()
	
func _set_hint_for_kind() -> void:
	match kind:
		Kind.KEY:
			prompt_label = "E TAKE KEY"
		Kind.EXIT:
			prompt_label = "E OPEN EXIT"
		Kind.NOTE:
			prompt_label = "E READ NOTE"
		Kind.BATTERY:
			prompt_label = "E TAKE BATTERY"
		Kind.HEAL:
			prompt_label = "E USE MEDICAL SUPPLIES"
							
func get_interaction_hint() -> String:
	return prompt_label
								
func interact() -> void:
	if collected or not GameManager.is_running:
		return
	match kind:
		Kind.KEY:
			_collect_key()
		Kind.EXIT:
			_try_open_exit()
		Kind.NOTE:
			_read_note()
		Kind.BATTERY:
			_collect_battery()
		Kind.HEAL:
			_use_healing_item()
																
func _collect_key() -> void:
	collected = true
	GameManager.collect_key(display_name)
	_play_pickup_feedback()
	queue_free()
																	
func _try_open_exit() -> void:
	if GameManager.has_all_keys():
		_open_exit()
	else:
		var remaining := GameManager.REQUIRED_KEYS - GameManager.keys_collected
		GameManager.show_message(
			"The exit is locked. %d key(s) still missing." % remaining,
			2.5
			)
																					
func _open_exit() -> void:
	if door_open:
		return
		door_open = trueGameManager.show_message("The lock turns. The exit is opening...", 3.0)
		if door_body:
			door_body.set_collision_layer_value(1, false)
			door_body.set_collision_mask_value(1, false)
			if door_mesh:
				var tween := create_tween()
				tween.tween_property(
					door_mesh,
					"position:y",
					door_mesh.position.y + 3.0,
					1.8
					)
				await get_tree().create_timer(1.5).timeout
				GameManager.win_game()
																										
func _read_note() -> void:
	GameManager.show_message(note_text, 5.0)
																											
func _collect_battery() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player and player.has_method("recharge_flashlight"):
		player.recharge_flashlight(battery_amount)
		collected = true
		queue_free()
																													
func _use_healing_item() -> void:
	GameManager.heal_player(heal_amount)
	GameManager.show_message("You feel a little stronger.", 2.0)
	collected = true
	queue_free()
																														
func _play_pickup_feedback() -> void:
																															# A pickup sound can be played here when an audio asset is added.
	pass
																															
func set_prompt(text: String) -> void:
	prompt_label = text
func reset_interactable() -> void:
	collected = false
	door_open = false
