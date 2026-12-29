extends CharacterBody3D

signal health_changed(current: int, maximum: int)

@export var move_speed := 5.0
@export var dodge_speed := 9.0
@export var dodge_time := 0.4
@export var iframe_time := 0.25
@export var max_health := 100
@export var light_damage := 12
@export var heavy_damage := 30

var health: int
var is_dodging := false
var is_attacking := false
var invincible := false
var dodge_dir := Vector3.ZERO
var dodge_timer := 0.0
var attack_timer := 0.0
var camera: Camera3D
var camera_origin := Vector3(0, 2.6, 4.8)

func _ready() -> void:
	add_to_group("player")
	health = max_health
	var col := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.4
	cap.height = 1.8
	col.shape = cap
	col.position.y = 0.9
	add_child(col)
	var mesh_inst := MeshInstance3D.new()
	var cm := CapsuleMesh.new()
	cm.radius = 0.4
	cm.height = 1.8
	mesh_inst.mesh = cm
	mesh_inst.position.y = 0.9
	mesh_inst.material_override = make_metal(Color(0.55, 0.6, 0.7))
	add_child(mesh_inst)
	camera = Camera3D.new()
	camera.position = camera_origin
	camera.rotation_degrees = Vector3(-15, 0, 0)
	add_child(camera)
	camera.current = true
	health_changed.emit(health, max_health)

func make_metal(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.6
	mat.roughness = 0.4
	return mat

func _physics_process(delta: float) -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3(input_dir.x, 0, input_dir.y).normalized()

	if is_dodging:
		velocity.x = dodge_dir.x * dodge_speed
		velocity.z = dodge_dir.z * dodge_speed
		dodge_timer -= delta
		if dodge_timer <= 0.0:
			is_dodging = false
	elif is_attacking:
		velocity.x = move_toward(velocity.x, 0.0, 30.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 30.0 * delta)
		attack_timer -= delta
		if attack_timer <= 0.0:
			is_attacking = false
	else:
		velocity.x = dir.x * move_speed
		velocity.z = dir.z * move_speed
		if dir != Vector3.ZERO:
			rotation.y = lerp_angle(rotation.y, atan2(-dir.x, -dir.z), 12.0 * delta)

	if not is_on_floor():
		velocity.y -= 20.0 * delta
	move_and_slide()

func _unhandled_input(event: InputEvent) -> void:
	if is_dodging or is_attacking:
		return
	if event.is_action_pressed("dodge"):
		start_dodge()
	elif event.is_action_pressed("light_attack"):
		attack(light_damage, 0.35, 2.2)
	elif event.is_action_pressed("heavy_attack"):
		attack(heavy_damage, 0.8, 2.8)

func start_dodge() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := Vector3(input_dir.x, 0, input_dir.y).normalized()
	dodge_dir = dir if dir != Vector3.ZERO else -global_transform.basis.z
	dodge_dir.y = 0
	is_dodging = true
	dodge_timer = dodge_time
	invincible = true
	get_tree().create_timer(iframe_time).timeout.connect(func(): invincible = false)

func attack(damage: int, duration: float, reach: float) -> void:
	is_attacking = true
	attack_timer = duration
	# Hit lands partway through the swing.
	get_tree().create_timer(duration * 0.5).timeout.connect(strike.bind(damage, reach))

func strike(damage: int, reach: float) -> void:
	var forward := -global_transform.basis.z
	forward.y = 0
	forward = forward.normalized()
	var hit_any := false
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var to: Vector3 = enemy.global_position - global_position
		to.y = 0
		if to.length() <= reach and to.normalized().dot(forward) > 0.5:
			enemy.take_damage(damage)
			hit_any = true
	if hit_any:
		hitstop(0.06)
		shake(0.12, 0.15)

func hitstop(seconds: float) -> void:
	Engine.time_scale = 0.05
	# Timer ignores time scale so the freeze ends on time.
	await get_tree().create_timer(seconds, true, false, true).timeout
	Engine.time_scale = 1.0

func shake(strength: float, duration: float) -> void:
	var tween := create_tween()
	for i in 5:
		tween.tween_property(camera, "position", camera_origin + Vector3(randf_range(-strength, strength), randf_range(-strength, strength), 0), duration / 5.0)
	tween.tween_property(camera, "position", camera_origin, 0.05)

func take_damage(amount: int) -> void:
	if invincible or health <= 0:
		return
	health = max(health - amount, 0)
	health_changed.emit(health, max_health)
	shake(0.2, 0.2)
	if health == 0:
		print("Halvard has fallen.")
