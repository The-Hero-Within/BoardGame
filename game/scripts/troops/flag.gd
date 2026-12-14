class_name Flag
extends Troop

const ID := "flag"

func _init() -> void:
	id = ID
	display_name = "Flag"
	cost = 0
	limit = 1
	max_hp = 1
	color = Color(0.86, 0.62, 0.16)
	can_buy = false

func build_body() -> MeshInstance3D:
	var pole := CylinderMesh.new()
	pole.top_radius = 0.012
	pole.bottom_radius = 0.012
	pole.height = 0.22
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = pole
	mesh_instance.position.y = 0.11
	return mesh_instance
