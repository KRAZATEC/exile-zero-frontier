extends RefCounted
const Batch = preload("res://world/batch.gd")
const Transit = preload("res://crosswind/transit.gd")
const DARK = Color("182b3f")
const METAL = Color("b6c9cc")
const AMBER = Color("ffb44e")
const MINT = Color("5ffff1")
const STOPS = [[],[60,168],[64,208,352,496,640,736],[52],[68,134],[76,208,328]]
const TAPES = [
	[],
	["DRIVER   A little grit on the plug is enough. Keep the cap on when you leave.","DRIVER   We called this the orchard. Every mast bore a different kind of light."],
	["CONDUCTOR   Last tram for Echo. Leave your seat folded for the next shift.","CONDUCTOR   Six people on the high line. I counted their shadows on the spillway.","CONDUCTOR   The children call out their names in the tunnel and wait for two replies.","CONDUCTOR   One day someone will have to go round and wind every clock by hand.","CONDUCTOR   A lady came on with a jar of rain. Said the clinic needed a sample of the sky.","CONDUCTOR   End of the line. If you find a blue scarf, hang it on the bell rope."],
	["MINER   When the lift goes quiet you can still hear the motors in your teeth."],
	["NURSE   We keep a kettle here for the late boat. Don't forget to fill it again.","NURSE   I can see the lights at the clinic. For a moment they looked like a street."],
	["LOOKOUT   The wind turns the snow inside out. Keep the posts to your right.","LOOKOUT   Two sets of prints this morning. One human, one from a loose flag.","LOOKOUT   I hung the spare gloves in the charging box. Take them if you need them."]]
var points:Array[Vector3] = []
var lights:Array[Node3D] = []
var vanes:Array[Node3D] = []
var zone := 0
var docked := -1
var selected := -1
var dwell := 0.
var status := ""
func key(i:int) -> String:
	return "pullout.%d.%d"%[zone,i]
func build(road) -> void:
	zone = road.zone
	if not zone: return
	var b := Batch.new(road,"Laybys")
	var glow := Batch.new(road,"Beacon")
	var lamp := StandardMaterial3D.new()
	lamp.vertex_color_use_as_albedo = true
	lamp.vertex_color_is_srgb = true
	lamp.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in STOPS[zone].size():
		var p := Vector3(11.,0,-STOPS[zone][i])
		points.append(p)
		b.box(p+Vector3.UP*.012,Vector3(6.35,.018,8.8),DARK)
		glow.ring(p+Vector3.UP*.046,2.92,3.07,MINT,48,4)
		for side in [-1,1]:
			b.box(p+Vector3(3.36,2,side*3.25),Vector3(.48,4,.52),METAL,Basis.IDENTITY,true)
			glow.box(p+Vector3(3.08,2,side*3.25),Vector3(.085,2.76,.12),MINT)
			for j in 6:
				glow.box(p+Vector3(-3.45-.7*j,.038,side*(4.2+.77*j)),Vector3(.35,.026,.58),AMBER,Basis(Vector3.UP,-side*.69))
			var label := Label3D.new()
			label.text = "CHARGE   /   %02d"%(i+1)
			label.pixel_size = .0054
			label.font_size = 54
			label.modulate = MINT
			label.rotation.y = 0. if side>0 else PI
			label.position = p+Vector3(0,4.61,side*3.92)
			road.add_child(label)
		b.box(p+Vector3(0,4.68,0),Vector3(7.1,.82,7.75),DARK,Basis.IDENTITY,true)
		for j in 8:
			b.box(p+Vector3(-3.04+j*.87,5.14,0),Vector3(.79,.11,7.45),Color("365579"))
		glow.box(p+Vector3(0,4.24,0),Vector3(4.6,.05,.23),MINT)
		b.box(p+Vector3(3.3,5.8,0),Vector3(.17,3.7,.17),METAL)
		var fan := Batch.new(road,"Rotor")
		fan.body.position = p+Vector3(3.3,7.55,.27)
		for n in 3:
			var axis := Basis(Vector3.BACK,n*TAU/3.)
			fan.box(axis*Vector3.UP*.91,Vector3(.24,1.82,.09),AMBER,axis)
			fan.box(axis*Vector3.UP*1.76,Vector3(.24,.22,.1),METAL,axis)
		fan.finish(null,false)
		vanes.append(fan.body)
		var lit := Batch.new(road,"RunningLight")
		lit.ring(p+Vector3.UP*.055,2.55,2.8,AMBER,48)
		lit.finish(lamp,false)
		lit.body.hide()
		lights.append(lit.body)
	b.finish()
	glow.finish(lamp,false)
func nearest(at:Vector3) -> int:
	var closest := -1
	var dist := INF
	for i in points.size():
		var n := at.distance_squared_to(points[i])
		if n<dist:
			dist = n
			closest = i
	return closest
func recovery(c,origin:Vector3) -> Vector3:
	var best := origin
	for i in points.size():
		if not c.book.has(key(i)): continue
		if c.car.position.distance_to(best)>c.car.position.distance_to(points[i]) and Transit.clear_pad(c,points[i]):
			best = points[i]
	return best
func tick(c,dt:float) -> void:
	status = ""
	if points.is_empty(): return
	if c.book.d.stage not in ["drive","return"]: selected = -1
	if not c.feedback.reduced:
		for vane in vanes: vane.rotate_z(dt*(.86+c.climate.strength*1.75))
	var i := nearest(c.car.position)
	var distance:float = c.car.position.distance_to(points[i])
	if distance>3.15 or not c.driving or c.car.linear_velocity.length()>.5 or c.car.contacts<3 or c.car.global_basis.y.y<.93:
		dwell = 0.
		if docked>=0: lights[docked].hide()
		docked = -1
		if c.driving:
			if distance<24.: status = "Charge bay %02d   /   Stop inside the ring"%[i+1]
			elif c.car.charge<10.: status = "Low charge   /   Bay %02d   •   %d m   /   Dispatch for bearings"%[i+1,ceili(distance)]
		return
	dwell += dt
	status = "Connecting   /   Hold still"
	if dwell<.65: return
	var capacity := 140. if "Battery" in c.book.d.modules else 100.
	c.car.charge = capacity
	status = "Connected   /   Full charge   •   Drive out to release"
	if selected==i: selected = -1
	if docked==i: return
	docked = i
	lights[i].show()
	var first:bool = not c.book.has(key(i))
	if first:
		c.book.fact(key(i))
		c.book.d.log.append(TAPES[zone][i])
	c.save_now()
	if c.save_error: return
	c.host.sound.signal_tone(true)
	if first:
		c.ui.note(TAPES[zone][i],6.)
		c.radio.read(TAPES[zone][i])
	else: c.ui.note("Bay %02d   /   Charge restored"%[i+1])
func navigate(c,i:int) -> void:
	if c.road.pads!=self or i< -1 or i>=points.size() or c.book.d.stage not in ["drive","return"]: return
	selected = i
	c.resume()
func guide(c) -> void:
	var i := nearest(c.car.position)
	if i<0: return
	var delta:Vector3 = points[i]-c.car.position
	var side := "east" if delta.x>0. else "west"
	var heading := "north" if delta.z<0. else "south"
	c.panel("Charging network","Nearest bay %02d    /    %d m %s   •   %d m %s\nStop on the lit ring to refill. Registered bays can be used for recovery on the main drive."%[i+1,roundi(absf(delta.x)),side,roundi(absf(delta.z)),heading],c.dispatch)
	c.ui.choice("Resume",c.resume)
	if selected>=0: c.ui.choice("Clear charging marker",navigate.bind(c,-1))
	for n in points.size():
		var label := "Bay %02d   /   %d m"%[n+1,roundi(c.car.position.distance_to(points[n]))]
		if c.book.d.stage in ["drive","return"]:
			c.ui.choice(label+("    •    Registered" if c.book.has(key(n)) else "    •    Unvisited"),navigate.bind(c,n))
		if c.book.has(key(n)): c.ui.choice("Replay   /   "+label,c.radio.read.bind(TAPES[zone][n]))
	c.ui.choice("Dispatch",c.dispatch)

