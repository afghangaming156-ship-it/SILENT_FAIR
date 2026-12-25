extends CharacterBody3D

@export var team := 0
@export var max_health := 100.0
var health := 100.0
var grenade_count := 2
var armor_points := 50
var helmet_equipped := true
var health_label: Label
var death_timer := 0.0
var spawn_position := Vector3.ZERO
@export var walk_speed := 5.0
@export var sprint_speed := 8.0
@export var crouch_speed := 2.8
@export var prone_speed := 1.4
@export var jump_velocity := 5.0
@export var mouse_sensitivity := 0.0025

var gravity := float(ProjectSettings.get_setting("physics/3d/default_gravity"))
var yaw := 0.0
var pitch := 0.0
var held_actions: Dictionary = {}
var camera_pivot: Node3D
var camera_node: Camera3D
var first_person := false
var visual_root: Node3D
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var weapon_pivot: Node3D
var weapon_base_position := Vector3(0.02, -0.30, -0.22)
var crouching := false
var prone := false
var shooting := false
var reloading := false
var hit_flash := 0.0
var anim_time := 0.0
var recoil := 0.0
var reload_time := 0.0
var shot_cooldown := 0.0
var magazine_size := 30
var ammo_in_magazine := 30
var reserve_ammo := 120
var ammo_label: Label
var weapon_label: Label
var shot_audio: AudioStreamPlayer
var reload_audio: AudioStreamPlayer
var muzzle_flash: MeshInstance3D
var muzzle_light: OmniLight3D
var muzzle_flash_time := 0.0
var weapon_ammo_state: Dictionary = {}
var current_weapon_index := 1
var weapon_definitions := [
    {"name":"UZI","damage":18,"mag":25,"reserve":150,"rate":0.09,"reload":1.4,"range":55.0,"kind":"smg"},
    {"name":"AK-47","damage":28,"mag":30,"reserve":120,"rate":0.15,"reload":2.1,"range":85.0,"kind":"rifle"},
    {"name":"M416","damage":24,"mag":30,"reserve":150,"rate":0.10,"reload":1.9,"range":95.0,"kind":"rifle"},
    {"name":"SCAR-L","damage":25,"mag":30,"reserve":120,"rate":0.12,"reload":2.0,"range":95.0,"kind":"rifle"},
    {"name":"M24","damage":75,"mag":5,"reserve":40,"rate":0.9,"reload":2.6,"range":180.0,"kind":"sniper"},
    {"name":"SKS","damage":42,"mag":10,"reserve":60,"rate":0.38,"reload":2.3,"range":150.0,"kind":"sniper"},
    {"name":"Sniper","damage":90,"mag":5,"reserve":35,"rate":1.0,"reload":2.8,"range":200.0,"kind":"sniper"},
    {"name":"SMG","damage":20,"mag":35,"reserve":140,"rate":0.085,"reload":1.6,"range":60.0,"kind":"smg"},
    {"name":"Shotgun","damage":12,"mag":6,"reserve":48,"rate":0.65,"reload":2.4,"range":24.0,"kind":"shotgun"},
    {"name":"Pistol","damage":32,"mag":15,"reserve":90,"rate":0.25,"reload":1.5,"range":45.0,"kind":"pistol"}
]
var animation_player: AnimationPlayer
var was_airborne := false
var touch_look_index := -1
var previous_touch := Vector2.ZERO

func _ready() -> void:
    add_to_group("combatants")
    add_to_group("player")
    if MatchState.selected_character == "sara":
        max_health = 80.0
    elif MatchState.selected_character == "pathan":
        max_health = 100.0
    else:
        max_health = 70.0
    health = max_health
    spawn_position = global_position
    _setup_input()
    _build_player()
    _setup_weapon_audio()
    if MatchState.selected_mode == "GUNS GAME":
        current_weapon_index = 0
    _apply_weapon_definition()
    _build_animation_player()
    _build_mobile_controls()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)
    _add_key_action("sprint", KEY_SHIFT)
    _add_key_action("shoot", KEY_F)
    _add_key_action("crouch", KEY_C)
    _add_key_action("prone", KEY_Z)
    _add_key_action("reload", KEY_R)
    _add_key_action("next_weapon", KEY_E)
    _add_key_action("previous_weapon", KEY_Q)
    _add_key_action("throw_grenade", KEY_G)

func _add_key_action(action_name: String, key_code: int) -> void:
    if not InputMap.has_action(action_name):
        InputMap.add_action(action_name)
    var event := InputEventKey.new()
    event.physical_keycode = key_code
    InputMap.action_add_event(action_name, event)

func _build_player() -> void:
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.36
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    add_child(collision)

    visual_root = Node3D.new()
    visual_root.name = "AnimatedCharacter"
    add_child(visual_root)
    _add_capsule(visual_root, "Torso", Vector3(0, 1.12, 0), 0.34, 0.78, Color(0.08, 0.10, 0.09))
    _add_sphere(visual_root, "Head", Vector3(0, 1.83, 0), Vector3(0.23, 0.29, 0.22), Color(0.72, 0.48, 0.34))
    _add_sphere(visual_root, "Helmet", Vector3(0, 2.04, -0.01), Vector3(0.25, 0.12, 0.24), Color(0.12, 0.17, 0.12))

    left_arm_pivot = _make_limb(visual_root, "LeftArm", Vector3(-0.39, 1.48, 0), Vector3(0, -0.28, 0), 0.105, 0.62, Color(0.10, 0.12, 0.10))
    right_arm_pivot = _make_limb(visual_root, "RightArm", Vector3(0.39, 1.48, 0), Vector3(0, -0.28, 0), 0.105, 0.62, Color(0.10, 0.12, 0.10))
    left_leg_pivot = _make_limb(visual_root, "LeftLeg", Vector3(-0.16, 0.78, 0), Vector3(0, -0.30, 0), 0.13, 0.68, Color(0.06, 0.07, 0.06))
    right_leg_pivot = _make_limb(visual_root, "RightLeg", Vector3(0.16, 0.78, 0), Vector3(0, -0.30, 0), 0.13, 0.68, Color(0.06, 0.07, 0.06))

    weapon_pivot = Node3D.new()
    weapon_pivot.name = "Rifle"
    weapon_pivot.position = weapon_base_position
    right_arm_pivot.add_child(weapon_pivot)
    _add_box(weapon_pivot, "RifleBody", Vector3(0.10, 0.10, 0.58), Color(0.10, 0.11, 0.10))
    _add_box(weapon_pivot, "RifleBarrel", Vector3(0.045, 0.045, 0.38), Color(0.035, 0.04, 0.035), Vector3(0, 0.01, -0.43))
    _add_box(weapon_pivot, "RifleStock", Vector3(0.08, 0.12, 0.20), Color(0.20, 0.16, 0.11), Vector3(0, -0.015, 0.32))

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    camera_node = Camera3D.new()
    camera_node.position = Vector3(0, 0.35, 4.2)
    camera_node.rotation.x = deg_to_rad(-8)
    camera_node.current = true
    camera_pivot.add_child(camera_node)

func _build_animation_player() -> void:
    animation_player = AnimationPlayer.new()
    animation_player.name = "CharacterAnimations"
    add_child(animation_player)
    var library := AnimationLibrary.new()
    library.add_animation("idle", _make_animation("idle", 1.2, true, [
        ["LeftArmPivot", [Vector3(-0.04, 0, 0), Vector3(0.04, 0, 0), Vector3(-0.04, 0, 0)]],
        ["RightArmPivot", [Vector3(0.04, 0, 0), Vector3(-0.04, 0, 0), Vector3(0.04, 0, 0)]],
        ["LeftLegPivot", [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]],
        ["RightLegPivot", [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]]
    ]))
    library.add_animation("walk", _make_animation("walk", 0.8, true, [
        ["LeftArmPivot", [Vector3(-0.55, 0, 0), Vector3(0.55, 0, 0), Vector3(-0.55, 0, 0)]],
        ["RightArmPivot", [Vector3(0.55, 0, 0), Vector3(-0.55, 0, 0), Vector3(0.55, 0, 0)]],
        ["LeftLegPivot", [Vector3(0.55, 0, 0), Vector3(-0.55, 0, 0), Vector3(0.55, 0, 0)]],
        ["RightLegPivot", [Vector3(-0.55, 0, 0), Vector3(0.55, 0, 0), Vector3(-0.55, 0, 0)]]
    ]))
    library.add_animation("run", _make_animation("run", 0.52, true, [
        ["LeftArmPivot", [Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0), Vector3(-0.95, 0, 0)]],
        ["RightArmPivot", [Vector3(0.95, 0, 0), Vector3(-0.95, 0, 0), Vector3(0.95, 0, 0)]],
        ["LeftLegPivot", [Vector3(0.9, 0, 0), Vector3(-0.9, 0, 0), Vector3(0.9, 0, 0)]],
        ["RightLegPivot", [Vector3(-0.9, 0, 0), Vector3(0.9, 0, 0), Vector3(-0.9, 0, 0)]]
    ]))
    library.add_animation("crouch", _make_animation("crouch", 0.9, true, [
        ["LeftArmPivot", [Vector3(-0.35, 0, 0), Vector3(-0.15, 0, 0), Vector3(-0.35, 0, 0)]],
        ["RightArmPivot", [Vector3(-0.35, 0, 0), Vector3(-0.15, 0, 0), Vector3(-0.35, 0, 0)]],
        ["LeftLegPivot", [Vector3(-0.7, 0, 0), Vector3(-0.55, 0, 0), Vector3(-0.7, 0, 0)]],
        ["RightLegPivot", [Vector3(-0.7, 0, 0), Vector3(-0.55, 0, 0), Vector3(-0.7, 0, 0)]]
    ]))
    library.add_animation("prone", _make_animation("prone", 1.0, true, [
        ["LeftArmPivot", [Vector3(-1.15, 0, 0), Vector3(-1.1, 0, 0), Vector3(-1.15, 0, 0)]],
        ["RightArmPivot", [Vector3(-1.15, 0, 0), Vector3(-1.1, 0, 0), Vector3(-1.15, 0, 0)]],
        ["LeftLegPivot", [Vector3(0.25, 0, 0), Vector3(0.3, 0, 0), Vector3(0.25, 0, 0)]],
        ["RightLegPivot", [Vector3(0.25, 0, 0), Vector3(0.3, 0, 0), Vector3(0.25, 0, 0)]]
    ]))
    library.add_animation("jump", _make_animation("jump", 0.45, false, [
        ["LeftArmPivot", [Vector3(-1.1, 0, 0), Vector3(-1.35, 0, 0)]],
        ["RightArmPivot", [Vector3(-1.1, 0, 0), Vector3(-1.35, 0, 0)]],
        ["LeftLegPivot", [Vector3(0.35, 0, 0), Vector3(-0.15, 0, 0)]],
        ["RightLegPivot", [Vector3(-0.15, 0, 0), Vector3(0.35, 0, 0)]]
    ]))
    library.add_animation("shoot", _make_animation("shoot", 0.18, false, [
        ["LeftArmPivot", [Vector3(-0.95, 0, 0), Vector3(-1.0, 0, 0)]],
        ["RightArmPivot", [Vector3(-1.05, 0, 0), Vector3(-1.2, 0, 0)]]
    ]))
    library.add_animation("reload", _make_animation("reload", 1.5, false, [
        ["LeftArmPivot", [Vector3(-0.85, 0, 0), Vector3(-0.45, 0.25, 0), Vector3(-0.85, 0, 0)]],
        ["RightArmPivot", [Vector3(-1.0, 0, 0), Vector3(-0.75, 0, 0), Vector3(-1.0, 0, 0)]]
    ]))
    animation_player.add_animation_library("", library)
    animation_player.play("idle")

func _make_animation(anim_name: String, duration: float, looping: bool, limb_tracks: Array) -> Animation:
    var anim := Animation.new()
    anim.resource_name = anim_name
    anim.length = duration
    anim.loop_mode = Animation.LOOP_LINEAR if looping else Animation.LOOP_NONE
    for limb_data in limb_tracks:
        var track := anim.add_track(Animation.TYPE_VALUE)
        anim.track_set_path(track, NodePath("AnimatedCharacter/" + str(limb_data[0]) + ":rotation"))
        var values: Array = limb_data[1]
        for i in range(values.size()):
            var key_time := duration * float(i) / float(maxi(1, values.size() - 1))
            anim.track_insert_key(track, key_time, values[i])
    return anim

func _make_limb(parent: Node3D, limb_name: String, pivot_at: Vector3, mesh_offset: Vector3, radius: float, height: float, color: Color) -> Node3D:
    var pivot := Node3D.new()
    pivot.name = limb_name + "Pivot"
    pivot.position = pivot_at
    parent.add_child(pivot)
    _add_capsule(pivot, limb_name + "Mesh", mesh_offset, radius, height, color)
    return pivot

func _add_capsule(parent: Node3D, part_name: String, at: Vector3, radius: float, height: float, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = at
    node.material_override = _material(color)
    parent.add_child(node)

func _add_sphere(parent: Node3D, part_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := SphereMesh.new()
    node.mesh = mesh
    node.position = at
    node.scale = dimensions
    node.material_override = _material(color)
    parent.add_child(node)

func _add_box(parent: Node3D, part_name: String, dimensions: Vector3, color: Color, at: Vector3 = Vector3.ZERO) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = at
    node.material_override = _material(color)
    parent.add_child(node)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material

func _physics_process(delta: float) -> void:
    if health <= 0.0:
        death_timer -= delta
        if death_timer <= 0.0:
            _respawn_player()
        return
    anim_time += delta
    shot_cooldown = maxf(0.0, shot_cooldown - delta)
    recoil = move_toward(recoil, 0.0, delta * 5.0)
    hit_flash = maxf(0.0, hit_flash - delta)
    if muzzle_flash_time > 0.0:
        muzzle_flash_time -= delta
        if muzzle_flash_time <= 0.0:
            muzzle_flash.visible = false
            muzzle_light.visible = false
    if reloading:
        reload_time -= delta
        if reload_time <= 0.0:
            reloading = false
            var needed := magazine_size - ammo_in_magazine
            var loaded := mini(needed, reserve_ammo)
            ammo_in_magazine += loaded
            reserve_ammo -= loaded
            _save_current_ammo()
            _update_ammo_label()

    if Input.is_action_just_pressed("throw_grenade"):
        _throw_grenade()
    if Input.is_action_just_pressed("next_weapon"):
        _change_weapon(1)
    elif Input.is_action_just_pressed("previous_weapon"):
        _change_weapon(-1)

    if Input.is_action_just_pressed("crouch"):
        crouching = not crouching
        if crouching:
            prone = false
    if Input.is_action_just_pressed("prone"):
        prone = not prone
        crouching = false
    if _is_held("crouch") and not crouching:
        crouching = true
        prone = false
    if _is_held("prone") and not prone:
        prone = true
        crouching = false

    if not is_on_floor():
        velocity.y -= gravity * delta
    elif (Input.is_action_just_pressed("jump") or _is_held("jump")) and not prone and not crouching:
        velocity.y = jump_velocity

    var input_vector := Vector2(
        float(Input.is_action_pressed("move_right") or _is_held("move_right")) - float(Input.is_action_pressed("move_left") or _is_held("move_left")),
        float(Input.is_action_pressed("move_back") or _is_held("move_back")) - float(Input.is_action_pressed("move_forward") or _is_held("move_forward"))
    )
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var sprinting := (Input.is_action_pressed("sprint") or _is_held("sprint")) and not crouching and not prone
    var speed := prone_speed if prone else (crouch_speed if crouching else (sprint_speed if sprinting else walk_speed))
    if direction.length() > 0.001:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        visual_root.rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)

    var moving := input_vector.length() > 0.1 and is_on_floor()
    _animate_character(delta, moving, sprinting)
    _update_animation_state(moving, sprinting)

    if Input.is_action_pressed("shoot") or _is_held("shoot"):
        _shoot()
    if Input.is_action_just_pressed("reload") or _is_held("reload"):
        _start_reload()

    move_and_slide()

func _animate_character(delta: float, moving: bool, sprinting: bool) -> void:
    var swing := sin(anim_time * (12.0 if sprinting else 8.0)) * (0.72 if sprinting else 0.42) if moving else sin(anim_time * 2.0) * 0.025
    var target_height := 0.0
    var torso_tilt := 0.0
    if crouching:
        target_height = -0.48
        torso_tilt = -0.12
    elif prone:
        target_height = -0.92
        torso_tilt = -1.25
    elif not is_on_floor():
        torso_tilt = 0.12
    visual_root.position.y = lerpf(visual_root.position.y, target_height, delta * 9.0)
    visual_root.rotation.x = lerpf(visual_root.rotation.x, torso_tilt, delta * 8.0)

    # Limb motion is driven by AnimationPlayer clips (idle/walk/run/jump/crouch/prone/shoot/reload).
    if reloading:
        weapon_pivot.rotation.x = sin((1.5 - reload_time) * 4.0) * 0.28
    else:
        weapon_pivot.rotation.x = lerpf(weapon_pivot.rotation.x, -recoil, delta * 14.0)
    var bob_strength := 0.035 if sprinting else 0.018
    if not moving:
        bob_strength = 0.006
    var sway_x := sin(anim_time * (10.0 if sprinting else 6.0)) * bob_strength if moving else sin(anim_time * 1.8) * 0.004
    var sway_y := absf(cos(anim_time * (10.0 if sprinting else 6.0))) * bob_strength if moving else sin(anim_time * 2.0) * 0.004
    if crouching or prone:
        sway_x *= 0.35
        sway_y *= 0.35
    weapon_pivot.position = weapon_base_position + Vector3(sway_x, sway_y, 0.0)
    weapon_pivot.rotation.z = lerpf(weapon_pivot.rotation.z, -sway_x * 0.8, delta * 8.0)
    shooting = false

func _update_animation_state(moving: bool, sprinting: bool) -> void:
    if animation_player == null or reloading:
        return
    var next_animation := "idle"
    if not is_on_floor():
        next_animation = "jump"
    elif prone:
        next_animation = "prone"
    elif crouching:
        next_animation = "crouch"
    elif moving and sprinting:
        next_animation = "run"
    elif moving:
        next_animation = "walk"
    elif shooting:
        next_animation = "shoot"
    if animation_player.current_animation != next_animation:
        animation_player.play(next_animation, 0.12)

func _shoot() -> void:
    var weapon: Dictionary = weapon_definitions[current_weapon_index]
    if shot_cooldown > 0.0 or reloading or ammo_in_magazine <= 0:
        return
    shooting = true
    recoil = 0.18
    shot_cooldown = float(weapon["rate"])
    ammo_in_magazine -= 1
    _save_current_ammo()
    _play_shot_sound(str(weapon["kind"]))
    _show_muzzle_flash(str(weapon["kind"]))
    _update_ammo_label()
    if camera_node != null:
        var ray_from := camera_node.global_position
        var ray_to := ray_from + (-camera_node.global_transform.basis.z * float(weapon["range"]))
        var query := PhysicsRayQueryParameters3D.create(ray_from, ray_to)
        query.exclude = [get_rid()]
        var hit := get_world_3d().direct_space_state.intersect_ray(query)
        if not hit.is_empty():
            var target = hit.get("collider")
            if target != null and target.has_method("take_damage") and target != self:
                if int(target.get("team")) != team:
                    target.take_damage(int(weapon["damage"]), team)
    if animation_player != null:
        animation_player.play("shoot", 0.03)


func take_damage(amount: int, attacker_team: int = 1) -> void:
    if health <= 0.0:
        return
    var incoming_damage := amount
    var armor_absorb := mini(armor_points, int(ceil(float(amount) * 0.4)))
    armor_points -= armor_absorb
    incoming_damage -= armor_absorb
    if helmet_equipped:
        incoming_damage = int(ceil(float(incoming_damage) * 0.9))
    health = maxf(0.0, health - float(incoming_damage))
    if health_label != null:
        health_label.text = "HP %d | ARMOR %d | G %d" % [int(health), armor_points, grenade_count]
    if health <= 0.0:
        death_timer = 3.0
        visual_root.visible = false
        var manager := get_tree().get_first_node_in_group("match_manager")
        if manager != null:
            manager.register_kill(attacker_team, self)

func _respawn_player() -> void:
    health = max_health
    armor_points = 50
    grenade_count = 2
    global_position = spawn_position
    velocity = Vector3.ZERO
    visual_root.visible = true
    if health_label != null:
        health_label.text = "HP %d | ARMOR %d | G %d" % [int(health), armor_points, grenade_count]

func _throw_grenade() -> void:
    if grenade_count <= 0:
        return
    var grenade_script = load("res://scripts/grenade.gd")
    if grenade_script == null:
        return
    var grenade := RigidBody3D.new()
    grenade.set_script(grenade_script)
    grenade.team = team
    var forward := -camera_node.global_transform.basis.z
    grenade.global_position = camera_node.global_position + forward * 0.8
    get_tree().current_scene.add_child(grenade)
    grenade.apply_central_impulse(forward * 8.0 + Vector3.UP * 3.0)
    grenade_count -= 1
    if health_label != null:
        health_label.text = "HP %d | ARMOR %d | G %d" % [int(health), armor_points, grenade_count]

func advance_gun_game() -> void:
    if MatchState.selected_mode != "GUNS GAME":
        return
    if current_weapon_index < weapon_definitions.size() - 1:
        _save_current_ammo()
        current_weapon_index += 1
        _apply_weapon_definition()
        _update_weapon_hud()
    else:
        var manager := get_tree().get_first_node_in_group("match_manager")
        if manager != null:
            manager.finish_gun_game()

func _start_reload() -> void:
    var weapon: Dictionary = weapon_definitions[current_weapon_index]
    if reloading or ammo_in_magazine >= magazine_size or reserve_ammo <= 0:
        return
    reloading = true
    reload_time = float(weapon["reload"])
    if reload_audio != null:
        reload_audio.play()
    if animation_player != null:
        animation_player.play("reload", 0.08)

func _change_weapon(direction: int) -> void:
    if reloading:
        reloading = false
        reload_time = 0.0
    _save_current_ammo()
    current_weapon_index = posmod(current_weapon_index + direction, weapon_definitions.size())
    _apply_weapon_definition()
    _update_weapon_hud()

func _apply_weapon_definition() -> void:
    if weapon_pivot == null:
        return
    var weapon: Dictionary = weapon_definitions[current_weapon_index]
    magazine_size = int(weapon["mag"])
    if weapon_ammo_state.has(current_weapon_index):
        var saved: Dictionary = weapon_ammo_state[current_weapon_index]
        ammo_in_magazine = int(saved["mag"])
        reserve_ammo = int(saved["reserve"])
    else:
        ammo_in_magazine = magazine_size
        reserve_ammo = int(weapon["reserve"])
        _save_current_ammo()
    for child in weapon_pivot.get_children():
        child.queue_free()
    var kind := str(weapon["kind"])
    var body_length := 0.58
    if kind == "pistol":
        body_length = 0.34
    elif kind == "shotgun":
        body_length = 0.78
    elif kind == "sniper":
        body_length = 0.88
    _add_box(weapon_pivot, "WeaponBody", Vector3(0.10, 0.10, body_length), Color(0.11, 0.13, 0.11))
    _add_box(weapon_pivot, "WeaponBarrel", Vector3(0.045, 0.045, 0.42 if kind != "pistol" else 0.22), Color(0.035, 0.04, 0.035), Vector3(0, 0.01, -body_length * 0.72))
    _add_box(weapon_pivot, "WeaponStock", Vector3(0.08, 0.12, 0.22), Color(0.20, 0.16, 0.11), Vector3(0, -0.015, body_length * 0.65))
    _add_box(weapon_pivot, "ReceiverTop", Vector3(0.11, 0.035, body_length * 0.70), Color(0.16, 0.18, 0.16), Vector3(0, 0.07, -0.02))
    _add_box(weapon_pivot, "TopRail", Vector3(0.045, 0.025, body_length * 0.72), Color(0.025, 0.03, 0.025), Vector3(0, 0.105, -0.025))
    _add_box(weapon_pivot, "FrontSight", Vector3(0.025, 0.075, 0.035), Color(0.20, 0.22, 0.20), Vector3(0, 0.15, -body_length * 0.66))
    _add_box(weapon_pivot, "RearSight", Vector3(0.035, 0.055, 0.035), Color(0.20, 0.22, 0.20), Vector3(0, 0.14, body_length * 0.20))
    _add_box(weapon_pivot, "Handguard", Vector3(0.13, 0.105, body_length * 0.38), Color(0.09, 0.105, 0.09), Vector3(0, -0.005, -body_length * 0.31))
    _add_box(weapon_pivot, "Grip", Vector3(0.09, 0.17, 0.11), Color(0.12, 0.10, 0.075), Vector3(0, -0.14, body_length * 0.20))
    if kind == "rifle":
        _add_box(weapon_pivot, "StockPad", Vector3(0.10, 0.14, 0.035), Color(0.035, 0.04, 0.035), Vector3(0, -0.005, body_length * 0.80))
        for rail_index in range(4):
            _add_box(weapon_pivot, "RailRidge" + str(rail_index), Vector3(0.14, 0.018, 0.025), Color(0.16, 0.18, 0.16), Vector3(0, -0.02, -0.24 + float(rail_index) * 0.075))
    elif kind == "sniper":
        _add_box(weapon_pivot, "ScopeLensFront", Vector3(0.095, 0.095, 0.035), Color(0.10, 0.16, 0.15), Vector3(0, 0.18, -0.225))
        _add_box(weapon_pivot, "ScopeLensRear", Vector3(0.095, 0.095, 0.035), Color(0.10, 0.16, 0.15), Vector3(0, 0.18, 0.145))
    elif kind == "shotgun":
        _add_box(weapon_pivot, "ShotgunPump", Vector3(0.15, 0.13, 0.20), Color(0.12, 0.10, 0.075), Vector3(0, -0.09, -0.24))
    elif kind == "pistol":
        _add_box(weapon_pivot, "PistolSlide", Vector3(0.105, 0.07, 0.30), Color(0.16, 0.18, 0.16), Vector3(0, 0.08, -0.025))
        _add_box(weapon_pivot, "TriggerGuard", Vector3(0.075, 0.018, 0.09), Color(0.20, 0.22, 0.20), Vector3(0, -0.10, 0.035))
    if kind != "pistol":
        _add_box(weapon_pivot, "WeaponMagazine", Vector3(0.075, 0.19, 0.12), Color(0.07, 0.08, 0.07), Vector3(0, -0.13, 0.02))
    if kind == "sniper":
        _add_box(weapon_pivot, "Scope", Vector3(0.07, 0.08, 0.30), Color(0.025, 0.03, 0.025), Vector3(0, 0.10, -0.04))
    if kind == "shotgun":
        _add_box(weapon_pivot, "SecondBarrel", Vector3(0.045, 0.045, 0.42), Color(0.045, 0.05, 0.045), Vector3(0.07, 0.01, -body_length * 0.72))
    _build_muzzle_effect(kind)
    _update_ammo_label()


func _save_current_ammo() -> void:
    weapon_ammo_state[current_weapon_index] = {"mag": ammo_in_magazine, "reserve": reserve_ammo}

func _setup_weapon_audio() -> void:
    shot_audio = AudioStreamPlayer.new()
    shot_audio.name = "WeaponShotAudio"
    shot_audio.volume_db = -7.0
    add_child(shot_audio)
    reload_audio = AudioStreamPlayer.new()
    reload_audio.name = "WeaponReloadAudio"
    reload_audio.volume_db = -11.0
    reload_audio.stream = _make_effect_stream("reload")
    add_child(reload_audio)

func _make_effect_stream(kind: String) -> AudioStreamWAV:
    var sample_rate := 22050
    var duration := 0.16 if kind != "reload" else 0.24
    var base_frequency := 95.0
    var noise_level := 0.72
    if kind == "sniper":
        base_frequency = 58.0
        duration = 0.28
    elif kind == "shotgun":
        base_frequency = 72.0
        noise_level = 0.95
    elif kind == "smg":
        base_frequency = 145.0
    elif kind == "pistol":
        base_frequency = 125.0
    elif kind == "reload":
        base_frequency = 520.0
        noise_level = 0.16
    var count := int(sample_rate * duration)
    var samples := PackedByteArray()
    samples.resize(count * 2)
    for i in range(count):
        var t := float(i) / float(sample_rate)
        var envelope := exp(-t * (13.0 if kind == "sniper" else 22.0))
        var noise := sin(float(i) * 12.9898) * sin(float(i) * 78.233)
        var tone := sin(TAU * base_frequency * t)
        var value := (noise * noise_level + tone * (1.0 - noise_level)) * envelope
        if kind == "reload":
            value *= 0.35
        samples.encode_s16(i * 2, int(clampf(value, -1.0, 1.0) * 19000.0))
    var stream := AudioStreamWAV.new()
    stream.format = AudioStreamWAV.FORMAT_16_BITS
    stream.mix_rate = sample_rate
    stream.stereo = false
    stream.data = samples
    return stream

func _play_shot_sound(kind: String) -> void:
    if shot_audio == null:
        return
    shot_audio.stream = _make_effect_stream(kind)
    shot_audio.play()

func _build_muzzle_effect(kind: String) -> void:
    if muzzle_flash != null:
        muzzle_flash.queue_free()
    if muzzle_light != null:
        muzzle_light.queue_free()
    var flash_color := Color(1.0, 0.72, 0.24)
    var flash_scale := Vector3(0.12, 0.12, 0.30)
    if kind == "sniper":
        flash_color = Color(1.0, 0.86, 0.48)
        flash_scale = Vector3(0.19, 0.19, 0.42)
    elif kind == "shotgun":
        flash_color = Color(1.0, 0.48, 0.12)
        flash_scale = Vector3(0.24, 0.20, 0.36)
    elif kind == "pistol":
        flash_scale = Vector3(0.09, 0.09, 0.20)
    elif kind == "smg":
        flash_color = Color(1.0, 0.82, 0.38)
        flash_scale = Vector3(0.10, 0.10, 0.24)
    muzzle_flash = MeshInstance3D.new()
    muzzle_flash.name = "MuzzleFlash"
    var flash_mesh := SphereMesh.new()
    flash_mesh.radius = 0.5
    flash_mesh.height = 1.0
    muzzle_flash.mesh = flash_mesh
    muzzle_flash.scale = flash_scale
    muzzle_flash.position = Vector3(0, 0.01, -0.78)
    var flash_material := StandardMaterial3D.new()
    flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
    flash_material.albedo_color = flash_color
    flash_material.emission_enabled = true
    flash_material.emission = flash_color
    flash_material.emission_energy_multiplier = 3.0
    muzzle_flash.material_override = flash_material
    muzzle_flash.visible = false
    weapon_pivot.add_child(muzzle_flash)
    muzzle_light = OmniLight3D.new()
    muzzle_light.name = "MuzzleFlashLight"
    muzzle_light.light_color = flash_color
    muzzle_light.light_energy = 2.8
    muzzle_light.omni_range = 3.5
    muzzle_light.position = muzzle_flash.position
    muzzle_light.visible = false
    weapon_pivot.add_child(muzzle_light)

func _show_muzzle_flash(kind: String) -> void:
    if muzzle_flash == null or muzzle_light == null:
        return
    muzzle_flash.visible = true
    muzzle_light.visible = true
    muzzle_flash_time = 0.055 if kind in ["smg", "pistol"] else 0.085

func _update_weapon_hud() -> void:
    if weapon_label != null:
        var weapon: Dictionary = weapon_definitions[current_weapon_index]
        weapon_label.text = "WEAPON  %s" % str(weapon["name"])

func _update_ammo_label() -> void:
    if ammo_label != null:
        ammo_label.text = "AMMO  %02d / %03d" % [ammo_in_magazine, reserve_ammo]

func _is_held(action_name: String) -> bool:
    return bool(held_actions.get(action_name, false))

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
        _look(event.relative)
    elif event is InputEventMouseButton and event.pressed:
        Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
    elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
        Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
    elif event is InputEventScreenTouch:
        if event.pressed and touch_look_index == -1 and event.position.x > get_viewport().get_visible_rect().size.x * 0.42:
            touch_look_index = event.index
            previous_touch = event.position
        elif not event.pressed and event.index == touch_look_index:
            touch_look_index = -1
    elif event is InputEventScreenDrag and event.index == touch_look_index:
        _look(event.position - previous_touch)

func _look(relative: Vector2) -> void:
    yaw -= relative.x * mouse_sensitivity
    pitch = clampf(pitch - relative.y * mouse_sensitivity, deg_to_rad(-65), deg_to_rad(65))
    rotation.y = yaw
    camera_pivot.rotation.x = pitch

func _build_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileControls"
    add_child(layer)
    health_label = Label.new()
    health_label.text = "HP %d | ARMOR %d | G %d" % [int(health), armor_points, grenade_count]
    health_label.position = Vector2(18, 90)
    health_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(health_label)
    ammo_label = Label.new()
    ammo_label.text = "AMMO  30 / 120"
    weapon_label = Label.new()
    weapon_label.position = Vector2(18, 66)
    weapon_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(weapon_label)
    _update_weapon_hud()
    ammo_label.position = Vector2(18, 42)
    ammo_label.add_theme_font_size_override("font_size", 18)
    layer.add_child(ammo_label)
    _make_hold_button(layer, "▲", "move_forward", 0.04, 0.70, 0.15, 0.82)
    _make_hold_button(layer, "▼", "move_back", 0.04, 0.84, 0.15, 0.96)
    _make_hold_button(layer, "◀", "move_left", 0.0, 0.82, 0.11, 0.94)
    _make_hold_button(layer, "▶", "move_right", 0.12, 0.82, 0.23, 0.94)
    _make_hold_button(layer, "RUN", "sprint", 0.20, 0.70, 0.32, 0.82)
    _make_hold_button(layer, "JUMP", "jump", 0.84, 0.78, 0.98, 0.94)
    _make_hold_button(layer, "FIRE", "shoot", 0.84, 0.60, 0.98, 0.76)
    _make_hold_button(layer, "CROUCH", "crouch", 0.68, 0.82, 0.82, 0.94)
    _make_hold_button(layer, "PRONE", "prone", 0.68, 0.68, 0.82, 0.80)
    var reload_button := Button.new()
    reload_button.text = "RELOAD"
    reload_button.anchor_left = 0.68
    reload_button.anchor_top = 0.56
    reload_button.anchor_right = 0.82
    reload_button.anchor_bottom = 0.67
    reload_button.pressed.connect(_start_reload)
    layer.add_child(reload_button)
    var next_button := Button.new()
    next_button.text = "NEXT GUN"
    next_button.anchor_left = 0.48
    next_button.anchor_top = 0.88
    next_button.anchor_right = 0.64
    next_button.anchor_bottom = 0.98
    next_button.pressed.connect(_change_weapon.bind(1))
    layer.add_child(next_button)
    var previous_button := Button.new()
    previous_button.text = "PREV GUN"
    previous_button.anchor_left = 0.48
    previous_button.anchor_top = 0.76
    previous_button.anchor_right = 0.64
    previous_button.anchor_bottom = 0.86
    previous_button.pressed.connect(_change_weapon.bind(-1))
    layer.add_child(previous_button)
    var grenade_button := Button.new()
    grenade_button.text = "GRENADE"
    grenade_button.anchor_left = 0.48
    grenade_button.anchor_top = 0.64
    grenade_button.anchor_right = 0.64
    grenade_button.anchor_bottom = 0.74
    grenade_button.pressed.connect(_throw_grenade)
    layer.add_child(grenade_button)
    var camera_button := Button.new()
    camera_button.text = "CAM"
    camera_button.anchor_left = 0.84
    camera_button.anchor_top = 0.46
    camera_button.anchor_right = 0.98
    camera_button.anchor_bottom = 0.57
    camera_button.pressed.connect(_toggle_camera)
    layer.add_child(camera_button)

func _make_hold_button(parent: CanvasLayer, label_text: String, action_name: String, left: float, top: float, right: float, bottom: float) -> void:
    var button := Button.new()
    button.text = label_text
    button.anchor_left = left
    button.anchor_top = top
    button.anchor_right = right
    button.anchor_bottom = bottom
    button.offset_left = 2
    button.offset_top = 2
    button.offset_right = -2
    button.offset_bottom = -2
    button.modulate = Color(1, 1, 1, 0.78)
    button.button_down.connect(_set_held.bind(action_name, true))
    button.button_up.connect(_set_held.bind(action_name, false))
    parent.add_child(button)

func _toggle_camera() -> void:
    first_person = not first_person
    camera_node.position.z = 0.05 if first_person else 4.2
    camera_node.position.y = 0.05 if first_person else 0.35
    camera_node.rotation.x = 0.0 if first_person else deg_to_rad(-8)
    visual_root.visible = not first_person

func _set_held(action_name: String, pressed: bool) -> void:
    held_actions[action_name] = pressed
