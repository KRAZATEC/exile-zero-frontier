extends Node3D
const Batch = preload("res://world/batch.gd")
const SHELL := Color("e0e6dd")
const SLATE := Color("203c54")
const RED := Color("ed513b")
const GOLD := Color("ffba50")
const AIR := Color("7bffed")
const NOTES := {
	3:["OLAN   They drew a palm at each air line. Put yours over the chalk. The pipe should be cold.",
	"OLAN   We counted five breaths between the lift and this valve. Somebody has scratched a sixth mark into the brass.",
	"OLAN   The glass on this side is wet. Inside the cabinet the frost has grown into little trees. The cold came down the cable."],
	5:["NIMA   A boot print by the radiator. The first traveller up here took off just one boot, in case the radio went.",
	"NIMA   There are eleven knots on each line. In a whiteout you follow them with a mitten.",
	"NIMA   The middle shelter has two doors. The eastern one was a promise to the road crew. They meant to come back in spring.",
	"NIMA   At the fourth stove, turn down the receiver. The wind in the pipes sounds exactly like a voice.",
	"NIMA   Look for the short flags. The tall ones bend under the ice until you cannot see which way they point.",
	"NIMA   Someone brought a cup all the way up here and left it full of snow. I know that chipped blue rim.",
	"NIMA   From here the road disappears. Leave the last lamp on until the driver answers."]}
var spots:Array[Vector3] = []
var zone := 0
var active := -1
var fixtures:Array[Node3D] = []
func build(c) -> void:
	zone = c.yard.zone
	if zone==5:
		for n in 5: spots.append(Vector3(-11.8,0,-55.-n*81.))
		spots.append(c.yard.position+Vector3(-8,0,-9))
		spots.append(c.yard.position+Vector3(7,0,-43))
	else:
		for z in [-19.,-32.,-48.]: spots.append(c.yard.position+Vector3(-5.9,0,z))
	var b := Batch.new(self,"Refuges")
	var rim := Batch.new(self,"Beacon")
	var tint := GOLD if zone==5 else AIR
	for i in spots.size():
		var p := spots[i]
		var dir := signf(p.x)
		var back := p+Vector3.RIGHT*dir*1.84
		if zone==5:
			b.box(back+Vector3.UP*1.42,Vector3(.27,2.84,4.93),SLATE,Basis.IDENTITY,true)
			b.box(p+Vector3.UP*2.97,Vector3(4.95,.26,5.54),RED,Basis.IDENTITY,true)
			b.box(p+Vector3.UP*3.16,Vector3(4.87,.14,5.51),SHELL)
			for s in [-1.,1.]:
				b.box(back+Vector3(-dir*.62,1.32,s*2.22),Vector3(1.46,2.64,.19),SHELL,Basis.IDENTITY,i<5)
				b.box(p+Vector3(-dir*1.84,1.39,s*2.21),Vector3(.14,2.78,.14),SLATE)
				rim.box(p+Vector3(-dir*1.84,2.55,s*2.21),Vector3(.18,.32,.18),tint)
			b.box(back+Vector3.UP*4.72,Vector3(.08,5.9,.08),RED)
			for j in 11:
				b.box(back+Vector3(-dir*.18,4.+j*.28,0),Vector3(.42,.105,.135),SHELL)
			b.box(back+Vector3(-dir*.82,7.12,0),Vector3(1.68,.75,.05),RED)
			for j in range(-3,4):
				b.box(back+Vector3(-dir*.18,1.37,j*.42),Vector3(.23,1.77,.32),RED)
				for k in 4: rim.box(back+Vector3(-dir*.31,.8+k*.34,j*.42),Vector3(.07,.094,.24),tint)
		else:
			b.box(back+Vector3.UP*1.43,Vector3(.59,2.86,2.44),SLATE)
			for s in [-1.,1.]:
				b.box(back+Vector3(.39,1.4,s*.91),Vector3(.41,2.41,.51),RED)
				b.beam(back+Vector3(.35,2.51,s*.91),back+Vector3(.35,3.22,0),.18,SHELL)
			b.beam(back+Vector3(.35,3.2,0),back+Vector3(.35,4.85,0),.23,AIR)
			b.box(back+Vector3(.36,1.32,0),Vector3(.25,.9,1.06),SHELL)
			for j in 5:
				rim.box(back+Vector3(.515,1.06+j*.134,0),Vector3(.064,.063,.71),tint)
			for j in 5:
				b.box(back+Vector3(.34,2.11+.047*sin(j),.091*(j-2)),Vector3(.025,.22,.064),SHELL)
			b.box(back+Vector3(.34,1.93,0),Vector3(.028,.21,.33),SHELL)
		var tag := Label3D.new()
		tag.text = ("HEAT" if zone==5 else "AIR")+"   /   0"+str(i+1)
		tag.position = p+Vector3(0,2.47,0)
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.visibility_range_end = 28.
		tag.pixel_size = .008
		tag.font_size = 38
		add_child(tag)
		rim.ring(p+Vector3.UP*.07,1.61,1.71,tint,36,5)
		var mark := Batch.new(self,"RunningLight")
		mark.ring(p+Vector3.UP*.078,1.38,1.46,SHELL,36)
		mark.finish()
		fixtures.append(mark.body)
		mark.body.visible = c.book.has(key(i))
	b.finish()
	var paint := StandardMaterial3D.new()
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	paint.albedo_color = tint
	rim.finish(paint,false)
func key(i:int) -> String: return "refuge.%d.%d"%[zone,i]
func index(at:Vector3) -> int:
	for i in spots.size():
		if at.distance_squared_to(spots[i])<3.1: return i
	return -1
func tick(c,dt:float) -> bool:
	var prev := active
	active = index(c.player.position) if c.mode=="foot" else -1
	if active<0: return false
	if zone==3: c.book.d.o2 = minf(120.,c.book.d.o2+dt*14.)
	else: c.book.d.heat = maxf(0.,c.book.d.heat-dt*11.)
	if prev!=active: c.ui.note("Breathing air   /   Oxygen restoring" if zone==3 else "Out of the wind   /   Warming suit",2.)
	return true
func read(c) -> void:
	var i := index(c.player.position)
	if i<0 or c.mode!="foot": return
	var msg:String = NOTES[zone][i]
	if not c.book.has(key(i)):
		c.book.fact(key(i))
		fixtures[i].show()
		c.book.d.log.append(msg)
		if count(c)==spots.size():
			c.book.give("Aerogel" if zone==5 else "Ore",2)
		c.save_now()
	c.panel(("Air bay" if zone==3 else "Wind shelter")+"   /   0"+str(i+1),msg,c.resume)
	c.ui.copy("Notes found   %d of %d"%[count(c),spots.size()],c.ui.MINT)
	c.ui.choice("Resume",c.resume)
	c.ui.choice("Find next note",pin.bind(c))
	c.radio.read(msg)
func count(c) -> int:
	var n := 0
	for i in spots.size():
		if c.book.has(key(i)): n += 1
	return n
func pin(c) -> void:
	c.resume()
	var distance := INF
	var closest := -1
	for i in spots.size():
		if c.book.has(key(i)): continue
		var d:float = spots[i].distance_to(c.player.position)
		if d<distance:
			closest = i
			distance = d
	if closest<0:
		c.ui.note("Notes complete   /   "+("Aerogel" if zone==5 else "Ore")+" × 2 collected")
	else:
		var d:Vector3 = spots[closest]-c.player.position
		var bearing := posmod(roundi(rad_to_deg(atan2(d.x,-d.z))),360)
		c.ui.note("Station 0%d    /    %d m    /    Bearing %03d°"%[closest+1,ceili(distance),bearing],8.)

