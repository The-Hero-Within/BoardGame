class_name Cavalry
extends Troop

const ID := "cavalry"

func _init() -> void:
	id = ID
	display_name = "Cavalry"
	cost = 6
	limit = 2
	max_hp = 1
	color = Color(0.72, 0.42, 0.26)
	can_buy = true

func build_body() -> MeshInstance3D:
	var body := CylinderMesh.new()
	body.top_radius = 0.055
	body.bottom_radius = 0.065
	body.height = 0.14
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = body
	mesh_instance.position.y = body.height * 0.5
	return mesh_instance
