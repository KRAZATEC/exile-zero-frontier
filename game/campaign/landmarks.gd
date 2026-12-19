extends RefCounted
const Batch = preload("res://world/batch.gd")
const DARK = Color("142435")
const DECK = Color("677789")
const WHITE = Color("dedbcd")
const GOLD = Color("ffb041")
const LIGHT = Color("50ffef")
const FLARE = Color("ef4c32")
var b
var site
var robot:Node3D
var fins: Array[Node3D] = []
var ferry:Node3D
func build(yard) -> void:
	site = yard
	b = yard.b
	match yard.zone:
		0:
			_hub()
		1:
			_iron()
		2:
			_tram()
		3:
			_mine()
		4:
			_ferry()
		5:
			_wind()
	if yard.zone!=0 and yard.zone!=2: _worker()
func _hub() -> void:
	b.box(Vector3(-9,.55,1),Vector3(4,1.1,2.4),DARK,Basis.IDENTITY,true)
	b.box(Vector3(-9,1.13,1),Vector3(3.82,.12,2.2),DECK)
	for j in 6:
		var p := Vector3(-10.4+j%3*1.4,1.27,.5+floori(j/3.)*1.1)
		b.ring(p,.12,.19,LIGHT if site.book.done([1,2,3,5,7,9][j]) else GOLD,18)
		if site.book.done([1,3,5,8,10,13][j]):
			b.box(p+Vector3.UP*.11,Vector3(.13,.21,.13),WHITE)
			b.ring(p+Vector3(.38,0,0),.03,.187,LIGHT,24)
	if site.book.done(3): site.sign_at("SUPPER",Vector3(-9,2.,1),.008)
	if site.book.done(6): _carriage(Vector3(-19,1,4),GOLD)
	if site.book.done(8):
		var p := Vector3(-8,5,-21)
		b.box(p,Vector3(2,.59,.35),FLARE)
		b.box(p,Vector3(.59,2,.35),FLARE)
	var high:bool = site.book.d.ending=="Ridge"
	if high or site.book.d.ending=="Quay":
		for j in 4:
			var p := Vector3((j-1.5)*9.,8 if high else 0,-33)
			b.box(p+Vector3.UP*1.6,Vector3(8,3.2,5),WHITE,Basis.IDENTITY,true)
			b.box(p+Vector3.UP*2.,Vector3(8.1,.96,5.1),GOLD)
			b.box(p+Vector3.UP*3.4,Vector3(8.4,.3,5.4),FLARE if high else DARK)
			for side in [-1,1]: b.box(p+Vector3(3*side,-4,0),Vector3(.54,8,2.8),DARK)
		site.sign_at("RIDGE     /     WORKSHOP" if high else "QUAY     /     HOMES",Vector3(0,13 if high else 4.3,-30))
func _iron() -> void:
	for i in range(4):
		var p := Vector3((1. if i%2==0 else -1.)*(16.+i),2.,42.+i*63.)
		var rot := Basis.from_euler(Vector3(0,.41*i,1.25))
		b.box(p,Vector3(5,3,10),Color("b54f23"),rot,true)
		b.box(p+rot*Vector3(0,1,-3),Vector3(5.2,3.9,3),GOLD,rot)
		b.box(p+rot*Vector3(0,2,-3),Vector3(5.35,1,3.2),DARK,rot)
		for j in 4:
			for side in [-1,1]:
				var wheel := p+rot*Vector3(side*2.6,-1.6,-3.6+j*2.4)
				b.box(wheel,Vector3(.94,2.23,2.24),DARK,rot)
				b.box(wheel,Vector3(1.,1.28,1.26),DECK,rot)
	for i in 19:
		var p := Vector3(-18,0,12*i)
		b.box(p+Vector3.UP*3.,Vector3(.5,6,.4),DARK)
		b.box(p+Vector3.UP*6,Vector3(2.5,.4,.4),WHITE)
		for s in [-1,1]:
			if i<18: b.beam(p+Vector3(s,6,0),p+Vector3(s,6,12),.075,DARK)
func _carriage(p:Vector3,paint:Color) -> void:
	b.box(p+Vector3.UP*1.1,Vector3(3.5,2.4,12),paint,Basis.IDENTITY,true)
	b.box(p+Vector3.UP*1.5,Vector3(3.55,1.,12.1),DARK)
	b.box(p+Vector3.UP*2.4,Vector3(3.81,.21,12.2),WHITE)
	b.box(p+Vector3.UP*.25,Vector3(3.52,.3,12.1),WHITE)
	for s in [-1.,1.]:
		b.box(p+Vector3(s,.43,6.13),Vector3(.4,.24,.13),LIGHT)
		for j in 9:
			b.box(p+Vector3(s*1.78,1.,5.6-j*1.4),Vector3(.19,2.4,.16),WHITE)
			b.box(p+Vector3(s*1.8,1.86,5.1-j*1.4),Vector3(.14,.31,.86),GOLD)
func _tram() -> void:
	_carriage(Vector3(8.6,4.8,-18),FLARE)
	_carriage(Vector3(8.6,4.8,-31),FLARE)
	for i in 7:
		b.box(Vector3(9.8,2.,-i*8),Vector3(.57,4,1.14),DARK,Basis.IDENTITY,true)
		b.box(Vector3(8.9,4.,-i*8),Vector3(5,.65,8),DECK)
	for i in 2:
		b.box(Vector3(7.3+i*2.4,4.5,-20),Vector3(.19,.2,50),WHITE)
	for i in 5:
		var p := Vector3(-9.5,5.95 if i in [2,3] else .1,-6-i*7)
		b.box(p+Vector3.UP*2.,Vector3(.25,4,.29),DARK)
		b.beam(p+Vector3.UP*4.,p+Vector3(2,4.2,0),.21,WHITE)
		b.box(p+Vector3(1.93,3.48,0),Vector3(1.47,1.45,.25),GOLD)
		b.box(p+Vector3(1.93,3.48,.13),Vector3(1.34,1.33,.13),DARK)
		b.beam(p+Vector3(1.93,3.48,.25),p+Vector3(1.93,4.,.25),.05,WHITE)
		b.beam(p+Vector3(1.93,3.48,.25),p+Vector3(1.56,3.25,.25),.05,WHITE)
	for s in [-1.,1.]:
		b.box(Vector3(5+s*1.32,1.4,-47),Vector3(.58,2.8,.58),FLARE)
		b.beam(Vector3(5+s*1.32,2.8,-47),Vector3(5+s*1.32,2.8,-56),.54,FLARE)
		b.box(Vector3(5+s*1.32,1.8,-47),Vector3(.64,.3,.64),WHITE)
	site.console(Vector3(5,0,-47),GOLD)
func _mine() -> void:
	for s in [-1.,1.]:
		b.box(Vector3(3.9+s*.84,.071,-29),Vector3(.12,.08,56),WHITE)
		b.box(Vector3(s*8.45,4.8,-30),Vector3(.81,.85,56),FLARE)
		for j in 10:
			var p := Vector3(8.5*s,0,-6*j-4)
			b.box(p+Vector3.UP*3.35,Vector3(.51,6.7,.65),DARK,Basis.IDENTITY,true)
			b.beam(p+Vector3.UP*4,p+Vector3(-s*3,7,0),.53,DECK)
			b.box(p+Vector3.UP*2.14,Vector3(.6,.58,.77),GOLD)
			for k in 5:
				var h := .31+absf(sin(k+j*3.))*.7
				b.box(p+Vector3(-s*.66,h*.5,k*.34),Vector3(.36,h,.3),LIGHT if k==3 else DECK,Basis(Vector3.BACK,.42*s))
	for i in 42: b.box(Vector3(3.9,.051,-i*1.31),Vector3(2.1,.044,.34),DARK)
	site.sign_at("O₂    /    AIR BAY",Vector3(-5,3,-13))
func _ferry() -> void:
	ferry = Node3D.new()
	site.add_child(ferry)
	var hull := Batch.new(ferry,"Ferry")
	hull.box(Vector3.ZERO,Vector3(4,.6,9),DARK)
	hull.box(Vector3.UP*.5,Vector3(3.8,.4,8.5),WHITE)
	hull.box(Vector3(0,1.7,-2),Vector3(3,2.2,3),GOLD)
	hull.box(Vector3(0,2.1,-2),Vector3(3.2,.72,3.1),DARK)
	hull.box(Vector3(0,2.9,-2),Vector3(3.6,.24,3.6),WHITE)
	for s in [-1.,1.]:
		hull.box(Vector3(1.63*s,1.1,1),Vector3(.11,1,5.7),FLARE)
	hull.finish()
	for j in 5:
		var p := Vector3(-9,5+j%2,-12-j*8)
		b.beam(p,p+Vector3(19,1,0),.04,DARK)
		var kite := p+Vector3(4,4,0)
		b.beam(p,kite,.025,WHITE)
		b.box(kite,Vector3(1.78,1.78,.09),FLARE if j%2 else GOLD,Basis(Vector3.BACK,.785))
		b.beam(kite,kite+Vector3(2,1,.2),.09,WHITE)
		for k in 7: b.box(p+Vector3(1+k*2.6,k*.14-.24,0),Vector3(.5,.48,.45),GOLD if k%2 else WHITE)
	site.person(Vector3(-.76,1.56,-16.42),"haven")
	site.person(Vector3(.76,1.56,-16.42),"ember")
func _wind() -> void:
	for j in 6:
		var p := Vector3((-1. if j%2==0 else 1.)*20,0,54*j+28)
		var top := p+Vector3.UP*28
		b.beam(p,top,1.35,WHITE)
		b.box(p+Vector3.UP*4,Vector3(1.41,2,1.41),FLARE)
		var shaft := Node3D.new()
		site.add_child(shaft)
		shaft.position = top+Vector3.BACK*1.3
		var fan := Batch.new(shaft,"WindRotor")
		for k in 3:
			var axes := Basis(Vector3.BACK,k*TAU/3.)
			fan.box(axes.y*7.,Vector3(1.,14.,.29),WHITE,axes)
			fan.box(axes.y*13.,Vector3(1.05,1.3,.33),FLARE,axes)
		fan.finish()
		fins.append(shaft)
		shaft.rotation.z = j
func _worker() -> void:
	robot = Node3D.new()
	site.add_child(robot)
	var bot := Batch.new(robot,"Patroller")
	bot.box(Vector3.ZERO,Vector3(2,1.22,1.75),GOLD)
	bot.box(Vector3.UP*.66,Vector3(1.4,.43,1.41),WHITE)
	bot.box(Vector3(0,0,.9),Vector3(1.53,.54,.14),DARK)
	bot.box(Vector3(.22,.04,1),Vector3(.57,.22,.04),LIGHT)
	for s in [-1.,1.]:
		bot.box(Vector3(s*1.1,-.43,0),Vector3(.61,1.,2.),DARK)
		for k in 3: bot.box(Vector3(s*1.12,-.5,k*.6-.6),Vector3(.7,.49,.39),DECK)
	bot.finish()
	if site.zone==4: robot.scale = Vector3.ONE*.52
	elif site.zone==5: robot.scale = Vector3.ONE*1.58
func tick(clock:float) -> void:
	for axis in fins: axis.rotation.z = clock*.46+axis.position.z
	if ferry and not ferry.has_meta("scheduled"): ferry.position = Vector3(-12.55,.94,-26.)
	if robot:
		match site.zone:
			1: robot.position = Vector3(12.*sin(clock*.26),1.,-36)
			3: robot.position = Vector3(3.9,1.,-18.+sin(clock*.28)*13.)
			4: robot.position = Vector3(6.*sin(clock*.7),5.+cos(clock*.2),-25.+cos(clock*.7)*8.)
			5: robot.position = Vector3(6.*sin(clock*.22),1.6,-18)
		robot.rotation.y = sin(clock*.49)
