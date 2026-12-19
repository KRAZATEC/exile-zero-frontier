extends Node3D

# This lane uses metres along local -Z. Every interaction anchor shares its frame.
const Batch = preload("res://world/batch.gd")
const ORIGIN := Vector3(23.,0.,-64.)
const YAW := -1.21
const TOP := 3.84
const INK := Color("162739")
const IRON := Color("36485b")
const BONE := Color("e9e1c9")
const FIRE := Color("f36920")
const LIGHT := Color("85fff2")
const HONEY := Color("ffb239")
var work := Batch.new(self,"Range")
var glow := Batch.new(self,"Runway")
var targets: Array[Node3D] = []
var finish := Node3D.new()
var stage := 0
var best: Array[int] = []
var splits: Array[int] = []
var new_best := false
var running := false
var checkpoint_ms := 0
var delta_ms := 0

static func stamp(ms: int) -> String:
	return "%02d:%02d.%02d"%[ms/60000,(ms/1000)%60,(ms%1000)/10]

func checkpoint(elapsed: float) -> void:
	var ms := roundi(elapsed*1000.)
	if stage<=splits.size():
		splits.resize(stage-1)
	splits.append(ms)
	checkpoint_ms = ms
	delta_ms = ms-best[stage-1] if best.size()==5 else 0
	if stage==5:
		new_best = best.is_empty() or ms<best[4]

func rank_name() -> String:
	if splits.size()!=5:
		return ""
	if splits[4]<=14000:
		return "GOLD"
	return "SILVER" if splits[4]<=20000 else "BRONZE"
var signals: Array[StandardMaterial3D] = []

func _ready() -> void:
	transform = Transform3D(Basis(Vector3.UP,YAW),ORIGIN)
	# A recessed approach keeps the chase camera clear at spawn.
	work.box(Vector3(0,-.115,-4),Vector3(6.8,.25,20),IRON,Basis.IDENTITY,true)
	for i in 32:
		var d := i*.5-1.7
		work.box(Vector3(0,.013,-d),Vector3(6.3,.008,.022),INK)
	for side in [-1,1]:
		for part: Vector3 in [Vector3(5.5,.01,17),Vector3(18.5,.54,9),Vector3(27,TOP,8)]:
			var p := Vector3(side*3.24,part.y,-part.x)
			work.box(p+Vector3.UP*.13,Vector3(.35,.26,part.z),INK,Basis.IDENTITY,true)
			work.box(p+Vector3.UP*.27,Vector3(.35,.05,part.z),FIRE)
			work.box(p+Vector3.UP*1.12,Vector3(.14,.12,part.z),BONE,Basis.IDENTITY,true)
			work.box(p+Vector3.UP*.67,Vector3(.06,.74,part.z),IRON,Basis.IDENTITY,true)
			glow.box(p+Vector3.UP*.86-Vector3.RIGHT*side*.04,Vector3(.04,.048,part.z),LIGHT)
			for n in range(ceili(part.z/2.)):
				work.box(p+Vector3(0,.65,part.z*.5-.55-n*2.),Vector3(.22,1.27,.2),INK)
		for d in [2.,9.,13.,21.,26.]:
			var level := TOP if d>23 else (.54 if d>14 else .016)
			var pos := Vector3(side*2.28,level+.009,-d)
			for j in 3:
				work.box(pos+Vector3(0,0,j*.28),Vector3(.51,.01,.14),HONEY,Basis(Vector3.UP,-side*.5))
		for d in [3.,13.,21.,30.]:
			var p := Vector3(side*3.28,TOP if d>23 else 0.,-d)
			work.box(p+Vector3.UP*2.08,Vector3(.22,4.16,.24),INK)
			work.box(p+Vector3.UP*3.75,Vector3(.26,.82,.27),FIRE)
			glow.box(p+Vector3.UP*4.26,Vector3(.24,.2,.24),LIGHT)
			work.box(p+Vector3(-side*.47,3.08,0),Vector3(.78,1.45,.05),FIRE)
			_label("0%d"%(1 if d<10 else (2 if d<20 else (3 if d<27 else 4))),p+Vector3(-side*.47,3.25,.04),.43)
	for h in [0,1]:
		var height := .76 if h==0 else 1.06
		var d: float = 6.+5.*h
		var tag := _anchor("vault",Vector3(0,.01,-d),height)
		var bar := Batch.new(tag,"Baffle")
		bar.box(Vector3.UP*height*.5,Vector3(6.25,height,.36),INK,Basis.IDENTITY,true)
		bar.box(Vector3.UP*(height-.079),Vector3(6.26,.164,.39),FIRE)
		for side in [-1,1]:
			for k in 4:
				var p := Vector3(side*(1.25+.48*k),height*.43,.185)
				bar.box(p,Vector3(.23,height*.59,.03),BONE,Basis(Vector3.BACK,side*.5))
		bar.finish()
		_label("VAULT",Vector3(0,height*.42+.01,-d+.2),.247)
		_signal(Vector3(0,height-.07,-d+.207))
	for i in 3:
		var height := .18*(i+1)
		work.box(Vector3(0,height*.5,-14.4-i*.8),Vector3(6.3,height,.8),IRON,Basis.IDENTITY,true)
		work.box(Vector3(0,height-.03,-14.006-i*.8),Vector3(6.27,.055,.025),HONEY)
	work.box(Vector3(0,.27,-19.7),Vector3(6.3,.54,6.6),IRON,Basis.IDENTITY,true)
	work.box(Vector3(0,2.48,-18.4),Vector3(6.25,1.12,2.25),INK,Basis.IDENTITY,true)
	work.box(Vector3(0,2.04,-18.4),Vector3(6.29,.25,2.27),FIRE)
	for i in range(-7,8):
		work.box(Vector3(.405*i,2.058,-17.253),Vector3(.16,.28,.03),INK,Basis(Vector3.BACK,-.55))
	_label("KEEP LOW",Vector3(0,2.58,-17.26),.36)
	_signal(Vector3(0,2.92,-17.249))
	# Three full-height bays. The centre rail has hand targets at 30 cm intervals.
	work.box(Vector3(0,TOP*.5,-27),Vector3(6.3,TOP,8),IRON,Basis.IDENTITY,true)
	_anchor("ladder",Vector3(0,.54,-23),3.30)
	for side in [-1,1]:
		work.box(Vector3(side*1.96,2.2,-22.975),Vector3(2.24,3.1,.075),INK)
		for n in 10:
			work.box(Vector3(side*1.96,.8+n*.28,-22.9),Vector3(2.05,.08,.12),IRON)
		work.box(Vector3(side*.49,2.57,-22.84),Vector3(.12,4.12,.16),FIRE)
		work.box(Vector3(side*.49,4.51,-22.84),Vector3(.145,.32,.19),BONE)
		glow.box(Vector3(side*.72,2.21,-22.88),Vector3(.05,3.05,.08),LIGHT)
		_label("↑",Vector3(side*1.95,2.45,-22.74),.86)
	for n in range(1,12):
		work.box(Vector3(0,.54+n*.30,-22.82),Vector3(.92,.066,.087),BONE)
	_signal(Vector3(0,TOP+.015,-24.5),true)
	add_child(finish)
	finish.position = Vector3(0,TOP,-28.35)
	var pad := Batch.new(finish,"Receiver")
	pad.ring(Vector3.UP*.012,.0,1.84,INK)
	pad.ring(Vector3.UP*.024,1.19,1.39,HONEY,48,8)
	pad.ring(Vector3.UP*.029,1.48,1.56,BONE)
	pad.box(Vector3(0,.66,-2.4),Vector3(6.27,1.32,.19),INK,Basis.IDENTITY,true)
	pad.box(Vector3(0,1.26,-2.4),Vector3(6.29,.15,.2),FIRE)
	pad.finish()
	_label("S U M M I T    /    0 4",Vector3(0,TOP+.78,-30.6),.38)
	work.finish()
	var lamp := StandardMaterial3D.new()
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	lamp.albedo_color = LIGHT
	glow.finish(lamp,false)

func _anchor(kind: String, foot: Vector3, height: float) -> Node3D:
	var tag := Node3D.new()
	add_child(tag)
	tag.position = foot
	tag.set_meta("traversal",kind)
	tag.set_meta("rise",height)
	targets.append(tag)
	return tag

func _label(title: String, p: Vector3, height: float) -> void:
	var label := Label3D.new()
	label.text = title
	label.position = p
	label.font_size = 90
	label.pixel_size = height/90.
	label.outline_size = 0
	label.modulate = BONE
	add_child(label)

func _signal(p: Vector3, flat := false) -> void:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = HONEY
	var strip := Batch.new(self,"Status")
	strip.box(p,Vector3(1.84,.06,.11 if flat else .025),HONEY)
	strip.finish(material,false)
	signals.append(material)

func advance() -> void:
	if stage<signals.size():
		signals[stage].albedo_color = LIGHT
	stage += 1

func marker() -> Vector3:
	if stage<2:
		return targets[stage].global_position
	if stage==2:
		return to_global(Vector3(0,.54,-19.6))
	if stage==3:
		return targets[2].global_position
	return finish.global_position

func instruction() -> String:
	return ["Vault the first barrier.", "Vault the high barrier.", "Crouch under the shutter.", "Stand and climb the ladder.", "Reach the summit ring.", "Ascent complete."][stage]
