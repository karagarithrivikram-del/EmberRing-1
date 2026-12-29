extends Node3D

const ENEMY_SPOTS := [Vector3(6, 1, -6), Vector3(-7, 1, -4), Vector3(0, 1, -12)]

func _ready() -> void:
	setup_input()
	build_environment()
	build_arena()
	var player := CharacterBody3D.new()
	player.set_script(load("res://player.gd"))
	player.name = "Player"
	player.position = Vector3(0, 1, 6)
	add_child(player)
	for spot in ENEMY_SPOTS:
		var enemy := CharacterBody3D.new()
		enemy.set_script(load("res://enemy.gd"))
		enemy.position = spot
		add_child(enemy)

func setup_input() -> void:
	# Keyboard controls for testing. Touch buttons are the next step for phones.
	var bindings := {
		"move_left": KEY_A, "move_right": KEY_D,
		"move_forward": KEY_W, "move_back": KEY_S,
		"dodge": KEY_SPACE, "light_attack": KEY_J, "heavy_attack": KEY_K,
	}
	for action in bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var ev := InputEventKey.new()
			ev.physical_keycode = bindings[action]
			InputMap.action_add_event(action, ev)

func build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.07, 0.1)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.25, 0.3, 0.4)
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.12, 0.16)
	env.fog_density = 0.02
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, -30, 0)
	sun.light_energy = 1.2
	sun.light_color = Color(0.85, 0.9, 1.0)
	sun.shadow_enabled = true
	add_child(sun)

	var ember := OmniLight3D.new()
	ember.position = Vector3(0, 3, -4)
	ember.light_color = Color(1.0, 0.45, 0.15)
	ember.light_energy = 3.0
	ember.omni_range = 12.0
	add_child(ember)

func build_arena() -> void:
	add_box(Vector3(0, -0.5, 0), Vector3(40, 1, 40), Color(0.25, 0.27, 0.3), 0.9, 0.0)
	# Pillars and walls give the arena scale and cover.
	add_box(Vector3(-8, 2, -8), Vector3(1.5, 4, 1.5), Color(0.4, 0.42, 0.45), 0.8, 0.1)
	add_box(Vector3(8, 2, -8), Vector3(1.5, 4, 1.5), Color(0.4, 0.42, 0.45), 0.8, 0.1)
	add_box(Vector3(0, 1.5, -18), Vector3(40, 3, 1), Color(0.3, 0.32, 0.36), 0.9, 0.0)

func add_box(pos: Vector3, size: Vector3, color: Color, rough: float, metal: float) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	var mesh_inst := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_inst.mesh = mesh
	mesh_inst.material_override = make_material(color, rough, metal)
	body.add_child(mesh_inst)
	add_child(body)

func make_material(color: Color, rough: float, metal: float) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = rough
	mat.metallic = metal
	return mat
