extends Node3D

# Service access on the north wing. Both ladders use the same local anchor frame.
const Batch = preload("res://world/batch.gd")
const IRON := Color("203448")
const STEEL := Color("4a6171")
const WHITE := Color("ede7d3")
const AMBER := Color("ff812a")
const GOLD := Color("ffc45c")
const HEIGHT := 4.8
const OFFSET := -7.65
const WIDTH := 2.12
const RAIL := 8.05
var tags: Array[Node3D] = []
var structure := Batch.new(self,"Skywalk")
var lights := Batch.new(self,"EdgeLights")

func _tag(kind: String,foot: Vector3,angle: float,height: float) -> void:
	var node := Node3D.new()
	add_child(node)
	node.position = foot
	node.rotation.y = angle
	node.set_meta("traversal",kind)
	node.set_meta("rise",height)
	node.set_meta("radius",WIDTH-.39)
	tags.append(node)

func _title(line: String,at: Vector3,scale_m: float,angle := 0.) -> void:
	var label := Label3D.new()
	label.text = line
	label.font_size = 96
	label.pixel_size = scale_m/96.
	label.outline_size = 3
	label.modulate = WHITE
	label.transform = Transform3D(Basis(Vector3.UP,angle),at)
	add_child(label)

func _ready() -> void:
	position.x = OFFSET
	_tag("vault",Vector3(0,0,RAIL),0.,.94)
	structure.box(Vector3(0,.47,RAIL),Vector3(4.24,.94,.36),IRON,Basis.IDENTITY,true)
	structure.box(Vector3(0,.863,RAIL),Vector3(4.25,.16,.39),AMBER)
	_title("VAULT",Vector3(0,.413,RAIL+.192),.31)
	for sign_side: int in [-1,1]:
		for i in 3:
			structure.box(Vector3((.92+.414*i)*sign_side,.405,RAIL+.186),Vector3(.174,.5,.035),WHITE,Basis(Vector3.BACK,sign_side*.5))
		var x := WIDTH*sign_side
		structure.box(Vector3(x,.59,5.0),Vector3(.18,1.18,6.43),STEEL,Basis.IDENTITY,true)
		structure.box(Vector3(x,1.18,5.0),Vector3(.23,.105,6.52),AMBER)
		for j in 5:
			structure.box(Vector3(x,.66,2.14+j*1.45),Vector3(.27,1.32,.25),IRON)
		structure.box(Vector3(x,HEIGHT+.54,0),Vector3(.12,1.08,3.25),STEEL,Basis.IDENTITY,true)
		structure.box(Vector3(x,HEIGHT+1.1,0),Vector3(.21,.085,3.24),AMBER)
		structure.box(Vector3(x,HEIGHT+1.74,0),Vector3(.19,3.48,.2),IRON)
		lights.box(Vector3(x,HEIGHT+3.66,0),Vector3(.21,.46,.21),GOLD)
		for i in 15:
			var p := Vector3(sign_side*1.25,.014,3.+i*1.36)
			structure.box(p,Vector3(.12,.015,.85),GOLD)
		for i in 5:
			var p := Vector3(sign_side*.235,.018,9.36+i*.59)
			structure.box(p,Vector3(.63,.024,.14),WHITE,Basis(Vector3.UP,-sign_side*.61))
	structure.box(Vector3(0,HEIGHT-.097,0),Vector3(4.36,.194,3.6),IRON,Basis.IDENTITY,true)
	structure.box(Vector3(0,HEIGHT+3.01,0),Vector3(4.63,.92,.26),IRON)
	structure.box(Vector3(0,HEIGHT+3.52,0),Vector3(4.63,.095,.26),AMBER)
	_title("R E L A Y    0 7    ↑",Vector3(0,HEIGHT+3.0,.148),.368)
	_title("H A V E N    ↑",Vector3(0,HEIGHT+3.0,-.148),.368,PI)
	for side: int in [1,-1]:
		var angle := 0. if side==1 else PI
		_tag("ladder",Vector3(0,0,side*1.8),angle,HEIGHT)
		var frame := Transform3D(Basis(Vector3.UP,angle),Vector3(0,0,side*1.8))
		structure.box(frame*Vector3(0,2.3,-.36),Vector3(4.24,4.6,.72),IRON,frame.basis,true)
		for k: int in [-1,1]:
			structure.box(frame*Vector3(k*.49,2.79,.16),Vector3(.117,5.58,.14),AMBER)
			structure.box(frame*Vector3(k*.49,5.42,.16),Vector3(.135,.33,.163),WHITE)
			lights.box(frame*Vector3(k*.68,2.37,.02),Vector3(.06,4.48,.056),GOLD)
			for j in 13:
				structure.box(frame*Vector3(k*1.46,.24+j*.337,.04),Vector3(1.03,.054,.093),STEEL)
		for i in range(1,17):
			structure.box(frame*Vector3(0,.30*i,.18),Vector3(.92,.066,.087),WHITE)
		for i in range(1,5):
			structure.box(frame*Vector3(i*.34-1.,HEIGHT+.012,-.32),Vector3(.16,.014,.28),GOLD)
	var post := Vector3(4.55,0,17.4)
	structure.box(post+Vector3.UP*1.66,Vector3(.16,3.32,.16),IRON,Basis.IDENTITY,true)
	structure.box(post+Vector3.UP*2.6,Vector3(4.37,1.18,.18),IRON)
	structure.box(post+Vector3.UP*3.24,Vector3(4.37,.12,.18),AMBER)
	_title("↖    RELAY  07",post+Vector3(0,2.8,.102),.45)
	_title("M A I N T E N A N C E",post+Vector3(0,2.32,.102),.225)
	structure.finish()
	var material := StandardMaterial3D.new()
	material.albedo_color = GOLD
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lights.finish(material,false)

func guidance(p: Vector3) -> int:
	var pos := to_local(p)
	# Passing the fork to the north still offers the original path.
	if pos.z>35. or pos.z< -19. or absf(pos.x)>12. or (pos.z< -3. and absf(pos.x)>8.):
		return -1
	if pos.z>RAIL:
		return 0
	if pos.y>HEIGHT-.28:
		return 2 if pos.z>-.25 else 3
	return 1 if pos.z>0. else 4

func target(index: int) -> Vector3:
	match index:
		0: return tags[0].global_position
		1: return tags[1].global_position
		2: return to_global(Vector3(0,HEIGHT,-.86))
		3: return tags[2].global_position+Vector3.UP*HEIGHT
		_: return to_global(Vector3(7.65,0.,-33.84))
