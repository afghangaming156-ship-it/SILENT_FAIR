extends Node3D

var mode_choice := "WAR HOME"
var difficulty_choice := "PRO"

func _ready() -> void:
    _build_scene()

func _build_scene() -> void:
    var world := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_COLOR
    environment.background_color = Color(0.055, 0.075, 0.065)
    world.environment = environment
    add_child(world)
    var light := DirectionalLight3D.new()
    light.rotation_degrees = Vector3(-35, -25, 0)
    add_child(light)
    var camera := Camera3D.new()
    camera.position = Vector3(0, 2.0, 8.0)
    camera.look_at(Vector3.ZERO)
    add_child(camera)
    camera.current = true

    var layer := CanvasLayer.new()
    add_child(layer)
    var panel := PanelContainer.new()
    panel.anchor_left = 0.08
    panel.anchor_top = 0.08
    panel.anchor_right = 0.92
    panel.anchor_bottom = 0.92
    layer.add_child(panel)
    var column := VBoxContainer.new()
    column.add_theme_constant_override("separation", 14)
    panel.add_child(column)
    var heading := Label.new()
    heading.text = "SILENT FIRE  |  SELECT MODE"
    heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    heading.add_theme_font_size_override("font_size", 26)
    column.add_child(heading)
    _add_mode_button(column, "WAR HOME", "Two teams • first to 20 kills")
    _add_mode_button(column, "GUNS GAME", "Weapon progression • final pistol kill")
    _add_mode_button(column, "ROOM", "4 vs 4 • 5 minutes • higher score wins")
    var difficulty_title := Label.new()
    difficulty_title.text = "BOT DIFFICULTY"
    difficulty_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
    column.add_child(difficulty_title)
    var difficulty_row := HBoxContainer.new()
    column.add_child(difficulty_row)
    for difficulty in ["NOOB", "PRO", "HARD"]:
        var button := Button.new()
        button.text = difficulty
        button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
        button.pressed.connect(_choose_difficulty.bind(difficulty))
        difficulty_row.add_child(button)
    var start := Button.new()
    start.text = "START MATCH"
    start.custom_minimum_size.y = 54
    start.pressed.connect(_start_match)
    column.add_child(start)
    var back := Button.new()
    back.text = "BACK"
    back.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/character_select.tscn"))
    column.add_child(back)

func _add_mode_button(parent: VBoxContainer, mode: String, detail: String) -> void:
    var button := Button.new()
    button.text = mode + "  —  " + detail
    button.custom_minimum_size.y = 52
    button.pressed.connect(_choose_mode.bind(mode))
    parent.add_child(button)

func _choose_mode(mode: String) -> void:
    mode_choice = mode

func _choose_difficulty(difficulty: String) -> void:
    difficulty_choice = difficulty

func _start_match() -> void:
    MatchState.configure_mode(mode_choice)
    MatchState.bot_difficulty = difficulty_choice
    get_tree().change_scene_to_file("res://scenes/game.tscn")
