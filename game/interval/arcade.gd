extends Node3D

const Batch = preload("res://world/batch.gd")
const INK := Color("212740")
const INDIGO := Color("484776")
const BRASS := Color("cd7647")
const IVORY := Color("ece0c1")
const AMBER := Color("ffbb5c")
const AQUA := Color("64ffe6")
const BOOTH := Vector3(-9,2.2,-25)
var rail:Node3D
var motor:Node3D
var level:Node3D
var elapsed := 0.
var step := 0
var draining := false
func build(yard) -> void:
	var b := Batch.new(self,"WestGallery")
	var glow := Batch.new(self,"RunningLight")
	var lines := Batch.new(self,"Beacon")
	# Landing and paired 26 degree ramps. Ground path stays open to the east.
	b.box(Vector3(-9,2.08,-25),Vector3(3.1,.24,4),INDIGO,Basis.IDENTITY,true)
	for side in [-1.,1.]:
		var mid := Vector3(-9,1.1,-25+side*4.25)
		var slope := Basis(Vector3.RIGHT,side*atan(2.2/4.5))
		var span := Vector2(2.2,4.5).length()
		b.box(mid-slope.y*.11,Vector3(3.1,.22,span),INK,slope,true)
		for n in 14:
			var p := mid+slope.z*((n-6.5)*span/14.)
			b.box(p+slope.y*.004,Vector3(3.04,.026,.32),INDIGO if n%3 else BRASS,slope)
		for edge in [-1.,1.]:
			var q:Vector3 = mid+Vector3.RIGHT*edge*1.5
			b.collider(q+slope.y*.53,Vector3(.1,1.12,span),slope)
			b.box(q+slope.y*1.06,Vector3(.11,.09,span),IVORY,slope)
			glow.box(q+slope.y*.16,Vector3(.14,.058,span),AQUA,slope)
			for j in 6:
				b.box(q+slope.y*.51+slope.z*(j-2.5)*.94,Vector3(.078,1.14,.078),INK,slope)
		var bar := Vector3(-9+side*1.5,2.74,-25)
		b.collider(bar,Vector3(.115,1.08,4.))
		b.box(bar+Vector3.UP*.52,Vector3(.12,.11,4.),IVORY)
		for j in 5: b.box(bar+Vector3.FORWARD*(j-2),Vector3(.09,1.12,.09),BRASS)
		glow.box(bar-Vector3.UP*.38,Vector3(.15,.091,4.),AQUA)
	for i in 7:
		var p := Vector3(-9,.04,-19.-2*i)
		glow.box(p+Vector3(0,0,1.13),Vector3(1.44,.045,.115),AQUA)
	for i in 3:
		var p := Vector3(-10.4,2.2,-23.2-i*1.8)
		b.box(p+Vector3.UP*1.75,Vector3(.19,3.5,.21),IVORY)
		b.beam(p+Vector3.UP*3.1,p+Vector3(3.4,3.51,0),.18,INK)
		lines.box(p+Vector3(1.38,3.1,0),Vector3(2.38,.07,.18),AMBER)
	b.box(Vector3(-9,5.76,-25),Vector3(3.75,.21,4.84),INDIGO)
	b.box(Vector3(-10.19,2.87,-25),Vector3(.54,1.34,1.48),INK,Basis.IDENTITY,true)
	for i in 13:
		lines.box(Vector3(-9.905,3.03,-25.6+i*.1),Vector3(.035,.12+.39*absf(sin(i*1.36)),.035),AMBER)
	yard.sign_at("02   /   UPPER LINE",Vector3(-9,5.23,-22.55),.008)
	yard.sign_at("SERVICE   /   02",Vector3(-9,1.77,-17.9),.006)
	# Indigo shop fronts and amber shutters above the flood line.
	for s in [-1.,1.]:
		for n in 6:
			var p := Vector3(s*13.,0,-10.-9*n)
			var floors := 2+posmod(7*n+int(s),3)
			for j in floors:
				var q := p+Vector3.UP*(7.83+j*3.5)
				b.box(q,Vector3(5.1,3.48,7.51),INDIGO if j%2 else INK)
				b.box(q+Vector3.UP*1.56,Vector3(6.1,.18,7.93),IVORY)
				for k in 3:
					var blind := q+Vector3(-2.59*s,0,(k-1)*2.31)
					b.box(blind,Vector3(.11,2.05,2.1),BRASS)
					for m in 5:
						var at := blind+Vector3(-.076*s,.68-.32*m,0)
						if (n+j+k)%4==0: lines.box(at,Vector3(.09,.18,1.81),AMBER)
						else: b.box(at,Vector3(.09,.18,1.81),INK)
			b.box(p+Vector3.UP*(6.3+3.5*floors),Vector3(5.4,.32,7.98),BRASS)
	for z in [-12.,-34.,-51.]:
		b.beam(Vector3(-11,10,z),Vector3(11,10,z),.36,INDIGO)
		for i in 13:
			var p := Vector3(i*1.45-8.7,9.55,z)
			lines.box(p,Vector3(.87,.08,.1),AMBER)
			b.box(p+Vector3.UP*.24,Vector3(.08,.42,.08),IVORY)
	var pump := Vector3(6.8,0,-46)
	b.box(pump+Vector3.UP*2.5,Vector3(1.3,5,4.3),INK,Basis.IDENTITY,true)
	for i in 3:
		var pipe := pump+Vector3(0,0,(i-1)*1.4)
		b.beam(pipe+Vector3.UP*4.,pipe+Vector3.UP*6.,.6,BRASS)
		b.beam(pipe+Vector3.UP*6.,pipe+Vector3(5,6,0),.63,BRASS)
	for i in 12:
		b.box(pump+Vector3(-.73,.58+i*.31,1.59),Vector3(.22,.061,.44),IVORY)
	var meter := Batch.new(self,"Beacon")
	meter.box(Vector3.ZERO,Vector3(.27,.14,.79),AQUA)
	level = meter.body
	luminous(meter,AQUA)
	var wheel := Batch.new(self,"Rotor")
	motor = wheel.body
	motor.position = pump+Vector3(-.81,2.47,-.33)
	for j in 12:
		var a := Vector3.UP.rotated(Vector3.RIGHT,j*TAU/12.)
		var d := Vector3.UP.rotated(Vector3.RIGHT,(j+1)*TAU/12.)
		wheel.beam(a*1.29,d*1.29,.17,BRASS)
		if j%2==0: wheel.beam(Vector3.ZERO,a*1.28,.12,IVORY)
	wheel.finish()
	b.finish()
	rail = glow.body
	rail.visible = yard.book.has("service") or yard.book.done(3)
	luminous(glow,AQUA)
	luminous(lines,AMBER)
	update_level(yard,3 if yard.book.has("3.pump") or yard.book.done(3) else 0)
func luminous(batch,tint:Color) -> void:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = tint
	batch.finish(mat,false)
func update_level(yard,n:int) -> void:
	step = n
	yard.water.position.y = -.22*n
	level.position = Vector3(5.99,3.99-n*1.1,-44.41)
func tick(c,dt:float) -> void:
	rail.visible = c.book.has("service") or c.book.done(3)
	if not draining: return
	elapsed += dt
	if not c.feedback.reduced: motor.rotation.x += dt*(4.2-.9*step)
	var n := mini(3,int(elapsed/.85))
	if n>step:
		update_level(c.yard,n)
		c.radio.play_event("water",2)
		if n==3:
			draining = false
			c.ui.note("Pump settled   /   Hatch access clear")
func booth(c) -> bool:
	return c.mode=="foot" and c.player.position.distance_to(global_position+BOOTH)<1.95 and c.player.position.y>1.95 and not c.book.has("tram.reply")
func ticket(c) -> void:
	if not booth(c): return
	c.book.fact("tram.reply")
	c.book.give("Wire",1)
	c.book.d.log.append("PLATFORM TWO   The second bell belongs to the passengers. When they answer, release the door.")
	if not c.book.has("service"): c.book.fact("service")
	c.save_now()
	c.ui.note("Platform log copied   /   Wire +1   •   Service line open",5.)

