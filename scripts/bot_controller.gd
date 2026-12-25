extends CharacterBody3D

@export var team := 1
@export var health := 100.0
@export var bot_name := "Rival"

var move_speed := 3.6
var fire_interval := 0.7
var fire_timer := 0.0
var respawn_timer := 0.0
var target: Node3D
var visual: Node3D
var match_manager: Node

func _ready() -> void:
    add_to_group("combatants")
    match_manager = get_tree().get_first_node_in_group("match_manager")
    if MatchState.bot_difficulty == "NOOB":
        move_speed = 2.4
        fire_interval = 1.25
    elif MatchState.bot_difficulty == "HARD":
        move_speed = 4.5
        fire_interval = 0.42
    _build_body()

func _build_body() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.34
    capsule.height = 1.75
    collision.shape = capsule
    collision.position.y = 0.88
    add_child(collision)
    visual = Node3D.new()
    add_child(visual)
    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.32
    body_mesh.height = 1.0
    body.mesh = body_mesh
    body.position.y = 1.05
    var body_mat := StandardMaterial3D.new()
    body_mat.albedo_color = Color(0.12, 0.25, 0.15) if team == 0 else Color(0.38, 0.10, 0.08)
    body.material_override = body_mat
    visual.add_child(body)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.22
    head_mesh.height = 0.44
    head.mesh = head_mesh
    head.position.y = 1.72
    head.material_override = body_mat
    visual.add_child(head)
    var gun := MeshInstance3D.new()
    var gun_mesh := BoxMesh.new()
    gun_mesh.size = Vector3(0.09, 0.10, 0.65)
    gun.mesh = gun_mesh
    gun.position = Vector3(0.28, 1.22, -0.30)
    gun.material_override = body_mat
    visual.add_child(gun)

func _physics_process(delta: float) -> void:
    if health <= 0.0:
        respawn_timer -= delta
        if respawn_timer <= 0.0:
            _respawn()
        return
    fire_timer = maxf(0.0, fire_timer - delta)
    target = _find_enemy()
    if target == null:
        velocity.x = move_toward(velocity.x, 0.0, move_speed * delta)
        velocity.z = move_toward(velocity.z, 0.0, move_speed * delta)
    else:
        var offset := target.global_position - global_position
        var flat := Vector3(offset.x, 0, offset.z)
        if flat.length() > 5.5:
            var direction := flat.normalized()
            velocity.x = direction.x * move_speed
            velocity.z = direction.z * move_speed
        else:
            velocity.x = move_toward(velocity.x, 0.0, move_speed * delta * 2.0)
            velocity.z = move_toward(velocity.z, 0.0, move_speed * delta * 2.0)
        if flat.length() > 0.1:
            visual.rotation.y = atan2(-flat.x, -flat.z)
        if flat.length() < 24.0 and fire_timer <= 0.0:
            _fire_at_target()
    if not is_on_floor():
        velocity.y -= float(ProjectSettings.get_setting("physics/3d/default_gravity")) * delta
    move_and_slide()

func _find_enemy() -> Node3D:
    var nearest: Node3D
    var best_distance := 9999.0
    for candidate in get_tree().get_nodes_in_group("combatants"):
        if candidate == self or not is_instance_valid(candidate):
            continue
        if int(candidate.get("team")) == team or float(candidate.get("health")) <= 0.0:
            continue
        var distance := global_position.distance_to(candidate.global_position)
        if distance < best_distance:
            best_distance = distance
            nearest = candidate
    return nearest

func _fire_at_target() -> void:
    if target == null:
        return
    fire_timer = fire_interval
    var origin := global_position + Vector3.UP * 1.45
    var aim := target.global_position + Vector3.UP * 1.0
    var direction := (aim - origin).normalized()
    var spread := 0.035 if MatchState.bot_difficulty == "HARD" else (0.12 if MatchState.bot_difficulty == "PRO" else 0.24)
    direction = (direction + Vector3(randf_range(-spread, spread), randf_range(-spread, spread), randf_range(-spread, spread))).normalized()
    var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * 32.0)
    query.exclude = [get_rid()]
    var hit := get_world_3d().direct_space_state.intersect_ray(query)
    if not hit.is_empty():
        var collider = hit.get("collider")
        if collider != null and collider.has_method("take_damage") and int(collider.get("team")) != team:
            collider.take_damage(12 if MatchState.bot_difficulty == "NOOB" else (18 if MatchState.bot_difficulty == "PRO" else 24), team)

func take_damage(amount: int, attacker_team: int = 0) -> void:
    if health <= 0.0:
        return
    health -= float(amount)
    if health <= 0.0:
        health = 0.0
        respawn_timer = 3.0
        if is_instance_valid(visual):
            visual.visible = false
        if match_manager != null:
            match_manager.register_kill(attacker_team, self)

func _respawn() -> void:
    health = 100.0
    if is_instance_valid(visual):
        visual.visible = true
    var side := -1.0 if team == 1 else 1.0
    global_position = Vector3(randf_range(-10, 10), 0.2, side * randf_range(17, 20))
    velocity = Vector3.ZERO
