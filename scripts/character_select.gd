extends Node3D

const CHARACTER_DATA_PATH := "res://data/characters.json"

var characters: Array = []
var selected_index := 0
var outfit_index := 0
var preview_root: Node3D
var info_label: Label
var outfit_label: Label
var unlock_label: Label
var profile_label: Label
var left_arm: MeshInstance3D
var right_arm: MeshInstance3D
var left_leg: MeshInstance3D
var right_leg: MeshInstance3D
var run_enabled := false
var animation_clock := 0.0
var jump_height := 0.0
var jump_velocity := 0.0

const SKIN := Color(0.72, 0.48, 0.34)
const DARK := Color(0.08, 0.09, 0.10)
const RED := Color(0.62, 0.08, 0.09)
const WHITE := Color(0.88, 0.86, 0.79)
const GOLD := Color(0.72, 0.52, 0.18)

func _ready() -> void:
    _load_characters()
    _build_stage()
    _build_interface()
    _select_character(0)

func _process(delta: float) -> void:
    animation_clock += delta * (8.0 if run_enabled else 2.0)
    if jump_height > 0.0 or jump_velocity > 0.0:
        jump_velocity -= 12.0 * delta
        jump_height = maxf(0.0, jump_height + jump_velocity * delta)
        if jump_height == 0.0:
            jump_velocity = 0.0
    if is_instance_valid(preview_root):
        var idle_bob := 0.025 * sin(animation_clock) if not run_enabled else 0.0
        preview_root.position.y = jump_height + idle_bob
    var swing := sin(animation_clock) * (0.65 if run_enabled else 0.08)
    if is_instance_valid(left_arm):
        left_arm.rotation.z = swing
    if is_instance_valid(right_arm):
        right_arm.rotation.z = -swing
    if is_instance_valid(left_leg):
        left_leg.rotation.z = -swing * 0.75
    if is_instance_valid(right_leg):
        right_leg.rotation.z = swing * 0.75

func _set_running(enabled: bool) -> void:
    run_enabled = enabled

func _jump() -> void:
    if jump_height <= 0.0:
        jump_velocity = 6.2

func _load_characters() -> void:
    if not FileAccess.file_exists(CHARACTER_DATA_PATH):
        push_warning("Character data file is missing.")
        return
    var parsed = JSON.parse_string(FileAccess.get_file_as_string(CHARACTER_DATA_PATH))
    if parsed is Dictionary:
        characters = parsed.get("characters", [])

func _build_stage() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.48, 0.53, 0.62)
    environment.ambient_light_energy = 0.7
    world.environment = environment
    add_child(world)

    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-35, -25, 0)
    light.light_energy = 1.25
    light.shadow_enabled = true
    add_child(light)

    var camera := Camera3D.new()
    camera.position = Vector3(0, 1.7, 6.2)
    camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
    add_child(camera)
    camera.current = true

    var floor := MeshInstance3D.new()
    var floor_mesh := PlaneMesh.new()
    floor_mesh.size = Vector2(12, 12)
    floor.mesh = floor_mesh
    floor.position.y = -0.04
    var floor_mat := StandardMaterial3D.new()
    floor_mat.albedo_color = Color(0.22, 0.24, 0.22)
    floor_mat.roughness = 0.95
    floor.material_override = floor_mat
    add_child(floor)

    preview_root = Node3D.new()
    preview_root.name = "CharacterPreview"
    add_child(preview_root)

func _build_interface() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)

    var panel := PanelContainer.new()
    panel.anchor_left = 0.03
    panel.anchor_top = 0.60
    panel.anchor_right = 0.97
    panel.anchor_bottom = 0.97
    layer.add_child(panel)

    var layout := VBoxContainer.new()
    layout.add_theme_constant_override("separation", 8)
    panel.add_child(layout)

    var title := Label.new()
    title.text = "SILENT FIRE  |  CHARACTER SELECT"
    title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    title.add_theme_font_size_override("font_size", 20)
    layout.add_child(title)

    info_label = Label.new()
    info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(info_label)

    profile_label = Label.new()
    profile_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(profile_label)
    unlock_label = Label.new()
    unlock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(unlock_label)

    var characters_row := HBoxContainer.new()
    characters_row.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_child(characters_row)
    for i in range(characters.size()):
        var button := Button.new()
        button.text = str(characters[i].get("name", "Character"))
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_select_character.bind(i))
        characters_row.add_child(button)

    outfit_label = Label.new()
    outfit_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    layout.add_child(outfit_label)

    var action_row := HBoxContainer.new()
    action_row.alignment = BoxContainer.ALIGNMENT_CENTER
    layout.add_child(action_row)

    var outfit_button := Button.new()
    outfit_button.text = "CHANGE OUTFIT"
    outfit_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    outfit_button.pressed.connect(_next_outfit)
    action_row.add_child(outfit_button)

    var run_button := Button.new()
    run_button.text = "RUN / WALK"
    run_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    run_button.toggle_mode = true
    run_button.toggled.connect(_set_running)
    action_row.add_child(run_button)

    var jump_button := Button.new()
    jump_button.text = "JUMP"
    jump_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
    jump_button.pressed.connect(_jump)
    action_row.add_child(jump_button)

    var play_button := Button.new()
    play_button.text = "PLAY"
    play_button.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/mode_select.tscn"))
    layout.add_child(play_button)

func _select_character(index: int) -> void:
    if index < 0 or index >= characters.size():
        return
    var character_id := str(characters[index].get("id", "khan"))
    if not MatchState.is_character_unlocked(character_id):
        if character_id == "pathan" and MatchState.unlock_pathan():
            pass
        else:
            unlock_label.text = "LOCKED: " + str(characters[index].get("unlock", "unknown")).to_upper() + "  |  FC: " + str(MatchState.fc)
            return
    selected_index = index
    MatchState.selected_character = character_id
    MatchState.save_profile()
    outfit_index = 0
    _refresh_preview()

func _next_outfit() -> void:
    if characters.is_empty():
        return
    var outfits: Array = characters[selected_index].get("outfits", [])
    if outfits.size() > 0:
        outfit_index = (outfit_index + 1) % outfits.size()
        _refresh_preview()

func _refresh_preview() -> void:
    for child in preview_root.get_children():
        child.queue_free()
    left_arm = null
    right_arm = null
    left_leg = null
    right_leg = null
    preview_root.position = Vector3.ZERO
    jump_height = 0.0
    jump_velocity = 0.0
    animation_clock = 0.0

    var character: Dictionary = characters[selected_index]
    var outfit_list: Array = character.get("outfits", [])
    var outfit_name := str(outfit_list[outfit_index]) if outfit_list.size() > 0 else "Default"
    var char_id := str(character.get("id", "khan"))

    info_label.text = "%s  |  HEALTH: %s%%" % [character.get("name", "Unknown"), character.get("health_percent", 100)]
    unlock_label.text = "UNLOCKED" if MatchState.is_character_unlocked(char_id) else "LOCKED: " + str(character.get("unlock", "unknown")).to_upper()
    profile_label.text = "LEVEL %d  |  XP %d  |  FC %d" % [MatchState.player_level, MatchState.player_xp, MatchState.fc]
    outfit_label.text = "OUTFIT: %s" % outfit_name.to_upper()

    var clothes_color := DARK
    var accent_color := RED
    if char_id == "sara":
        clothes_color = RED if outfit_name.to_lower().contains("red") else (Color(0.82, 0.12, 0.42) if outfit_name.to_lower().contains("pink") else DARK)
        accent_color = GOLD
    elif char_id == "pathan":
        clothes_color = DARK if outfit_name.to_lower().contains("dervishi") else WHITE
        accent_color = Color(0.20, 0.32, 0.22)
    _build_humanoid(char_id, clothes_color, accent_color, str(character.get("hair", "dark")))

func _build_humanoid(char_id: String, clothes: Color, accent: Color, hair_style: String) -> void:
    # Layered body silhouette
    _add_capsule("Body", Vector3(0, 1.15, 0), 0.34, 0.92, clothes)
    _add_capsule("Neck", Vector3(0, 1.72, 0), 0.12, 0.22, SKIN)
    _add_sphere("Head", Vector3(0, 1.98, 0), Vector3(0.25, 0.31, 0.23), SKIN)

    var hair_color := Color(0.88, 0.88, 0.84) if hair_style.to_lower().contains("white") else Color(0.055, 0.045, 0.035)
    _add_sphere("HairCap", Vector3(0, 2.19, -0.015), Vector3(0.26, 0.15, 0.24), hair_color)

    # Face details, facing the preview camera (+Z)
    _add_sphere("LeftEar", Vector3(-0.25, 1.98, 0), Vector3(0.055, 0.085, 0.055), SKIN)
    _add_sphere("RightEar", Vector3(0.25, 1.98, 0), Vector3(0.055, 0.085, 0.055), SKIN)
    _add_sphere("LeftEye", Vector3(-0.09, 2.02, 0.213), Vector3(0.027, 0.035, 0.018), Color(0.025, 0.025, 0.025))
    _add_sphere("RightEye", Vector3(0.09, 2.02, 0.213), Vector3(0.027, 0.035, 0.018), Color(0.025, 0.025, 0.025))
    _add_box("Nose", Vector3(0, 1.96, 0.235), Vector3(0.055, 0.075, 0.055), SKIN)
    _add_box("Mouth", Vector3(0, 1.88, 0.225), Vector3(0.075, 0.018, 0.018), Color(0.24, 0.07, 0.06))

    if char_id == "sara":
        # Short white hair framing Sara's face
        _add_sphere("HairLeftSide", Vector3(-0.22, 2.04, 0.015), Vector3(0.075, 0.19, 0.16), hair_color)
        _add_sphere("HairRightSide", Vector3(0.22, 2.04, 0.015), Vector3(0.075, 0.19, 0.16), hair_color)
        _add_sphere("HairFringe", Vector3(0, 2.17, 0.17), Vector3(0.19, 0.075, 0.10), hair_color)
    elif char_id == "pathan":
        # Afghan-style pakol cap
        _add_cylinder("Pakol", Vector3(0, 2.23, 0), 0.23, 0.13, Color(0.28, 0.30, 0.25))
        _add_cylinder("PakolBand", Vector3(0, 2.18, 0), 0.235, 0.035, Color(0.13, 0.15, 0.13))

    left_arm = _add_capsule("LeftArm", Vector3(-0.43, 1.24, 0), 0.105, 0.72, clothes)
    right_arm = _add_capsule("RightArm", Vector3(0.43, 1.24, 0), 0.105, 0.72, clothes)
    left_leg = _add_capsule("LeftLeg", Vector3(-0.17, 0.48, 0), 0.13, 0.78, DARK if char_id != "pathan" or clothes == DARK else WHITE)
    right_leg = _add_capsule("RightLeg", Vector3(0.17, 0.48, 0), 0.13, 0.78, DARK if char_id != "pathan" or clothes == DARK else WHITE)

    # Boots and gloves
    var boot_color := Color(0.055, 0.06, 0.055) if char_id != "pathan" or clothes == DARK else Color(0.34, 0.31, 0.25)
    _add_box("LeftBoot", Vector3(-0.17, 0.105, 0.045), Vector3(0.25, 0.20, 0.39), boot_color)
    _add_box("RightBoot", Vector3(0.17, 0.105, 0.045), Vector3(0.25, 0.20, 0.39), boot_color)
    _add_sphere("LeftGlove", Vector3(-0.44, 0.88, 0.015), Vector3(0.115, 0.13, 0.11), boot_color)
    _add_sphere("RightGlove", Vector3(0.44, 0.88, 0.015), Vector3(0.115, 0.13, 0.11), boot_color)

    # Tactical vest, shoulder protection, straps and equipment
    if char_id != "pathan" or clothes == DARK:
        _add_box("TacticalVest", Vector3(0, 1.30, 0.285), Vector3(0.48, 0.55, 0.12), Color(0.12, 0.14, 0.12))
        _add_box("VestFrontPanel", Vector3(0, 1.34, 0.355), Vector3(0.30, 0.27, 0.025), accent)
        _add_box("LeftShoulderPad", Vector3(-0.39, 1.48, 0), Vector3(0.20, 0.16, 0.25), Color(0.10, 0.12, 0.10))
        _add_box("RightShoulderPad", Vector3(0.39, 1.48, 0), Vector3(0.20, 0.16, 0.25), Color(0.10, 0.12, 0.10))
        for pouch_x in [-0.17, 0.0, 0.17]:
            _add_box("AmmoPouch", Vector3(pouch_x, 1.12, 0.365), Vector3(0.12, 0.16, 0.08), accent.darkened(0.25))
        _add_box("ChestMark", Vector3(0, 1.57, 0.345), Vector3(0.18, 0.07, 0.025), accent)
        _add_box("UtilityBelt", Vector3(0, 0.91, 0.02), Vector3(0.63, 0.10, 0.39), Color(0.10, 0.11, 0.09))
    else:
        # Afghan clothing: long tunic and waistcoat details
        _add_box("AfghanWaistcoat", Vector3(0, 1.28, 0.285), Vector3(0.43, 0.48, 0.08), Color(0.68, 0.65, 0.56))
        _add_box("WaistSash", Vector3(0, 0.94, 0.02), Vector3(0.62, 0.09, 0.38), accent)
        _add_box("TunicTrim", Vector3(0, 1.52, 0.337), Vector3(0.055, 0.28, 0.018), Color(0.38, 0.31, 0.20))

    if char_id == "khan":
        _add_box("DervishiBand", Vector3(0, 0.99, 0.03), Vector3(0.66, 0.07, 0.40), accent)
    elif char_id == "sara":
        _add_box("SaraBelt", Vector3(0, 0.94, 0.03), Vector3(0.56, 0.07, 0.36), GOLD)
        _add_sphere("BeltBuckle", Vector3(0, 0.94, 0.225), Vector3(0.07, 0.07, 0.025), GOLD)

func _add_cylinder(part_name: String, at: Vector3, radius: float, height: float, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := CylinderMesh.new()
    mesh.top_radius = radius
    mesh.bottom_radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = at
    node.material_override = _material(color)
    preview_root.add_child(node)

func _material(color: Color) -> StandardMaterial3D:
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    material.roughness = 0.82
    return material

func _add_capsule(part_name: String, at: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    node.mesh = mesh
    node.position = at
    node.material_override = _material(color)
    preview_root.add_child(node)
    return node

func _add_sphere(part_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 2.0
    node.mesh = mesh
    node.position = at
    node.scale = dimensions
    node.material_override = _material(color)
    preview_root.add_child(node)

func _add_box(part_name: String, at: Vector3, dimensions: Vector3, color: Color) -> void:
    var node := MeshInstance3D.new()
    node.name = part_name
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    node.mesh = mesh
    node.position = at
    node.material_override = _material(color)
    preview_root.add_child(node)
