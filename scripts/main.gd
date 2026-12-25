extends Node3D

const ARENA_SIZE := Vector3(32.0, 0.5, 48.0)
const WALL_HEIGHT := 3.0
const WALL_THICKNESS := 0.8

func _ready() -> void:
    _build_arena()
    _show_start_message()

func _build_arena() -> void:
    var ground := get_node_or_null("Ground/GroundMesh") as MeshInstance3D
    if ground:
        var floor_mesh := BoxMesh.new()
        floor_mesh.size = ARENA_SIZE
        ground.mesh = floor_mesh
        var floor_material := StandardMaterial3D.new()
        floor_material.albedo_color = Color(0.42, 0.34, 0.24)
        ground.material_override = floor_material

    _add_wall(Vector3(0, WALL_HEIGHT / 2.0, -24), Vector3(32, WALL_HEIGHT, WALL_THICKNESS))
    _add_wall(Vector3(0, WALL_HEIGHT / 2.0, 24), Vector3(32, WALL_HEIGHT, WALL_THICKNESS))
    _add_wall(Vector3(-16, WALL_HEIGHT / 2.0, 0), Vector3(WALL_THICKNESS, WALL_HEIGHT, 48))
    _add_wall(Vector3(16, WALL_HEIGHT / 2.0, 0), Vector3(WALL_THICKNESS, WALL_HEIGHT, 48))

func _add_wall(at: Vector3, dimensions: Vector3) -> void:
    var wall := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dimensions
    wall.mesh = mesh
    wall.position = at
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.38, 0.40, 0.40)
    wall.material_override = material
    add_child(wall)

func _show_start_message() -> void:
    print("SILENT FIRE project started. Character roster data is in res://data/characters.json.")
