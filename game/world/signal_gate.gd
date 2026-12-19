extends Node3D

const Batch = preload("res://world/batch.gd")
const Route = preload("res://world/route.gd")
const STEEL := Color("263747")
const PAINT := Color("ed7628")
const BONE := Color("d4d5c8")
var catwalk := preload("res://world/catwalk.gd").new()
var door := Batch.new(self, "Bulkhead")
var strips := StandardMaterial3D.new()
var sign_label := Label3D.new()

func _ready() -> void:
	position = Route.point(Route.GATE)
	rotation.y = Route.heading(Route.POINTS[3] - Route.POINTS[1])
	add_child(catwalk)
	var frame := Batch.new(self, "PowerArch")
	var lamps := Batch.new(self, "Indicators")
	for side in [-1,1]:
		var x: float = side * 4.3
		frame.box(Vector3(x,3,0),Vector3(1.2,6,3.6),STEEL,Basis.IDENTITY,true)
		frame.box(Vector3(x,1,0),Vector3(1.48,2,3.9),PAINT)
		frame.box(Vector3(x,4,0),Vector3(1.32,2.8,3.8),BONE)
		lamps.box(Vector3(x,3.52,0),Vector3(.4,4.4,4),Color.WHITE)
		frame.box(Vector3(side*9.3,2.2,0),Vector3(9,4.4,2),STEEL,Basis.IDENTITY,true)
		for j in 7:
			frame.box(Vector3(side*(5.2+j*1.3),2.3,0),Vector3(.42,4.6,2.5),BONE)
	frame.box(Vector3(0,6,0),Vector3(10.3,1.4,4.3),STEEL,Basis.IDENTITY,true)
	frame.box(Vector3(0,6.78,0),Vector3(10.6,.18,4.6),PAINT)
	lamps.box(Vector3(0,5.23,0),Vector3(7.5,.12,3.9),Color.WHITE)
	frame.finish()
	strips.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	strips.albedo_color = Color("ff6e32")
	lamps.finish(strips,false)
	for j in 8:
		door.box(Vector3(0,j*.68+.31,0),Vector3(7.4,.64,.4),STEEL if j%2 else Color("455160"))
	door.collider(Vector3(0,2.7,0),Vector3(7.4,5.4,.51))
	for j in range(-3,4):
		door.box(Vector3(j,2.65,.24),Vector3(.5,.94,.07),PAINT,Basis(Vector3.BACK,-.48))
	door.finish()
	sign_label.text = "G A T E   /   O F F L I N E"
	sign_label.font_size = 72
	sign_label.pixel_size = .009
	sign_label.outline_size = 0
	sign_label.position = Vector3(0,6,2.17)
	add_child(sign_label)
	set_process(false)

func restore() -> void:
	sign_label.text = "H A V E N"
	sign_label.rotation.y = PI
	sign_label.position.z = -2.17
	strips.albedo_color = Color("57fff1")
	door.body.collision_layer = 0
	set_process(true)

func _process(delta: float) -> void:
	door.body.position.y = move_toward(door.body.position.y,5.4,delta*3.)
	if door.body.position.y >= 5.4:
		door.body.hide()
		set_process(false)
