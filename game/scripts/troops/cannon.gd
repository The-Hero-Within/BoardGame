class_name Cannon
extends Troop

const ID := "cannon"

func _init() -> void:
	id = ID
	display_name = "Cannon"
	cost = 9
	limit = 2
	max_hp = 2
	color = Color(0.32, 0.33, 0.36)
	can_buy = true

func build_body() -> MeshInstance3D:
	var barrel := BoxMesh.new()
	barrel.size = Vector3(0.11, 0.07, 0.16)
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = barrel
	mesh_instance.position.y = 0.06
	return mesh_instance
