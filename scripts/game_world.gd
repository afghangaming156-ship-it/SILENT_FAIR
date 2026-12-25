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
    environment.ambient_light_energy = 0.8
    world.environment = environment
    add_child(world)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.25
    sun.shadow_enabled = true
    add_child(sun)

func _build_arena() -> void:
    _add_static_box("Ground", Vector3(0, -0.25, 0), Vector3(34, 0.5, 50), Color(0.42, 0.34, 0.24))
    var wall_color := Color(0.38, 0.40, 0.40)
    _add_static_box("NorthWall", Vector3(0, 1.5, -25), Vector3(34, 3, 0.8), wall_color)
    _add_static_box("SouthWall", Vector3(0, 1.5, 25), Vector3(34, 3, 0.8), wall_color)
    _add_static_box("WestWall", Vector3(-17, 1.5, 0), Vector3(0.8, 3, 50), wall_color)
    _add_static_box("EastWall", Vector3(17, 1.5, 0), Vector3(0.8, 3, 50), wall_color)

    # Open central four-way room: four wall sections, no roof and no doors.
    var room_wall := Color(0.38, 0.40, 0.40)
    _add_static_box("CenterNorthWest", Vector3(-4.0, 1.25, -5.0), Vector3(2.0, 2.5, 0.45), room_wall)
    _add_static_box("CenterNorthEast", Vector3(4.0, 1.25, -5.0), Vector3(2.0, 2.5, 0.45), room_wall)
    _add_static_box("CenterSouthWest", Vector3(-4.0, 1.25, 5.0), Vector3(2.0, 2.5, 0.45), room_wall)
    _add_static_box("CenterSouthEast", Vector3(4.0, 1.25, 5.0), Vector3(2.0, 2.5, 0.45), room_wall)
    _add_static_box("CenterWestNorth", Vector3(-5.0, 1.25, -4.0), Vector3(0.45, 2.5, 2.0), room_wall)
    _add_static_box("CenterWestSouth", Vector3(-5.0, 1.25, 4.0), Vector3(0.45, 2.5, 2.0), room_wall)
    _add_static_box("CenterEastNorth", Vector3(5.0, 1.25, -4.0), Vector3(0.45, 2.5, 2.0), room_wall)
    _add_static_box("CenterEastSouth", Vector3(5.0, 1.25, 4.0), Vector3(0.45, 2.5, 2.0), room_wall)
    var container_color := Color(0.16, 0.22, 0.12)
    _add_static_box("GreenContainerA", Vector3(-7, 1.2, -8), Vector3(5, 2.4, 2.2), container_color)
    _add_static_box("GreenContainerB", Vector3(7, 1.2, 8), Vector3(5, 2.4, 2.2), container_color)
    _add_static_box("GreenContainerLongA", Vector3(7, 1.2, -8), Vector3(2.2, 2.4, 7), container_color)
    _add_static_box("GreenContainerLongB", Vector3(-7, 1.2, 8), Vector3(2.2, 2.4, 7), container_color)

func _add_static_box(object_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var body := StaticBody3D.new()
    body.name = object_name
    body.position = at
    var mesh_node := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    mesh_node.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.9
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
