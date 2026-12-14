class_name Troop
extends RefCounted

## Shared facts for every piece. Each troop has its own file that fills these in.
const ID := ""

var id := ""
var display_name := ""
var cost := 0
var limit := 0
var max_hp := 1
var color := Color.WHITE
var can_buy := false

func build_body() -> MeshInstance3D:
	var body := CylinderMesh.new()
	body.top_radius = 0.055
	body.bottom_radius = 0.065
	body.height = 0.1
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.mesh = body
	mesh_instance.position.y = body.height * 0.5
	return mesh_instance
