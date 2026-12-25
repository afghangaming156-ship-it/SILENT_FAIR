extends StaticBody3D

@export var max_health := 100
var health := 100
var mesh_node: MeshInstance3D
var base_material: StandardMaterial3D

func _ready() -> void:
    health = max_health
    mesh_node = get_node_or_null("TargetMesh")
    if mesh_node != null and mesh_node.material_override is StandardMaterial3D:
        base_material = mesh_node.material_override.duplicate()
        mesh_node.material_override = base_material

func take_damage(amount: int) -> void:
    health = maxi(0, health - amount)
    if mesh_node != null and base_material != null:
        var damaged := base_material.duplicate()
        damaged.albedo_color = Color(0.85, 0.18, 0.12) if health > 0 else Color(0.15, 0.15, 0.15)
        mesh_node.material_override = damaged
    if health <= 0:
        health = max_health
        if mesh_node != null and base_material != null:
            mesh_node.material_override = base_material
