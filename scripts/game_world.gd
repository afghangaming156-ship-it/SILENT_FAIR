extends Node3D

func _ready() -> void:
    _build_environment()
    _build_arena()
    _spawn_player()
    _spawn_match_manager()
    _spawn_bots()
    _build_hud()

func _build_environment() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.48, 0.61, 0.72)
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.72, 0.74, 0.76)
    environment.ambient_light_energy = 0.85
    environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    environment.fog_enabled = true
    environment.fog_light_color = Color(0.58, 0.62, 0.64)
    environment.fog_density = 0.003
    world.environment = environment
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _build_arena() -> void:
    # Compact, symmetrical TDM arena. Keep the middle room roofless with
    # four completely open passages and keep both spawn lanes readable.
    _add_static_box("Ground", Vector3(0, -0.25, 0), Vector3(36, 0.5, 52), Color(0.43, 0.35, 0.25))

    var wall_color := Color(0.39, 0.41, 0.42)
    var wall_top := Color(0.48, 0.50, 0.51)
    _add_static_box("NorthWall", Vector3(0, 1.6, -26), Vector3(36, 3.2, 0.8), wall_color)
    _add_static_box("SouthWall", Vector3(0, 1.6, 26), Vector3(36, 3.2, 0.8), wall_color)
    _add_static_box("WestWall", Vector3(-18, 1.6, 0), Vector3(0.8, 3.2, 52), wall_color)
    _add_static_box("EastWall", Vector3(18, 1.6, 0), Vector3(0.8, 3.2, 52), wall_color)
    # Simple concrete coping along the inside of the perimeter.
    _add_static_box("NorthWallCap", Vector3(0, 3.25, -25.55), Vector3(36, 0.18, 0.18), wall_top)
    _add_static_box("SouthWallCap", Vector3(0, 3.25, 25.55), Vector3(36, 0.18, 0.18), wall_top)
    _add_static_box("WestWallCap", Vector3(-17.55, 3.25, 0), Vector3(0.18, 0.18, 52), wall_top)
    _add_static_box("EastWallCap", Vector3(17.55, 3.25, 0), Vector3(0.18, 0.18, 52), wall_top)

    # Central roofless four-way room. Four wall sections on each side leave
    # wide north, south, east and west passages; there are no doors.
    var room_wall := Color(0.39, 0.41, 0.42)
    _add_static_box("CenterNorthWest", Vector3(-4.0, 1.35, -5.0), Vector3(2.0, 2.7, 0.5), room_wall)
    _add_static_box("CenterNorthEast", Vector3(4.0, 1.35, -5.0), Vector3(2.0, 2.7, 0.5), room_wall)
    _add_static_box("CenterSouthWest", Vector3(-4.0, 1.35, 5.0), Vector3(2.0, 2.7, 0.5), room_wall)
    _add_static_box("CenterSouthEast", Vector3(4.0, 1.35, 5.0), Vector3(2.0, 2.7, 0.5), room_wall)
    _add_static_box("CenterWestNorth", Vector3(-5.0, 1.35, -4.0), Vector3(0.5, 2.7, 2.0), room_wall)
    _add_static_box("CenterWestSouth", Vector3(-5.0, 1.35, 4.0), Vector3(0.5, 2.7, 2.0), room_wall)
    _add_static_box("CenterEastNorth", Vector3(5.0, 1.35, -4.0), Vector3(0.5, 2.7, 2.0), room_wall)
    _add_static_box("CenterEastSouth", Vector3(5.0, 1.35, 4.0), Vector3(0.5, 2.7, 2.0), room_wall)

    # Two olive military containers on each half: one short and one long.
    var container_color := Color(0.15, 0.21, 0.12)
    _add_container("NorthShortContainer", Vector3(-7.5, 1.25, -10.0), Vector3(5.5, 2.5, 2.4), container_color)
    _add_container("NorthLongContainer", Vector3(7.5, 1.25, -10.0), Vector3(2.4, 2.5, 7.5), container_color)
    _add_container("SouthShortContainer", Vector3(7.5, 1.25, 10.0), Vector3(5.5, 2.5, 2.4), container_color)
    _add_container("SouthLongContainer", Vector3(-7.5, 1.25, 10.0), Vector3(2.4, 2.5, 7.5), container_color)

    # Keep team start zones open and visually distinct without adding cover.
    _add_static_box("NorthSpawnPad", Vector3(0, 0.015, -21.0), Vector3(9.0, 0.03, 2.2), Color(0.35, 0.32, 0.25))
    _add_static_box("SouthSpawnPad", Vector3(0, 0.015, 21.0), Vector3(9.0, 0.03, 2.2), Color(0.35, 0.32, 0.25))

func _make_surface_material(base_color: Color, metallic_value: float, roughness_value: float, noise_frequency: float, uv_scale: Vector3) -> StandardMaterial3D:
    var noise := FastNoiseLite.new()
    noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
    noise.frequency = noise_frequency
    noise.fractal_type = FastNoiseLite.FRACTAL_FBM
    noise.fractal_octaves = 4
    noise.fractal_gain = 0.52
    noise.fractal_lacunarity = 2.0

    var texture := NoiseTexture2D.new()
    texture.width = 256
    texture.height = 256
    texture.seamless = true
    texture.noise = noise

    var material := StandardMaterial3D.new()
    material.albedo_color = base_color
    material.albedo_texture = texture
    material.metallic = metallic_value
    material.roughness = roughness_value
    material.uv1_scale = uv_scale
    return material

func _add_container(object_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = at
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    var material := _make_surface_material(color, 0.42, 0.78, 0.075, Vector3(2.8, 2.8, 2.8))
    mesh_node.material_override = material
    body.add_child(mesh_node)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    body.add_child(collision)

    # Raised narrow ribs give the container a recognizable corrugated-metal look.
    var rib_material := StandardMaterial3D.new()
    rib_material.albedo_color = Color(0.21, 0.27, 0.17)
    rib_material.metallic = 0.32
    rib_material.roughness = 0.68
    var rib_count := 8
    if dimensions.x >= dimensions.z:
        for i in range(rib_count):
            var rib := MeshInstance3D.new()
            var rib_mesh := BoxMesh.new()
            rib_mesh.size = Vector3(0.10, dimensions.y * 0.94, dimensions.z + 0.035)
            rib.mesh = rib_mesh
            rib.position = Vector3(-dimensions.x * 0.43 + float(i) * dimensions.x * 0.86 / float(rib_count - 1), 0, 0)
            rib.material_override = rib_material
            body.add_child(rib)
    else:
        for i in range(rib_count):
            var rib := MeshInstance3D.new()
            var rib_mesh := BoxMesh.new()
            rib_mesh.size = Vector3(dimensions.x + 0.035, dimensions.y * 0.94, 0.10)
            rib.mesh = rib_mesh
            rib.position = Vector3(0, 0, -dimensions.z * 0.43 + float(i) * dimensions.z * 0.86 / float(rib_count - 1))
            rib.material_override = rib_material
            body.add_child(rib)
    add_child(body)

func _add_static_box(object_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = at
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    var material: StandardMaterial3D
    if object_name == "Ground":
        material = _make_surface_material(color, 0.0, 1.0, 0.022, Vector3(5.0, 5.0, 5.0))
    elif object_name.contains("Wall"):
        material = _make_surface_material(color, 0.0, 0.96, 0.11, Vector3(2.0, 2.0, 2.0))
    elif object_name.contains("SpawnPad"):
        material = _make_surface_material(color, 0.0, 1.0, 0.045, Vector3(3.0, 3.0, 3.0))
    else:
        material = _make_surface_material(color, 0.0, 0.9, 0.06, Vector3(2.0, 2.0, 2.0))
    mesh_node.material_override = material
    body.add_child(mesh_node)
    var collision := CollisionShape3D.new()
    var shape := BoxShape3D.new()
    shape.size = dimensions
    collision.shape = shape
    body.add_child(collision)
    add_child(body)

func _spawn_training_targets() -> void:
    var target_script = load("res://scripts/training_target.gd")
    if target_script == null:
        push_error("Training target script could not be loaded.")
        return
    for i in range(3):
        var target := StaticBody3D.new()
        target.set_script(target_script)
        target.name = "TrainingTarget_%d" % i
        target.position = Vector3((i - 1) * 5.0, 1.0, -10.0)
        var mesh_node := MeshInstance3D.new()
        mesh_node.name = "TargetMesh"
        var mesh := CylinderMesh.new()
        mesh.top_radius = 0.62
        mesh.bottom_radius = 0.62
        mesh.height = 1.8
        mesh_node.mesh = mesh
        var material := StandardMaterial3D.new()
        material.albedo_color = Color(0.78, 0.16, 0.12)
        material.roughness = 0.7
        mesh_node.material_override = material
        target.add_child(mesh_node)
        var collision := CollisionShape3D.new()
        var shape := CylinderShape3D.new()
        shape.radius = 0.62
        shape.height = 1.8
        collision.shape = shape
        target.add_child(collision)
        add_child(target)

func _spawn_player() -> void:
    var player_script = load("res://scripts/player_controller.gd")
    if player_script == null:
        push_error("Player controller script could not be loaded.")
        return
    var player := CharacterBody3D.new()
    player.set_script(player_script)
    player.name = "Player"
    player.position = Vector3(0, 0.1, 17)
    add_child(player)


func _spawn_bots() -> void:
    var bot_script = load("res://scripts/bot_controller.gd")
    if bot_script == null:
        push_error("Bot controller script could not be loaded.")
        return
    if MatchState.selected_mode != "GUNS GAME":
        for i in range(3):
            _create_bot(bot_script, 0, Vector3(-9.0 + i * 6.0, 0.2, 18.0), "Ally_%d" % i)
    for i in range(4):
        _create_bot(bot_script, 1, Vector3(-9.0 + i * 6.0, 0.2, -18.0), "Enemy_%d" % i)

func _create_bot(bot_script: Script, bot_team: int, spawn_at: Vector3, bot_name: String) -> void:
    var bot := CharacterBody3D.new()
    bot.set_script(bot_script)
    bot.name = bot_name
    bot.team = bot_team
    bot.bot_name = bot_name
    bot.position = spawn_at
    add_child(bot)

func _spawn_match_manager() -> void:
    var manager_script = load("res://scripts/match_manager.gd")
    if manager_script == null:
        push_error("Match manager script could not be loaded.")
        return
    var manager := Node.new()
    manager.name = "MatchManager"
    manager.set_script(manager_script)
    add_child(manager)

func _build_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    var title := Label.new()
    title.text = "SILENT FIRE  |  " + MatchState.selected_mode
    title.position = Vector2(18, 14)
    title.add_theme_font_size_override("font_size", 20)
    layer.add_child(title)
    var crosshair := Label.new()
    crosshair.text = "+"
    crosshair.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
    crosshair.position = Vector2(-8, -16)
    crosshair.add_theme_font_size_override("font_size", 28)
    layer.add_child(crosshair)
    var back := Button.new()
    back.text = "BACK"
    back.anchor_left = 0.82
    back.anchor_top = 0.03
    back.anchor_right = 0.98
    back.anchor_bottom = 0.12
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/character_select.tscn"))
    layer.add_child(back)
