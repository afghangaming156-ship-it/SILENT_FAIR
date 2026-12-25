extends CharacterBody3D

@export var walk_speed := 5.0
@export var sprint_speed := 8.0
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
var touch_look_index := -1
var previous_touch := Vector2.ZERO

func _ready() -> void:
    _setup_input()
    _build_player()
    _build_mobile_controls()
    Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _setup_input() -> void:
    _add_key_action("move_forward", KEY_W)
    _add_key_action("move_back", KEY_S)
    _add_key_action("move_left", KEY_A)
    _add_key_action("move_right", KEY_D)
    _add_key_action("jump", KEY_SPACE)
    _add_key_action("sprint", KEY_SHIFT)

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
    visual_root.name = "Visual"
    add_child(visual_root)
    _add_visual_capsule(Vector3(0, 1.12, 0), 0.34, 0.92, Color(0.08, 0.09, 0.10))
    _add_visual_capsule(Vector3(0, 1.83, 0), 0.23, 0.34, Color(0.72, 0.48, 0.34))
    _add_visual_capsule(Vector3(0, 0.48, 0), 0.14, 0.78, Color(0.06, 0.07, 0.08))

    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.55, 0)
    add_child(camera_pivot)
    camera_node = Camera3D.new()
    camera_node.position = Vector3(0, 0.35, 4.2)
    camera_node.rotation.x = deg_to_rad(-8)
    camera_node.current = true
    camera_pivot.add_child(camera_node)

func _add_visual_capsule(at: Vector3, radius: float, height: float, color: Color) -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = radius
    mesh.height = height
    mesh_node.mesh = mesh
    mesh_node.position = at
    var material := StandardMaterial3D.new()
    material.albedo_color = color
    mesh_node.material_override = material
    visual_root.add_child(mesh_node)

func _physics_process(delta: float) -> void:
    if not is_on_floor():
        velocity.y -= gravity * delta
    elif Input.is_action_just_pressed("jump") or _is_held("jump"):
        velocity.y = jump_velocity

    var input_vector := Vector2(
        float(Input.is_action_pressed("move_right") or _is_held("move_right")) - float(Input.is_action_pressed("move_left") or _is_held("move_left")),
        float(Input.is_action_pressed("move_back") or _is_held("move_back")) - float(Input.is_action_pressed("move_forward") or _is_held("move_forward"))
    )
    var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
    var speed := sprint_speed if Input.is_action_pressed("sprint") or _is_held("sprint") else walk_speed
    if direction.length() > 0.001:
        velocity.x = direction.x * speed
        velocity.z = direction.z * speed
        visual_root.rotation.y = atan2(-direction.x, -direction.z)
    else:
        velocity.x = move_toward(velocity.x, 0.0, walk_speed * 7.0 * delta)
        velocity.z = move_toward(velocity.z, 0.0, walk_speed * 7.0 * delta)
    move_and_slide()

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
        previous_touch = event.position

func _look(relative: Vector2) -> void:
    yaw -= relative.x * mouse_sensitivity
    pitch = clampf(pitch - relative.y * mouse_sensitivity, deg_to_rad(-65), deg_to_rad(65))
    rotation.y = yaw
    camera_pivot.rotation.x = pitch

func _build_mobile_controls() -> void:
    var layer := CanvasLayer.new()
    layer.name = "MobileControls"
    add_child(layer)
    _make_hold_button(layer, "▲", "move_forward", 0.04, 0.70, 0.15, 0.82)
    _make_hold_button(layer, "▼", "move_back", 0.04, 0.84, 0.15, 0.96)
    _make_hold_button(layer, "◀", "move_left", 0.0, 0.82, 0.11, 0.94)
    _make_hold_button(layer, "▶", "move_right", 0.12, 0.82, 0.23, 0.94)
    _make_hold_button(layer, "RUN", "sprint", 0.20, 0.70, 0.32, 0.82)
    _make_hold_button(layer, "JUMP", "jump", 0.84, 0.78, 0.98, 0.94)
    var camera_button := Button.new()
    camera_button.text = "CAM"
    camera_button.anchor_left = 0.84
    camera_button.anchor_top = 0.64
    camera_button.anchor_right = 0.98
    camera_button.anchor_bottom = 0.75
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
