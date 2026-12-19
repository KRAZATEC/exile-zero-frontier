extends Node3D
const Voices = preload("res://dawn/voices.gd")
const Relays = preload("res://dawn/relays.gd")
const Book = preload("res://campaign/ledger.gd")
const Road = preload("res://campaign/road.gd")
const Yard = preload("res://campaign/district.gd")
const Rover = preload("res://campaign/rover.gd")
const Drone = preload("res://campaign/drone.gd")
const ARCHIVES := ["","An axle marked 11, still warm.","A driver punched two tickets for one seat.","The inner cabinet is covered in frost.","A child's kite carries Nima's call sign.","The first reply came from beneath the ice."]
const CACHE := [Vector3.ZERO,Vector3(5,0,-27),Vector3(6,0,-32),Vector3(5,0,-27),Vector3(5,0,-27),Vector3(-5,0,-31)]
const Supper = preload("res://interval/supper.gd")
const Passage = preload("res://lifeline/passages.gd")
var cut_progress := 0.
var shortcuts := preload("res://access/shortcuts.gd").new()
var scan_time := .8
const Vault = preload("res://resonance/vault.gd")
const Quay = preload("res://tideway/quay.gd")
var quay:Quay
const Refuge = preload("res://tideway/refuge.gd")
var refuge:Refuge
const Signals = preload("res://homeward/signals.gd")
const Station = preload("res://homeward/station.gd")
const Gallery = preload("res://breakline/gallery.gd")
var vault
var lift
var book = Book.new()
var store := preload("res://campaign/storage.gd").new()
var ui := preload("res://campaign/interface.gd").new()
var climate := preload("res://campaign/climate.gd").new()
var road:Road
var staged:Road
var wanted := -1
var reused_roads := 0
const GroundBank = preload("res://crosswind/terrain.gd")
func discard_road() -> void:
	wanted = -1
	if staged:
		staged.free()
		staged = null
func anticipate(z:int) -> void:
	if z<0 or z>5 or (road and road.zone==z): return
	if wanted==z and (not staged or staged.seed_id==book.d.seed): return
	discard_road()
	wanted = z
	GroundBank.request(z,book.d.seed)
func stream_road() -> void:
	if not playing(): return
	if wanted<0 and book.d.id==11 and book.d.step<2 and book.d.stage in ["drive","field"]:
		anticipate([2,4][book.d.step])
	if wanted<0 or GroundBank.pending.has(wanted): return
	if not staged:
		staged = Road.new()
		staged.begin_road(wanted,book.d.seed)
	elif not staged.composed:
		staged.stage_cell()
func _exit_tree() -> void:
	discard_road()

var yard:Yard
var car:Rover
var drone:Drone
var host
var menu
var input
var player
var rig
var active := false
var changing := false
var driving := false
var rover_link := false
var sweep := 0.
var mode := "foot"
var safe := Vector3.ZERO
var clock := 0.
var follower
var following := false
var waiting := false
var stuck := 0.
var facing := 0.
var touch_brake := 0.
var arrival_hold := false
var touch_vertical := 0.
var alarm := 0.
var routing := preload("res://production/pathfinder.gd").new()
var watch := preload("res://production/watch.gd").new()
var scan_target := ""
const PerformancePose = preload("res://foothold/performance.gd")
var impressions:Node3D
var motion := PerformancePose.new()
var climbing := 0.
var ascent := preload("res://interaction/traversal.gd").new()
func ladder_action() -> String:
	if not yard or not yard.frost_ladder or mode!="foot" or not action() in ["climb","summit"]: return ""
	return ascent.focus(player,yard.frost_ladder,Vector3.BACK if player.position.y>3.8 else Vector3.FORWARD)
func mount_ladder() -> void:
	if ladder_action()=="" or not ascent.begin(player,yard.frost_ladder,Vector3.BACK if player.position.y>3.8 else Vector3.FORWARD):
		ui.note("Stand upright on the gold circle. Keep the ladder clear.",3.,true)
		return
	motion.reset()
	player.suit.rotation.y = 0.
	ascent.duration = 2.35
	climbing = .001
func ladder_tick(dt:float,cancel:bool) -> void:
	if ascent.tick(player,dt,-1. if ascent.entry>0. else 1.,cancel):
		radio.play_event("step",yard.zone)
	climbing = maxf(.001,ascent.progress) if ascent.active else 0.
	if ascent.active: return
	if ascent.landed and action()=="climb": advance("climb")
	elif ascent.interrupted: ui.note("Climb interrupted. Use the gold circle to retry.",3.,true)
var radio := preload("res://production/radio.gd").new()
var feedback := preload("res://campaign/feedback.gd").new()
var save_error := false
var zone_time := 0.
var last_save := 0.
var pulse := 0.
var busy := false

func playing() -> bool:
	return active and is_instance_valid(road) and not changing and not host.exiting

func panel(title:String,info:String,back:Callable) -> void:
	if car:
		car.freeze = true
		car.paused = true
	feedback.cancel()
	radio.halt()
	ui.display(title,info,back)

func resume() -> void:
	radio.halt()
	if car:
		car.freeze = vault!=null and lift!=null
		car.paused = false
	ui.play()

func save_now() -> void:
	last_save = clock
	if car:
		book.d.stamina = climate.stamina
		book.d.drone = drone.battery
		book.d.charge = car.charge
		book.d.wear = 100.-car.wear
	save_error = not store.write(book)
	if save_error: ui.note("Checkpoint failed. Check storage space.",8.,true)

func destroy_zone() -> void:
	if lift: lift.cancel(self,"district unloaded")
	lift = null
	cut_progress = 0.
	motion.reset()
	impressions = null
	if ascent.active: ascent.abort(player)
	quay = null
	refuge = null
	rover_link = false
	vault = null
	feedback.cancel()
	follower = null
	if road:
		remove_child(road)
		road.queue_free()
	road = null
	yard = null
	car = null
	drone = null

func build_zone() -> void:
	destroy_zone()
	var z:int = book.d.roam if book.d.stage=="roam" else book.zone()
	if book.d.stage=="load": z = 0
	climate.enter(book.d,z)
	if staged and staged.zone==z and staged.seed_id==book.d.seed:
		road = staged
		staged = null
		road.finish_road()
		reused_roads += 1
	else:
		road = Road.new()
		road.build(z,book.d.seed)
	discard_road()
	add_child(road)
	road.frontier.network(book)
	if Passage.active(self): Passage.station(self)
	yard = Yard.new()
	road.add_child(yard)
	yard.position.z = -road.length
	var shared:Sky
	for old in host.world.get_children():
		if old is WorldEnvironment: shared = old.environment.sky
	yard.build(z,book,shared)
	if z>=2 and (book.d.id==18+z or book.done(18+z)): Station.build(self,z)
	helm()
	ui.clear_notes()
	drone = Drone.new()
	drone.pad = yard.position
	drone.battery = book.d.get("drone",100.)
	road.add_child(drone)
	car = Rover.new()
	road.add_child(car)
	car.surface = Road.SURFACE[z]
	car.charge = book.d.charge
	car.wear = 100.-book.d.wear
	manifest()
	zone_time = 0.
	climbing = 0.
	alarm = 0.
	watch.reset()
	routing.cut_mask = -1
	stuck = 0.
	busy = false
	touch_brake = 0.
	arrival_hold = false
	touch_vertical = 0.
	changing = false
	waiting = false
	following = action()=="board"
	spawn_survivor()
	if book.d.stage=="roam" and not Relays.live(book) and book.has("stop"+str(z)):
		lift = preload("res://world/stream/lift.gd").new()
	if book.d.get("mine",false):
		vault = Gallery.new()
		road.add_child(vault)
		vault.setup(self,lift!=null)
	elif book.d.stage=="roam" and book.d.get("interior",false):
		vault = Vault.new()
		road.add_child(vault)
		vault.setup(self,lift!=null)
	if book.d.stage=="roam" and not Relays.live(book):
		if not book.has("archive"+str(z)): yard.sign_at("ARCHIVE   /   0"+str(z),Vector3(-6,2,-15))
		if not book.has("cache"+str(z)): yard.salvage(CACHE[z],Book.DROP[z])
	if z in [1,5]:
		impressions = preload("res://foothold/tracks.gd").new()
		road.add_child(impressions)
		impressions.setup(self)
	if z in [3,5]:
		refuge = Refuge.new()
		road.add_child(refuge)
		refuge.build(self)
	if z==4:
		quay = Quay.new()
		yard.add_child(quay)
		quay.build(self)
	if lift: lift.install(self)
	driving = book.d.stage in ["drive","return"] or Relays.live(book)
	recover(true)
	if quay: quay.restore(self)
	if book.has("5.lift") and z==3: yard.circuit.show()
	if ui.modal.visible: car.freeze = true

func spawn_survivor() -> void:
	if book.d.stage=="field" and book.d.id in Book.RESCUE and not follower:
		var id:int = book.d.id
		var step:Array = Book.PLAN[id][-2]
		follower = yard.person(Vector3(step[2],0,-step[3]+1),{3:"tide",5:"night",8:"haven",10:"ember"}[id])
		if following: follower.position = Vector3(2,0,-6)

func helm() -> void:
	var look = book.d.get("outfit",{})
	var open:bool = yard.zone==0 and look.get("helmet",0)==1
	preload("res://production/outfit.gd").face(player.suit,int(look.get("face",0)) if open else -1,int(look.get("hair",0)))

func manifest() -> void:
	var parts:Array = book.d.modules.duplicate()
	if "Tire sleeves" in parts or book.has("loan"): parts.append("Snow tires")
	var mass := 0.
	if book.d.stage not in ["load","return"]:
		mass = {2:130.,3:6.,14:185.,19:225.}.get(book.d.id,0.)
	car.configure(parts,mass,1 if book.d.stage=="return" and book.d.id in Book.RESCUE else 0)
	car.bed.visible = mass>0.

func recover(rebuilding:=false) -> void:
	motion.reset()
	if ascent.active: ascent.abort(player)
	if not rebuilding: book.d.erase("landing")
	if quay and quay.riding: quay.land(self,quay.origin,false)
	if rover_link: driving = true
	rover_link = false
	sweep = 0.
	watch.reset()
	routing.cut_mask = -1
	drone.dock()
	safe = yard.position
	if book.d.stage=="drive":
		safe = Vector3.ZERO
		if "Winch" in car.gear and zone_time>1.: safe.z = clampf(roundf(car.position.z/64.)*64.,yard.position.z,0.)
	if book.d.stage=="return": safe.z += 1.
	if not rebuilding and driving and book.d.stage in ["drive","return"]:
		safe = road.pads.recovery(self,safe)
	if Relays.live(book):
		Relays.recover(self)
		driving = true
	elif rebuilding or not vault: car.recover(safe,PI if book.d.stage=="return" else 0.)
	car.occupied = driving
	if driving: drive()
	else:
		stand(vault.landing() if vault else safe+Vector3(2.1,.12,.5))
	if following and follower:
		follower.position = Vector3(2,0,-5)
		waiting = false
	climbing = 0.
	alarm = 0.

func stand(at:Vector3) -> void:
	rover_link = false
	mode = "foot"
	car.occupied = false
	car.parking = true
	driving = false
	player.show()
	player.collision_layer = 2
	player.reset_at(at,0.)
	player.anchor = at
	rig.yaw = 0.
	rig.pitch = -.15
	rig.follow(at)
	rig.camera.current = true

func drive() -> void:
	motion.reset()
	mode = "drive"
	driving = true
	car.occupied = true
	car.parking = false
	player.hide()
	player.collision_layer = 0
	host.shot.current = true
	host.shot.fov = 65.
	facing = car.rotation.y
	camera(0.)

func camera(dt:float) -> void:
	if mode=="drive":
		facing = lerp_angle(facing,car.rotation.y,minf(1.,dt*6.))
		var focus := car.position+Vector3.UP*.9
		var distance := 7.+(0. if feedback.reduced else minf(.64,absf(car.speed())*.04))
		var boom := Vector3(0,2.5,distance).rotated(Vector3.UP,facing)
		var probe := PhysicsRayQueryParameters3D.create(focus,focus+boom,1)
		var obstacle := get_world_3d().direct_space_state.intersect_ray(probe)
		if obstacle: boom = boom.normalized()*maxf(1.4,focus.distance_to(obstacle.position)-.42)
		host.shot.position = focus+boom
		host.shot.look_at(car.position+Vector3.UP*.56-car.basis.z*3.2)
	elif mode=="air":
		var offset := Vector3(.6,1.65,3.).rotated(Vector3.UP,rig.yaw)
		var ray := PhysicsRayQueryParameters3D.create(drone.position,drone.position+offset,1)
		var hit := get_world_3d().direct_space_state.intersect_ray(ray)
		if not hit.is_empty(): offset = offset.normalized()*maxf(.24,drone.position.distance_to(hit.position)-.35)
		host.shot.position = drone.position+offset
		host.shot.look_at(drone.position+Vector3.FORWARD.rotated(Vector3.UP,rig.yaw)*1.1)
	else:
		rig.follow(player.position,dt)
		player.suit.fade(rig.extension)

func action() -> String:
	var step:Array = book.current()
	return "" if step.is_empty() else step[0]

func needs_ladder() -> bool:
	return mode=="foot" and not ascent.active and action()=="summit" and player.position.y<3.8

func target() -> Vector3:
	if lift and lift.tracked: return lift.anchor(self)
	return objective()
func objective() -> Vector3:
	if needs_ladder(): return yard.position+Vector3(0,0,-24)
	if ascent.active: return ascent.start if ascent.reverse else ascent.finish
	if driving and road.pads.selected>=0 and book.d.stage in ["drive","return"]:
		return road.pads.points[road.pads.selected]
	if quay and quay.tracking: return quay.mark(self)
	if Passage.active(self): return Passage.dock(self) if driving else Passage.endpoint(self)
	if vault:
		return vault.target()
	if Relays.live(book): return Relays.target(self)
	match book.d.stage:
		"drive":
			if book.d.id==3 and book.d.get("high_route",false) and -car.position.z<road.length-82.:
				var d := minf(road.length-62.,-car.position.z+35.)
				var x := road.ridge(d)
				return Vector3(x,road.height(x,-d),-d)
			return yard.position
		"return": return Vector3(0,0,0) if driving else car.position
		"roam":
			if not book.has("archive"+str(yard.zone)): return yard.position+Vector3(-6,0,-14)
			return car.position if book.has("cache"+str(yard.zone)) else yard.position+CACHE[yard.zone]
		"hub": return Vector3(14,0,-3)
	var step:Array = book.current()
	if step.is_empty() or step[0]=="board" or book.d.stage=="load": return car.position
	return yard.position+Vector3(step[2],step[4] if step.size()>4 else 0.,-step[3])

func goal() -> String:
	if lift and lift.tracked: return "Return to surface lift" if vault else "Take the station lift"
	if needs_ladder(): return "Return to the red ladder"
	if driving and road.pads.selected>=0 and book.d.stage in ["drive","return"]:
		return "Stop inside charge bay %02d"%(road.pads.selected+1)
	if quay and quay.tracking: return "Roof mail   /   Kite %d of 5"%(quay.next_kite(self)+1)
	if Passage.active(self): return "Park at the listening post" if driving else "Use the transmitter by the tower"
	if vault:
		return vault.goal()
	if Relays.live(book): return Relays.task(self)
	match book.d.stage:
		"drive":
			if book.d.id==3 and -car.position.z<road.length-96.:
				return "Follow the left ridge markers" if book.d.get("high_route",false) else "Follow the spillway to Echo"
			return "Park at the orange canopy"
		"return": return "Drive back to Haven" if driving else "Board the rover for Haven"
		"roam":
			if not book.has("archive"+str(yard.zone)): return "Read the archive"
			if not book.has("cache"+str(yard.zone)): return "Recover "+Book.DROP[yard.zone]+" salvage"
			return "District clear   /   Dispatch to return"
		"hub": return "Visit dispatch or open the map"
	var step:Array = book.current()
	return step[1] if not step.is_empty() else "Return to Haven"

func _notification(what:int) -> void:
	if what==NOTIFICATION_APPLICATION_PAUSED and is_inside_tree() and active and road and not ui.modal.visible:
		menu.pause()
	if what==NOTIFICATION_WM_GO_BACK_REQUEST and is_inside_tree() and ui.visible:
		menu.pause()

func _input(event:InputEvent) -> void:
	if shortcuts.listening<0 or not ui.visible or not ui.modal.visible: return
	if not (event is InputEventKey or event is InputEventJoypadButton) or not event.is_pressed() or event.is_echo(): return
	get_viewport().set_input_as_handled()
	if event is InputEventKey: shortcuts.capture(event.physical_keycode,false)
	else: shortcuts.capture(event.button_index,true)

func _unhandled_input(event:InputEvent) -> void:
	if ui.visible and ui.modal.visible and event is InputEventJoypadButton and event.button_index==JOY_BUTTON_B and event.pressed:
		menu.pause()
		get_viewport().set_input_as_handled()
		return
	if not playing() or ui.modal.visible or not event.is_pressed() or event.is_echo(): return
	var key := ""
	if event is InputEventKey:
		key = shortcuts.command(event.physical_keycode,false)
	elif event is InputEventJoypadButton:
		key = shortcuts.command(event.button_index,true)
	if key!="":
		input.pad = event is InputEventJoypadButton
		command(key)
		get_viewport().set_input_as_handled()

func command(token:String) -> void:
	if lift and lift.waiting:
		if token=="Pause": menu.pause()
		return
	if not playing() or busy or ui.modal.visible: return
	if quay and quay.riding and token not in ["Use","Pause","Reset"]: return
	match token:
		"Map": menu.dispatch()
		"Pause": menu.pause()
		"Pack": menu.pack()
		"ATLAS": menu.atlas()
		"Q": flight()
		"F": scan()
		"Reset":
			recover()
			ui.note("Recovered at safe pad   /   Manifest retained")
		"Down":
			if mode=="air": touch_vertical = -.6
			else: input.low = not input.low
		"Jump":
			if mode=="air": touch_vertical = .6
			elif driving: touch_brake = 2.
			else: input.jump_pressed = true
		"Use": input.use_pressed = true

func flight() -> void:
	if ascent.active: return
	if vault:
		ui.note("Enclosed machinery   /   Drone docked")
		return
	if drone.visible:
		drone.returning = true
		ui.caption("[Drone returning]")
		return
	if driving and (absf(car.speed())>.25 or car.linear_velocity.length()>.5 or car.contacts<3 or car.global_basis.y.y<.92):
		ui.note("Stop on level ground before launching.")
		return
	if not driving and (player.velocity.length()>1. or not player.is_on_floor()):
		ui.note("Stop on foot to launch the drone.")
		return
	var origin:Vector3 = car.position+Vector3.UP*1.84 if driving else player.position+Vector3.UP*.9
	var release_axis:Vector3 = Vector3.ZERO if driving else -player.suit.global_basis.z
	if not drone.launch(origin,action() in ["scan","drop"],release_axis):
		ui.note("Find clear air or wait for a recharge.")
		return
	ui.caption("[Drone rotors starting]")
	rover_link = driving
	if rover_link:
		car.parking = true
		car.throttle = 0.
		car.steer_input = 0.
		rig.yaw = facing
		driving = false
	mode = "air"
	host.shot.current = true
	host.shot.fov = 68.
	input.low = false
	ui.note("Move with the stick or WASD. Jump rises, crouch descends.")

func clear_line(a:Vector3,b:Vector3) -> bool:
	return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b,1)).is_empty()

func kit() -> int:
	return int(book.d.get("outfit",{}).get("kit",0))

func scan_range() -> float:
	return (32. if kit()==1 else 24.)*(1.-climate.strength*.2)

func scan() -> void:
	if ascent.active: return
	if vault:
		ui.note(vault.hint(self),6.)
		return
	if drone.visible and not drone.returning and drone.battery>=3.:
		drone.battery -= 3.
		if quay and quay.tracking:
			quay.pulse(self)
			return
		if Relays.pulse(self,drone.position): return
		feedback.burst(drone.position,1)
		pulse = 1.
		host.sound.signal_tone(false)
		ui.caption("[Drone pulse]")
		if action()=="scan" and drone.position.distance_to(target())<scan_range():
			scan_time = .4 if book.d.id==3 and book.has("early.beacon") else (.55 if kit()==2 else .8)
			drone.scan = scan_time
			ui.note("Reading bracelet…",1.)
		else: ui.note("Pulse   /   No unconfirmed bracelet within range.")
	else:
		if drone.visible: return
		if book.d.power<4.:
			ui.note("Recharge beside the rover   /   %d m"%player.position.distance_to(car.position))
			return
		book.d.power -= 4.
		sweep = .88
		if Relays.pulse(self,player.position): return
		var deposit:Vector3 = yard.position+CACHE[yard.zone]
		var distance:float = player.position.distance_to(deposit)
		if book.d.stage=="roam" and not book.has("cache"+str(yard.zone)) and distance<=(40. if "Scanner" in car.gear else 25.): ui.note("Salvage   /   %s   %d m"%[Book.DROP[yard.zone],distance])
		else: ui.note("Pulse   /   "+goal())
		pulse = 1.

func _physics_process(dt:float) -> void:
	if not playing() or ui.modal.visible: return
	if lift and lift.restore_ticks>0: lift.restore_rover(self)
	if lift and lift.waiting:
		lift.run(self,dt)
		return
	if busy and (vault is Gallery or cut_progress>=1.): return
	clock += dt
	zone_time += dt
	if yard.arcade and not vault: yard.arcade.tick(self,dt)
	book.d.timer += dt
	book.d.play_time = book.d.get("play_time",0.)+dt
	Signals.tick(book,dt)
	var stick:Vector2 = input.movement()
	var look:Vector2 = input.consume_look(dt)
	if quay:
		quay.update(self,dt)
		if quay.riding:
			var skip:bool = input.use_pressed
			input.use_pressed = false
			input.jump_pressed = false
			quay.tick(self,dt,look,skip)
			return
	var pedals := 0.
	if input.pad and not Input.get_connected_joypads().is_empty():
		var pad:int = Input.get_connected_joypads()[0]
		pedals = Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_RIGHT)-Input.get_joy_axis(pad,JOY_AXIS_TRIGGER_LEFT)
		if driving and absf(pedals)>.07: stick.y = -pedals
	var key := action()
	var jump:bool = input.jump_pressed
	var use:bool = input.use_pressed
	input.jump_pressed = false
	input.use_pressed = false
	var run:bool = mode=="foot" and input.sprinting() and climate.stamina>0. and stick.length()>.1
	var at:Vector3 = player.position
	if mode=="drive":
		touch_brake = maxf(0.,touch_brake-dt)
		car.parking = Input.is_action_pressed("jump") or jump or touch_brake>0. or input.pad and Input.is_action_pressed("crouch")
		if absf(stick.y)<.08: arrival_hold = false
		if arrival_hold: car.parking = true
		car.throttle = -stick.y
		if Relays.live(book) and Relays.count(book,yard.zone)<4:
			var delta := target()-car.position
			if -car.basis.z.dot(delta)>0. and delta.length()<maxf(4.,car.speed()*car.speed()/(maxf(.25,car.grip)*13.)+3.) and car.speed()>.7:
				car.parking = true
		if book.d.stage=="drive" and car.speed()>0. and car.position.z-yard.position.z<48. and absf(car.position.x)<9. and car.position.z>=yard.position.z-3.:
			var remaining := car.position.z-yard.position.z
			var stop := car.speed()*car.speed()/(maxf(.25,car.grip)*13.)+2.
			if remaining<stop:
				car.parking = true
			if remaining<3.5:
				touch_brake = .35
		car.steer_input = stick.x
		if car.wear<71. and "Repair kit" in car.gear and not book.d.get("patched",false):
			car.wear += 30.
			book.d.patched = true
			ui.note("Repair kit restored 30 condition")
		car.wet = climate.strength>.4 and yard.zone in [2,4]
		if book.d.id==3 and book.d.stage=="drive":
			var d := -car.position.z
			var high := car.position.x< -10. and absf(car.position.x-road.ridge(d))<9.
			car.surface = 0 if high else 1
			car.wet = not high and d>120. and d<road.length-75.
			if d>road.length*.48 and not book.has("echo.route"):
				book.fact("echo.route")
				book.fact("echo.high" if high else "echo.wet")
				if not high: book.fact("early.beacon")
				var contact := "SELA   I see your lights above the tram." if high else "ATLAS   Roof signal acquired from the spillway. Scan lock accelerated."
				ui.note(contact,6.)
				book.d.log.append(contact)
				radio.read(contact)
				save_now()
		at = car.position
		if book.d.stage=="drive" and at.distance_to(yard.position)<9. and absf(car.speed())<.6 and book.arrive():
			car.surface = Road.SURFACE[yard.zone]
			arrival_hold = true
			spawn_survivor()
			safe = yard.position
			save_now()
			ui.note("Canopy checkpoint   /   Leave the rover")
		if book.d.stage=="return" and absf(at.x)<19. and at.z>-(140. if book.done(14) and yard.zone==1 else 8.):
			changing = true
			menu.finish_trip.call_deferred()
			return
		if car.position.y< -12. or car.upside>4.: recover()
		if use:
			var p := car.exit_point(player)
			if p.is_finite(): stand(p)
			else: ui.note("Brake to a full stop on clear ground.")
	else:
		rig.turn(look)
		if drone.visible:
			var up := float(Input.is_action_pressed("jump"))-float(Input.is_action_pressed("crouch") or Input.is_physical_key_pressed(KEY_CTRL))
			if absf(pedals)>.07: up = pedals
			if absf(touch_vertical)>0.:
				up = signf(touch_vertical)
				touch_vertical = move_toward(touch_vertical,0.,dt)
			if drone.tick(dt,rig.direction(stick),up):
				if rover_link:
					rover_link = false
					drive()
					car.parking = true
					arrival_hold = true
					at = car.position
					ui.note("Rover link restored   /   Drone charging")
				else:
					mode = "foot"
					rig.camera.current = true
					ui.note("Drone docked   /   Recharging")
			else:
				at = drone.position
				if drone.scan>0.:
					if key!="scan" or at.distance_to(target())>scan_range() or not clear_line(at,target()+Vector3.UP*.12):
						drone.scan = 0.
						ui.note("Scan interrupted. Rise above the hatch.")
					else:
						drone.scan -= dt
						if drone.scan<=0.: advance("scan")
				if use and key=="drop" and drone.parcel.visible and not drone.returning:
					if at.distance_to(target())<3. and at.y>target().y and drone.velocity.length()<1. and clear_line(at,target()+Vector3.UP*.12):
						drone.parcel.hide()
						advance("drop")
						drone.returning = true
					else: ui.note("Stop within three metres above the hatch.")
		else:
			drone.tick(dt*(2. if "Fast dock" in book.d.modules else 1.),Vector3.ZERO,0.)
			if climbing>0.:
				ladder_tick(dt,use or jump)
			else:
				var can_jump:bool = jump and climate.stamina>=8. and player.is_on_floor()
				if can_jump: climate.stamina -= 8.
				var prior:float = player.velocity.y
				var stepped:bool = player.tick(rig.direction(stick),dt,run,input.low,can_jump,Input.is_action_pressed("walk"))
				if prior< -3. and player.is_on_floor():
					radio.landing(yard.zone,-prior)
					ui.caption("[Heavy landing]" if prior< -6. else "[Boots touch down]")
				elif stepped: radio.play_event("step",yard.zone)
				if impressions and stepped: impressions.steps(player.suit)
				if use and not busy: interact()
				if lift and lift.waiting: return
			at = player.position
	if changing or ui.modal.visible: return
	sweep = maxf(0.,sweep-dt)
	if mode=="foot" and climbing<=0. and player.is_on_floor():
		player.suit.field_pose(dt,busy,sweep,book.d.heat,book.d.o2,climate.strength,0 if vault else yard.zone,feedback.reduced)
	else: player.suit.exhale(false)
	if mode=="air" and not rover_link:
		motion.remote(player.suit,dt,true,drone.returning,drone.scan>0.,feedback.reduced)
	elif mode=="foot" and climbing<=0.:
		if motion.level>0.: motion.remote(player.suit,dt,false,false,false,feedback.reduced)
		elif not busy and sweep<=0.: motion.gesture(player.suit,dt,feedback.reduced)
	if clock-last_save>=120. and not busy and not drone.visible and not following and alarm<.1 and (driving or player.is_on_floor()): save_now()
	var local:Vector3 = at-yard.position
	var dry:bool = vault!=null or driving or rover_link or yard.zone==0 or player.position.distance_to(car.position)<5.
	if refuge and refuge.tick(self,dt): dry = true
	if Station.protected_at(self): dry = true
	if climate.tick(book.d,yard.zone,dt,dry,yard.zone==3 and not dry and absf(local.x)<12. and local.z< -19.,run):
		book.d.hp = 70.
		book.d.dust = 0.
		book.d.heat = 0.
		book.d.o2 = 90.
		book.d.power = maxf(50.,book.d.power)
		recover()
		ui.note("Recovered at shelter   /   Supplies retained",3.,true)
	if not vault and yard.zone==4 and not Relays.live(book) and not driving and not drone.visible and quay.wet(local):
		quay.land(self,quay.last,false)
		at = player.position
		radio.play_event("water",yard.zone)
		ui.caption("[Splash]")
		ui.note("Deep water   /   Returned to the dry stair",3.,true)
	if vault:
		if player.position.y<vault.position.y-1.:
			recover()
			at = player.position
		camera(dt)
		vault.tick(dt,feedback.reduced)
		yard.guide.global_position = target()
		yard.guide.visible = vault.stage<3 or (lift and lift.tracked)
		feedback.mix(dt,car,false,0.,0.)
		present(dt,at)
		return
	if impressions and driving: impressions.tires(car)
	road.pads.tick(self,dt)
	if yard.zone==2: watch.update(dt,self)
	if following and follower: escort(dt)
	yard.update_people(at)
	for suit in yard.residents:
		if suit==follower and not following and suit.visible:
			suit.stride(0.,dt,false,true)
			suit.signal_for_help(clock,at,feedback.reduced)
		if suit!=follower and suit.visible:
			suit.stride(0.,dt,false,true)
			PerformancePose.inhabitant(suit,at,clock,dt,feedback.reduced)
	camera(dt)
	var anchors := [car.position]
	if drone.visible and not rover_link: anchors.append(player.position)
	if following and follower: anchors.append(follower.global_position)
	road.update_cells(at,book.d.stage=="return",dt,car.linear_velocity if driving else Vector3.ZERO,anchors,car.grip)
	yard.weather(book.d.day,climate.strength,at)
	road.land.set_shader_parameter("wet",climate.strength if yard.zone in [0,2,4] else 0.)
	feedback.mix(dt,car,drone.visible,climate.strength,alarm)
	pulse = maxf(0.,pulse-dt)
	yard.guide.global_position = target()
	yard.guide.scale = Vector3.ONE*(1.+pulse*3.)
	present(dt,at)

func present(dt:float,at:Vector3) -> void:
	ui.heading = Book.ZONES[yard.zone].to_upper()+"    /    "+("Relay circuit" if Relays.live(book) else ("Free travel" if book.d.stage=="roam" else Book.NAMES[book.d.id]))
	ui.task = goal()
	var button:String = input.label("use") if not input.touch else "Use"
	ui.stats = climate.warning
	ui.prompt = ""
	var dist := at.distance_to(target())
	if driving:
		ui.prompt = button+"   Leave rover      /      "+("Brake" if input.touch else input.label("jump")+"   Brake")
		ui.stats = ("%d km/h    •    "%(absf(car.speed())*3.6) if ui.text_scale>1.45 else "")+"%d charge     •     %d kg     •     %d%% slip    %s"%[car.charge,car.payload,minf(100.,car.slip*100.),climate.forecast]
		if book.d.stage=="return" and car.position.z<yard.position.z+3.: ui.prompt = "Recover to turn around   /   Dispatch for fast travel"
		if Relays.live(book) and dist<8.:
			ui.prompt = "Brake and leave the rover   /   "+button
	elif drone.visible:
		ui.stats = ("Rover   /   " if rover_link else "")+("Drone   %d%%    /    Reserve   %d%%     /     "%[drone.battery,drone.reserve] if ui.text_scale>1.45 else "")+"%.1f m altitude     /     %.1f m/s"%[at.y,drone.velocity.length()]
		ui.prompt = "Recall" if input.touch else shortcuts.label(2,input.pad)+"   Recall"
		if action()=="scan": ui.prompt = "Pulse to scan   /   Hold a clear view"
		elif action()=="drop" and drone.parcel.visible: ui.prompt = button+"   Drop near hatch     /     "+ui.prompt
		elif Relays.live(book): ui.prompt = "Pulse at the antenna   /   "+ui.prompt
		if drone.returning: ui.prompt = "Returning to dock"
	elif dist<3.2 and book.d.stage!="drive" and book.d.stage!="return":
		ui.prompt = button+"   "+goal()
	if mode=="foot":
		if action() in ["scan","drop"]:
			ui.prompt = "Launch drone   /   Wired link left of canopy"
			if near_wire(): ui.prompt = button+"   Wired link   /   "+goal()
		if action() in ["drop","door"] and book.d.id==3 and not book.has("service") and at.distance_to(yard.position+Vector3(-6,0,-20))<3.: ui.prompt = button+"   Restore service light"
		if alarm>.05: ui.stats = "Inspector   /   %d%% suspicion"%int(alarm*100.)
		if at.distance_to(car.position)<3.6 and book.d.stage!="load" and action()!="board": ui.prompt = button+"   Board rover"
		if book.d.stage=="hub" and at.distance_to(Vector3(-14,0,-3))<3.: ui.prompt = button+"   Workshop"
		if (needs_ladder() or action()=="climb") and dist<3.2: ui.prompt = "Stand on the gold circle"
		if action().begins_with("cut") and dist<3.:
			ui.prompt = button+"   "+goal()+"   /   36 cells   /   "+("Manual" if book.d.power<6. else ("Cradle" if "Cutter cradle" in car.gear else "6 power"))
		if book.done(15) and yard.zone==2 and alarm<=.05 and ui.stats=="":
			ui.stats = "Patrol signal   /   %d m   /   %s"%[player.position.distance_to(yard.bot.global_position),"East" if yard.bot.position.x>0. else "West"]
		var resident := Voices.nearby(self)
		if resident: ui.prompt = button+"   Talk to "+Book.RESCUE[resident]
		if waiting: ui.stats = "Return to your passenger   /   Recover to regroup"
		if stuck>=5.: ui.prompt = button+"   Regroup at landing"
	if Passage.active(self) and mode=="foot" and dist<2.65: ui.prompt = button+"   Send "+Book.RESCUE[book.d.id]+"’s message"
	if book.d.stage=="return" and book.d.id in Book.RESCUE and driving and not Passage.active(self) and not book.has(Passage.key(book.d.id)): ui.prompt = "Dispatch   /   Optional passenger request"
	if driving and road.pads.status!="": ui.prompt = road.pads.status
	if ascent.active: ui.prompt = button+"   Return to starting point"
	elif ladder_action()!="": ui.prompt = button+"   "+ladder_action()
	if busy: ui.prompt = "Checking clearance…" if cut_progress>=1. else "Cutting   /   %d%%   •   Stand still"%int(100.*cut_progress)
	if Station.protected_at(self): ui.prompt = "Rest station   /   Shelter and recharge"
	if book.d.id==19: ui.stats += "    %.1f s"%book.d.timer
	if vault:
		ui.heading = Vault.NAMES[yard.zone].to_upper()+"    /    "+str(vault.stage)+" of 3"
		ui.stats = ""
		ui.prompt = button+"   Console" if dist<=2.65 else "Hint for directions   /   Dispatch to leave"
		if vault.stage==3: ui.prompt = "Dispatch   /   Recordings and return"
		if vault is Gallery: vault.hud(self,button)
	if yard.arcade and yard.arcade.booth(self): ui.prompt = button+"   Copy the platform log"
	if book.d.stage=="hub" and book.done(3) and mode=="foot" and at.distance_to(Vector3(-9,0,1))<3.3: ui.prompt = button+"   Sit with the crew"
	if quay and quay.nearby(self)>=0 and quay.ready_line(self): ui.prompt = button+"   Water bus   /   "+Quay.NAMES[quay.nearby(self)]
	if refuge and refuge.active>=0 and mode=="foot" and dist>3.1:
		ui.prompt = button+"   Read station note"
		ui.stats = "Air bay   /   %d s oxygen"%book.d.o2 if yard.zone==3 else "Sheltered   /   Cold %d%%"%book.d.heat
	if quay and quay.tracking and not drone.returning:
		ui.prompt = "Hover within 4 m   /   Pulse to read" if drone.visible else "Launch drone   /   Dispatch to stop tracking"
	if lift and lift.tracked and not lift.near(self): ui.prompt = "Follow the lift marker"
	if lift and lift.near(self): ui.prompt = button+"   "+("Return to surface" if vault else "Station lift")
	if save_error: ui.stats = "Storage error   /   Progress unsaved"
	ui.refresh(dt,mode,target(),at)

func near_wire() -> bool:
	return player.position.distance_to(yard.position+Vector3(-3,0,-9))<3.

func interact() -> void:
	if lift:
		if lift.waiting: return
		if lift.near(self):
			lift.choose(self)
			return
	if refuge and refuge.index(player.position)>=0 and player.position.distance_to(target())>3.1:
		refuge.read(self)
		return
	if quay and quay.nearby(self)>=0 and quay.ready_line(self):
		quay.choose(self,quay.nearby(self))
		return
	if book.d.stage=="hub" and book.done(3) and player.position.distance_to(Vector3(-9,0,1))<3.3:
		Supper.menu(self)
		return
	if yard.arcade and yard.arcade.booth(self):
		yard.arcade.ticket(self)
		return
	if Passage.active(self) and Passage.available(self,book.d.id):
		Passage.listen(self,book.d.id)
		return
	if vault:
		vault.use(self)
		return
	var p:Vector3 = player.position
	var key := action()
	var dist := p.distance_to(objective())
	if stuck>=5. and follower:
		follower.position = player.position-yard.position+Vector3.RIGHT*1.35
		stuck = 0.
		waiting = false
		return
	var person := Voices.nearby(self)
	if person:
		Voices.talk(self,person,resume)
		return
	if key in ["drop","door"] and book.d.id==3 and not book.has("service") and p.distance_to(yard.position+Vector3(-6,0,-20))<3.:
		book.fact("service")
		if key=="drop":
			book.fact("light.first")
			book.d.log.append("SELA   The rail is lit. I can see a way out.")
		yard.circuit.show()
		save_now()
		ui.note("Safe crossing   /   Take the lit ramp on the left for the platform log")
		return
	if key in ["scan","drop"] and near_wire():
		advance(key)
		return
	if book.d.stage=="hub":
		if p.distance_to(Vector3(-14,0,-3))<3.:
			menu.bench()
			return
		if dist<3.:
			menu.dispatch()
			return
	if Relays.live(book) and dist<3.1:
		Relays.visit(self)
		return
	if book.d.stage=="roam" and dist<3. and not (quay and quay.tracking):
		var token := "archive"+str(yard.zone)
		if book.has(token):
			if book.has("cache"+str(yard.zone)): menu.dispatch()
			else: open_cache(yard)
			return
		if not book.has(token):
			book.fact(token)
			book.give(Book.DROP[yard.zone],1)
			book.give("Alloy",2)
			save_now()
		ui.note(ARCHIVES[yard.zone])
		return
	if key=="board" and dist<3.6:
		if not follower or follower.global_position.distance_to(car.position)>5.:
			ui.note("Wait for your passenger at the rover.")
			return
		advance(key)
		return
	if p.distance_to(car.position)<3.6 and book.d.stage!="load":
		drive()
		return
	if key=="summit" and (ladder_action()!="" or needs_ladder()):
		if dist<3.1 or ladder_action()!="": mount_ladder()
		return
	if dist>3.1 or key=="" or key in ["scan","drop"]: return
	match key:
		"listen","tune","light": Station.interact(self)
		"selector": menu.selector()
		"align": menu.alignment()
		"climb": mount_ladder()
		"cut1","cut2","cut3":
			if dist>3. or not yard.cuts.has(key) or not player.is_on_floor() or busy: return
			if not exposed_cut(key,yard):
				ui.note("Move closer to the marked seam and clear the line of sight.")
				return
			busy = true
			cut(key,yard)
		_: advance(key)

func open_cache(site:Yard) -> void:
	if busy or not site.cache: return
	busy = true
	var revision:int = book.d.revision
	ui.note("Separating salvage   /   Hold position",1.)
	radio.play_event("tools",site.zone)
	ui.caption("[Salvage tools running]")
	for i in (36 if book.d.tool<20. else 30):
		await get_tree().physics_frame
		if not is_instance_valid(site) or site!=yard: return
		if ui.modal.visible or book.d.revision!=revision or player.position.distance_to(objective())>3.:
			busy = false
			ui.note("Salvage cancelled")
			return
	if book.recover_cache(site.zone):
		site.cache.hide()
		feedback.burst(site.cache.global_position+Vector3.UP,3)
		save_now()
		ui.note("Recovered 2 "+Book.DROP[site.zone]+" and 2 alloy. Dispatch returns to Haven.")
	busy = false

func exposed_cut(key:String,site:Yard) -> bool:
	if mode!="foot" or not playing() or action()!=key or not site.cuts.has(key): return false
	var origin:Vector3 = player.global_position+Vector3.UP*1.25
	var end := target()+Vector3(0,1.25,-.8)
	var ray := PhysicsRayQueryParameters3D.create(origin,end,1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	return not hit.is_empty() and hit.collider.get_parent()==site.cuts[key] and origin.distance_to(hit.position)<=3.

func cut(key:String,site:Yard) -> void:
	var at:Vector3 = player.position
	var revision:int = book.d.revision
	var expense := 0. if "Cutter cradle" in book.d.modules else 6.
	var manual:bool = book.d.power<expense
	host.sound.knock()
	ui.caption("[Cutter engaging]")
	ui.note("Cutting fracture   /   Stand still",.8)
	var duration := 60 if manual else (24 if kit()==0 else 30)
	for i in duration:
		cut_progress = float(i)/duration
		await get_tree().physics_frame
		if not is_instance_valid(site) or site!=yard: return
		if ui.modal.visible or player.position.distance_to(at)>.5 or book.d.revision!=revision or action()!=key:
			busy = false
			ui.note("Cut cancelled")
			return
	if not exposed_cut(key,site) or not player.is_on_floor() or (not manual and book.d.power<expense):
		busy = false
		cut_progress = 0.
		ui.note("Cut cancelled. Check reach and power.")
		return
	cut_progress = 1.
	var cell = site.cuts[key]
	site.remove_child(cell)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not is_instance_valid(site) or site!=yard:
		cell.free()
		return
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = BoxShape3D.new()
	query.shape.size = Vector3(.8,1.9,1.8)
	query.transform = Transform3D(Basis.IDENTITY,site.position+Vector3(int(key.right(1))-2,1.1,-37.8))
	query.collision_mask = 1
	var invalid:bool = not playing() or mode!="foot" or ui.modal.visible or action()!=key or book.d.revision!=revision or player.position.distance_to(at)>.5
	if invalid or not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():
		site.add_child(cell)
		ui.note("Clearance obstructed. Retry.")
	else:
		var prior:Dictionary = book.d.duplicate(true)
		if not manual: book.d.power -= expense
		var source := "extracted.%d.%s"%[site.zone,key]
		if not book.has(source):
			book.fact(source)
			book.give("Rock",1)
		var committed:bool = book.commit(key,revision)
		if committed: save_now()
		if not committed or save_error:
			book.d = prior
			site.add_child(cell)
			ui.note("Cut reversed. Check save space and try again.",5.,true)
		else:
			site.cuts.erase(key)
			cell.free()
			routing.cut_mask = -1
			advance_feedback(key,true)
	cut_progress = 0.
	busy = false

func advance(key:String) -> void:
	if book.commit(key,book.d.revision): advance_feedback(key,false)

func advance_feedback(key:String,checkpointed:bool) -> void:
	if mode=="foot" and key in ["east","signal","pump","junction","lift","ferry","radio","summit","lock","light","tune"]:
		motion.use_station(true)
	elif mode=="foot" and key in ["sample","motor","part","bag1","bag2","clock","strip","chalk","listen"]:
		motion.use_station(false)
	if key=="scan": book.fact("%d.%s"%[book.d.id,"aerial" if drone.visible else "wired"])
	var story:String = radio.LINES.get("%d.%s"%[book.d.id,key],"")
	if story!="":
		book.d.log.append(story)
		radio.read(story)
		if book.d.stage!="drive": ui.note(story.replace("\n","      "),5.)
	radio.play_event("tools" if key.begins_with("cut") or key in ["signal","pump","ferry","motor"] else "servo",yard.zone)
	feedback.burst(yard.guide.global_position+Vector3.UP,3 if key.begins_with("cut") else 2)
	host.sound.signal_tone(false)
	ui.caption("[Objective confirmed]")
	if key in ["signal","pump","drain","lift","ferry","summit","junction"]:
		yard.circuit.show()
		if key=="pump" and yard.arcade:
			yard.arcade.draining = true
		elif quay:
			if key=="drain": quay.changing = .01
		else: yard.water.position.y = -.65
	if key=="escort":
		following = true
		ui.note("Jun can sail with you. Take the west ferry to the causeway or walk to the rover." if yard.zone==4 else "Stay within nine metres. Lead your passenger to the rover.",6.)
	elif key=="scan": ui.note("Sela located   /   Deliver warmth or light the service rail first" if yard.zone==2 else "Bracelet confirmed   /   Supply parcel required",6.)
	elif key=="drop":
		if yard.zone==2:
			if not book.has("light.first"): book.fact("warm.first")
			var reply := "SELA   The wrap is here. I can see the rail all the way out." if book.has("light.first") else "SELA   My hands are warm. I can keep pace with you."
			ui.note(reply,5.)
			radio.read(reply)
			book.d.log.append(reply)
		else: ui.note("The family has received the parcel.")
	elif key=="pump": ui.note("Pump online   /   Water falling in three stages.")
	if key=="summit":
		ui.note("IRI   I signed that test. I assumed every district could share one clock.",7.)
		pass
	if key=="board":
		following = false
		follower.set_meta("boarded",true)
		follower.hide()
	if book.d.stage=="return":
		manifest()
		ui.note("Board the rover for Haven   /   Dispatch offers fast travel")
	if not checkpointed: save_now()
	if book.d.stage=="home":
		changing = true
		menu.finish_trip.call_deferred()
	elif book.d.stage=="drive":
		changing = true
		next_leg.call_deferred(road.get_instance_id(),story)

func next_leg(owner:int,story:String) -> void:
	if not road or road.get_instance_id()!=owner or not changing: return
	build_zone()
	if story!="": ui.note(story.replace("\n","      "),6.)

func escort(dt:float) -> void:
	var p:Vector3 = player.position-yard.position
	p.y = 0.
	var previous:Vector3 = follower.position
	var distance:float = p.distance_to(follower.position)
	if distance>9.: waiting = true
	elif distance<3.: waiting = false
	var speed := 0.
	if not waiting and distance>1.55 and not driving:
		var next:Vector3 = routing.next_point(dt,follower.position,p,yard)
		if next.distance_to(follower.position)>.01 and clear_line(follower.global_position+Vector3.UP,yard.position+next+Vector3.UP):
			speed = 6.15 if book.d.id==3 and book.has("warm.first") else 5.45
			var yaw:float = atan2(follower.position.x-next.x,follower.position.z-next.z)
			follower.rotation.y = lerp_angle(follower.rotation.y,yaw,minf(1.,dt*12.))
			follower.position = follower.position.move_toward(next,dt*speed)
			stuck = 0.
		else: stuck += dt
	var measured:float = previous.distance_to(follower.position)/maxf(dt,.0001)
	follower.stride(measured,dt,false,true)
	if waiting: follower.signal_for_help(clock,player.position,feedback.reduced)
