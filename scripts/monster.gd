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

var state: State = State.ParticleProcessMaterialvar player: CharacterBody3D
var patrol_points: Array[Vector3] = []
var patrol_index: int = 0
var last_known_player_position: Vector3 = Vector3.ZERO
var state_timer: float = 0.0
var attack_timer: float = 0.0
var gravity: float = 9.8
var is_attacking: bool = falsevar body_visual: MeshInstance3D
var head_visual: MeshInstance3Dvar eye_light: OmniLight3D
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
				collision.shape = capsulecollision.position.y = 1.12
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
					body_visual.material_override = materialadd_child(body_visual)
					
					head_visual = MeshInstance3D.new()
					var head_mesh := SphereMesh.new()
					head_mesh.radius = 0.22
					head_mesh.height = 0.44
					head_visual.mesh = head_meshhead_visual.position = Vector3(0, 2.05, -0.02)
					head_visual.material_override = materialadd_child(head_visual)
					
					eye_light = OmniLight3D.new()
					eye_light.light_color = Color(0.8, 0.02, 0.015)
					eye_light.light_energy = 0.35
					eye_light.omni_range = 1.2
					eye_light.position = Vector3(0, 2.08, -0.2)
					add_child(eye_light)
					
					func set_p9
