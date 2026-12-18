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
	animate_flicker(delta)
