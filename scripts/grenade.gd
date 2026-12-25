extends RigidBody3D

@export var team := 0
@export var fuse_seconds := 2.5
@export var blast_radius := 5.0
@export var damage := 65
var fuse_left := 2.5

func _ready() -> void:
    fuse_left = fuse_seconds
    mass = 0.45
    gravity_scale = 1.0
    continuous_cd = true
    var mesh_node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.16
    mesh.height = 0.32
    mesh_node.mesh = mesh
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.12, 0.20, 0.12)
    material.roughness = 0.65
    mesh_node.material_override = material
    add_child(mesh_node)
    var collision := CollisionShape3D.new()
    var shape := SphereShape3D.new()
    shape.radius = 0.16
    collision.shape = shape
    add_child(collision)

func _physics_process(delta: float) -> void:
    fuse_left -= delta
    if fuse_left <= 0.0:
        _explode()

func _explode() -> void:
    var sphere := SphereShape3D.new()
    sphere.radius = blast_radius
    var query := PhysicsShapeQueryParameters3D.new()
    query.shape = sphere
    query.transform = Transform3D(Basis.IDENTITY, global_position)
    query.collide_with_areas = true
    query.collide_with_bodies = true
    var hits := get_world_3d().direct_space_state.intersect_shape(query, 48)
    var damaged: Array[Node] = []
    for hit in hits:
        var collider = hit.get("collider")
        if collider == null or collider == self or damaged.has(collider):
            continue
        if collider.has_method("take_damage") and int(collider.get("team")) != team:
            var distance := global_position.distance_to(collider.global_position)
            var scaled_damage := int(float(damage) * clampf(1.0 - distance / blast_radius, 0.25, 1.0))
            collider.take_damage(scaled_damage, team)
            damaged.append(collider)
    var flash := OmniLight3D.new()
    flash.light_color = Color(1.0, 0.45, 0.12)
    flash.light_energy = 5.0
    flash.omni_range = blast_radius * 1.5
    get_tree().current_scene.add_child(flash)
    flash.global_position = global_position
    get_tree().create_timer(0.12).timeout.connect(func():
        if is_instance_valid(flash):
            flash.queue_free()
    )
    queue_free()
