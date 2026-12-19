extends Node3D

const Batch = preload("res://world/batch.gd")
const GREEN := Color("227373")
const BLACK := Color("122839")
const WOOD := Color("bc7348")
const CREAM := Color("e4d9bf")
const LAMP := Color("ffce78")
const SIGNAL := Color("64ffe3")
const LANDINGS := [-6.,-26.,-45.]
const NAMES := ["Causeway","Kitchen row","Clinic"]
const LOG := [
	"JUN   I used to count the windows on this side. One morning they were all open. Everyone had heard the motor.",
	"JUN   The baskets are for bread going out and clean bandages coming back. Sometimes we get the two mixed up.",
	"JUN   I promised the children I’d bring the boat right up to their window. Can you sound the bell?"]
const MESSAGES := [
	"BLUE HEM   The bakery is dry. Take the outside steps. The inside ones belong to the ducks now.",
	"DOUBLE KNOT   We can see the clinic. Does anybody there still have the little folding bed?",
	"RED THREAD   The bed is coming in the next basket. Please send the basket back.",
	"PAPER STAR   We tied the blanket to the blue line. Give it a pull when the boat comes round.",
	"JUN   Five roofs, one address. I’ll put them on the same delivery run."]
var tracking := false
var riding := false
var origin := 0
var destination := 0
var last := 0
var clock := 0.
var duration := 1.
var yaw := 0.
var boat:Node3D
var wake:Node3D
var level := 0
var changing := 0.
var waterline := 0.
var lamp:Node3D
var phase := 0.
func pier(i:int) -> Vector3:
	return Vector3(-8.1,0,LANDINGS[i])
func pos(i:int) -> Vector3:
	return Vector3(-12.55,.94+waterline,LANDINGS[i])
func ready_line(c) -> bool:
	return c.book.has("8.ferry") or c.book.done(8)
func nearby(c) -> int:
	if c.mode!="foot" or riding or c.vault or c.Relays.live(c.book): return -1
	var p:Vector3 = c.player.position-global_position
	for i in 3:
		if p.distance_to(pier(i))<1.92: return i
	return -1
func wet(p:Vector3) -> bool:
	var reach:float = [9.5,10.2,11.][level]
	return absf(p.x)>reach and p.z< -3. and p.z> -55. and p.y<.64+waterline
func set_level(c,n:int) -> void:
	level = n
	waterline = -.19*level
	c.yard.water.position.y = waterline
func build(c) -> void:
	boat = c.yard.art.ferry
	boat.set_meta("scheduled",true)
	set_level(c,2 if c.book.has("7.drain") or c.book.done(7) else 0)
	var b := Batch.new(self,"Canal")
	var lights := Batch.new(self,"Beacon")
	var path := Batch.new(self,"RunningLight")
	lamp = path.body
	lamp.visible = ready_line(c)
	for i in 3:
		var base := pier(i)
		var p := base+Vector3.LEFT*1.34
		b.box(p+Vector3.UP*.04,Vector3(2.28,.13,3.84),WOOD,Basis.IDENTITY,true)
		for j in 11:
			b.box(p+Vector3(0,.112,(j-5)*.34),Vector3(2.26,.026,.307),CREAM if j%5==0 else WOOD)
		for s in [-1.,1.]:
			b.box(p+Vector3(-.92,.8,s*1.79),Vector3(.16,1.69,.16),GREEN)
			path.box(p+Vector3(-.92,1.72,s*1.79),Vector3(.24,.36,.24),SIGNAL)
		b.box(base+Vector3(0,1.03,-1.51),Vector3(.18,2.1,.18),BLACK)
		b.box(base+Vector3(0,2.08,-1.51),Vector3(2.65,.6,.14),GREEN)
		c.yard.sign_at("0"+str(i+1)+"   "+NAMES[i].to_upper(),base+Vector3(0,2.08,-1.42),.005)
		path.ring(base+Vector3.UP*.16,.88,1.03,SIGNAL,40,5)
	for i in 6:
		var z := -10.-9.*i
		var p := Vector3(-19.2,0,z)
		for floor_id in 3:
			var h := 1.65+3.34*floor_id
			var mid := p+Vector3(0,h,0)
			b.box(mid,Vector3(5.8,3.34,8.68),GREEN if i%2 else BLACK)
			b.box(mid+Vector3(3.44,-1.31,0),Vector3(1.37,.17,8.6),CREAM)
			b.box(mid+Vector3(4.06,-.32,0),Vector3(.083,.117,8.52),WOOD)
			for j in 15:
				b.box(mid+Vector3(4.06,-.8,(j-7)*.59),Vector3(.058,.98,.064),GREEN)
			for j in 4:
				var at := mid+Vector3(2.94,.35,(j-1.5)*2.)
				b.box(at,Vector3(.14,1.85,1.72),WOOD)
				if (i+j+floor_id)%3!=1: lights.box(at+Vector3.RIGHT*.08,Vector3(.043,1.58,1.44),LAMP)
				for k in 3:
					b.box(at+Vector3(.135,0,(k-1)*.74),Vector3(.052,1.69,.061),BLACK)
				b.box(at+Vector3(.136,.14,0),Vector3(.051,.064,1.54),BLACK)
			b.box(mid+Vector3(3.25,1.4,0),Vector3(1.86,.092,8.7),WOOD)
		for j in 3:
			var a := p+Vector3(3.98,6.6,j*2.-2.)
			var tip := a+Vector3(11.,-.88,.54)
			b.beam(a,tip,.027,BLACK)
			var basket := a.lerp(tip,.24+.17*j)+Vector3.DOWN*.53
			b.box(basket,Vector3(.64,.35,.49),WOOD)
			for s in [-1.,1.]: b.beam(basket+Vector3.RIGHT*.29*s,basket+Vector3.UP*.56,.032,CREAM)
			b.box(basket+Vector3.UP*.2,Vector3(.51,.08,.44),CREAM)
	b.finish()
	for item in [lights,path]:
		var paint := StandardMaterial3D.new()
		paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		paint.albedo_color = LAMP if item==lights else SIGNAL
		item.finish(paint,false)
	var hull := Batch.new(boat,"Ferry")
	for side in [-1.,1.]:
		for j in 13:
			var p := Vector3(1.82*side,.11,(j-6)*.64)
			hull.box(p,Vector3(.4,.28,.51),GREEN)
			if j%3==0: hull.box(p+Vector3(.12*side,.13,0),Vector3(.35,.81,.31),BLACK)
		hull.box(Vector3(side*1.43,2.4,-2),Vector3(.2,.12,3.2),CREAM)
		for k in 4:
			hull.box(Vector3(1.59*side,2.,-3.38+k*.91),Vector3(.1,.85,.091),CREAM)
		hull.box(Vector3(side*1.52,1.55,1.),Vector3(.11,.1,5.85),CREAM)
	for j in 11:
		hull.box(Vector3(0,.708,.12+j*.389),Vector3(3.52,.02,.36),WOOD)
	hull.box(Vector3(0,3.24,-2.6),Vector3(.9,.57,.64),GREEN)
	hull.box(Vector3(0,3.62,-2.6),Vector3(.28,.23,.28),LAMP)
	hull.finish()
	var foam := Batch.new(boat,"AirRibbon")
	for s in [-1.,1.]:
		for j in 11:
			foam.box(Vector3((2.04+.025*j)*s,-.19,j*.56),Vector3(.042+.013*j,.03,.42),CREAM)
	foam.finish(null,false)
	wake = foam.body
	wake.hide()
	boat.position = pos(0)
func update(c,dt:float) -> void:
	phase += dt
	lamp.visible = ready_line(c)
	if changing>0.:
		changing += dt
		if changing>.76 and level<2:
			set_level(c,level+1)
			changing = .01 if level<2 else 0.
			c.radio.play_event("water",4)
	if riding: return
	var i := nearby(c)
	if i>=0 and c.player.is_on_floor():
		last = i
		if ready_line(c): boat.position = boat.position.move_toward(pos(i),dt*9.)
	boat.position.y = .94+waterline+(.035*sin(phase*1.9) if not c.feedback.reduced else 0.)
func next_kite(c) -> int:
	for i in 5:
		if not c.book.has("kite."+str(i)): return i
	return 5
func mark(c) -> Vector3:
	var i := next_kite(c)
	return global_position+Vector3(-5,9+i%2,-12-8*i)
func toggle(c) -> void:
	if c.book.d.stage!="roam" or c.Relays.live(c.book): return
	tracking = not tracking and next_kite(c)<5
	c.resume()
	if tracking: c.ui.note("Launch the drone. Hover within four metres of each kite and pulse.",6.)
func pulse(c) -> void:
	var i := next_kite(c)
	if i==5 or not tracking: return
	var p := mark(c)
	if c.drone.position.distance_to(p)>4. or c.drone.velocity.length()>2. or not c.clear_line(c.drone.position,p):
		c.ui.note("Slow to a hover within four metres of the marked kite.")
		return
	c.book.fact("kite."+str(i))
	c.book.d.log.append(MESSAGES[i])
	c.host.sound.signal_tone(false)
	c.feedback.burst(p,1)
	c.ui.note(MESSAGES[i],5.)
	c.radio.read(MESSAGES[i])
	if i==4:
		c.book.give("Polymer",2)
		tracking = false
		c.drone.returning = true
	c.save_now()
func restore(c) -> void:
	var i:int = c.book.d.get("landing",-1)
	if i not in [0,1,2] or not ready_line(c) or c.Relays.live(c.book): return
	if c.book.d.stage=="roam" or (c.book.d.id==8 and c.following):
		land(c,i,false)
		if c.following: c.follower.position = pier(i)+Vector3(1.8,0,.5)
func choose(c,i:int) -> void:
	if i<0 or nearby(c)!=i: return
	if not ready_line(c):
		c.ui.note("Ferry offline   /   Restore the motor on Jun’s call.")
		return
	if absf(boat.position.z-LANDINGS[i])>.35:
		c.ui.note("Boat arriving   /   Wait by the ring")
		return
	if c.following and c.player.position.distance_to(c.follower.global_position)>5.:
		c.ui.note("Bring Jun within five metres of the landing.")
		return
	c.panel("Water bus   /   "+NAMES[i],"Jun rides with you." if c.following else "The canal runs beside the causeway. Use during travel to skip the crossing.",c.resume)
	for j in 3:
		if i==j: continue
		if j==1 and not c.book.done(17):
			c.ui.copy("Kitchen row opens after Letters Afloat.",c.ui.MINT)
		else: c.ui.choice("Sail to "+NAMES[j],depart.bind(c,i,j))
	c.ui.choice("Stay ashore",c.resume)
func depart(c,i:int,j:int) -> void:
	if riding or i!=nearby(c) or j not in [0,1,2] or i==j or not ready_line(c) or (j==1 and not c.book.done(17)): return
	if c.following and c.player.position.distance_to(c.follower.global_position)>5.: return
	origin = i
	destination = j
	riding = true
	clock = 0.
	yaw = 0.
	duration = 2.+absf(LANDINGS[i]-LANDINGS[j])*.19
	boat.rotation.y = PI if i>j else 0.
	c.player.collision_layer = 0
	c.player.velocity = Vector3.ZERO
	c.player.suit.release()
	c.player.suit.fade(4.)
	c.host.shot.current = true
	c.host.shot.fov = 61.
	c.yard.guide.hide()
	c.resume()
	c.radio.play_event("water",4)
	c.ui.note(LOG[j],5.)
	c.radio.read(LOG[j])
	tick(c,0.,Vector2.ZERO,false)
func tick(c,dt:float,look:Vector2,skip:bool) -> void:
	clock += dt
	if skip or clock>=duration:
		land(c,destination,true)
		return
	var t := smoothstep(0.,duration,clock)
	var sway := 0. if c.feedback.reduced else sin(phase*2.4)*.036
	boat.position = pos(origin).lerp(pos(destination),t)+Vector3.UP*sway
	wake.visible = not c.feedback.reduced and t>.01 and t<.99
	var direction:float = 1. if origin<destination else -1.
	c.player.position = boat.to_global(Vector3(.59,.73,1.53))
	c.player.suit.rotation.y = boat.rotation.y
	c.player.suit.stride(0.,dt,false,true)
	if c.following:
		c.follower.position = boat.position+boat.basis*Vector3(-.62,.73,1.53)
		c.follower.rotation.y = boat.rotation.y
		c.follower.show()
		c.follower.stride(0.,dt,false,true)
	yaw = clampf(yaw+look.x,-.45,.45)
	var center:Vector3 = boat.global_position
	c.host.shot.position = center+Vector3(1.47,3.87,6.5*direction).rotated(Vector3.UP,yaw*.4)
	c.host.shot.look_at(center+Vector3(0,1.14,-2.6*direction))
	c.yard.weather(c.book.d.day,c.climate.strength,center)
	c.ui.heading = "WATER BUS    /    "+NAMES[origin].to_upper()
	c.ui.task = "Crossing to "+NAMES[destination]+"   •   %d%%"%roundi(t*100.)
	c.ui.stats = "Jun aboard" if c.following else ""
	c.ui.prompt = ("Use" if c.input.touch else c.input.label("use"))+"   Skip crossing"
	c.ui.refresh(dt,"ferry",global_position+pier(destination),center)
func land(c,i:int,complete:bool) -> void:
	riding = false
	wake.hide()
	boat.position = pos(i)
	c.yard.guide.show()
	last = i
	c.stand(global_position+pier(i)+Vector3(.6,.17,0))
	if c.following and (complete or c.follower.global_position.distance_to(c.player.position)<8.):
		c.follower.position = pier(i)+Vector3(1.95,0,.6)
		c.waiting = false
		c.stuck = 0.
	if complete:
		c.book.d.landing = i
		c.radio.play_event("water",4)
		c.ui.note(NAMES[i]+"   /   "+c.goal())
		var key := "sailing."+str(i)
		if not c.book.has(key):
			c.book.fact(key)
			c.book.d.log.append(LOG[i])
		c.save_now()

