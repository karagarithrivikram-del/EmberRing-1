extends CharacterBody3D

@export var max_health := 60
@export var attack_damage := 10
@export var move_speed := 2.0
@export var attack_cooldown := 1.6

var health: int
var player: Node3D
var cooldown := 0.0
var mesh_inst: MeshInstance3D

func _ready() -> void:
	add_to_group("enemies")
	health = max_health
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.45
	cap.height = 1.9
	col.shape = cap
	col.position.y = 0.95
	add_child(col)
	mesh_inst = MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.45
	cm.height = 1.9
	mesh_inst.mesh = cm
	mesh_inst.position.y = 0.95
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.45, 0.25, 0.2)
	mat.roughness = 0.8
	mesh_inst.material_override = mat
	add_child(mesh_inst)

func _physics_process(delta: float) -> void:
	if player == null:
		player = get_tree().get_first_node_in_group("player")
	if player == null or health <= 0:
		return
	var to: Vector3 = player.global_position - global_position
	to.y = 0
	if to.length() > 1.6:
		var d := to.normalized()
		velocity.x = d.x * move_speed
		velocity.z = d.z * move_speed
	else:
		velocity.x = 0.0
		velocity.z = 0.0
		cooldown -= delta
		if cooldown <= 0.0:
			cooldown = attack_cooldown
			player.take_damage(attack_damage)
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	move_and_slide()

func take_damage(amount: int) -> void:
	if health <= 0:
		return
	health -= amount
	var tween := create_tween()
	tween.tween_property(mesh_inst, "scale", Vector3(1.1, 0.9, 1.1), 0.05)
	tween.tween_property(mesh_inst, "scale", Vector3.ONE, 0.1)
	if health <= 0:
		remove_from_group("enemies")
		queue_free()
