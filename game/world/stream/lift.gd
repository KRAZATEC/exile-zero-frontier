extends RefCounted

const Gallery = preload("res://breakline/gallery.gd")
const Batch = preload("res://world/batch.gd")
const Screen = preload("res://world/stream/shutter.gd")
const PAD := Vector3(4.8,0,1.)
const DECK := Vector3(0,0,13.)
const MINE := Vector3(-3.4,0,7.45)
const LIMIT := 8000
var state := "absent"
var epoch := 0
var journal := []
var started := 0
var elapsed := 0.
var zone_id := 0
var origin := Vector3.ZERO
var revision := 0
var inside := false
var mine := false
var room
var screen
var previous := []
var saved_quay
var saved_refuge
var fog := Color.WHITE
var tracked := false
var waiting := false
var parked := Transform3D.IDENTITY
var restore_ticks := 0
func restore_rover(c) -> void:
	restore_ticks -= 1
	if restore_ticks or not c.vault or not c.book.d.has("lift_park"): return
	var park:Array = c.book.d.lift_park
	var pose := Transform3D(Basis(Vector3.UP,park[3]),Vector3(park[0],park[1],park[2]))
	var space = c.get_world_3d().direct_space_state
	var probe := PhysicsShapeQueryParameters3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.95,1.19,4.02)
	probe.shape = box
	probe.collision_mask = 257
	probe.transform = pose.translated(Vector3.UP*.31)
	if not space.intersect_shape(probe,1).is_empty(): return
	for x in [-.75,.75]:
		for z in [-1.32,1.32]:
			var p:Vector3 = pose*Vector3(x,0.,z)
			var hit:Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(p,p+Vector3.DOWN*1.45,257))
			if hit.is_empty() or hit.normal.y<.88: return
	c.car.global_transform = pose
	c.car.freeze = true

func record(next:String,why:String) -> void:
	state = next
	journal.append([epoch,next,Time.get_ticks_msec()-started,OS.get_static_memory_usage(),why])
	if journal.size()>96: journal.pop_front()

func install(c) -> void:
	zone_id = c.yard.get_instance_id()
	fog = c.yard.env.fog_light_color
	mark(c.yard,PAD,"0%d   /   LIFT"%c.yard.zone,false)
	if c.vault:
		mine = c.vault is Gallery
		if c.book.d.has("lift_park"): restore_ticks = 2
		mark(c.vault,MINE if mine else DECK,"SURFACE",true)
		hide_surface(c,c.vault)
func mark(parent,p:Vector3,label:String,reverse:bool) -> void:
	var base := Node3D.new()
	parent.add_child(base)
	base.position = p
	var b := Batch.new(base,"Portal")
	var metal := Color("183347")
	var light := Color("72ecdf")
	var gold := Color("ffc167")
	b.ring(Vector3.UP*.026,.86,.95,gold,48,4)
	b.ring(Vector3.UP*.028,.97,1.,light,48,4)
	for side in [-1.,1.]:
		var leg := Vector3(1.16*side,1.41,-.86 if not reverse else .86)
		b.box(leg,Vector3(.15,2.82,.18),metal)
		b.box(leg+Vector3.UP*.49,Vector3(.17,1.16,.20),light)
		for i in 4: b.box(leg+Vector3.DOWN*(.56+i*.21),Vector3(.16,.085,.19),gold)
	var top := Vector3(0,2.78,.86 if reverse else -.86)
	b.box(top,Vector3(2.54,.48,.22),metal)
	b.box(top+Vector3.DOWN*.26,Vector3(2.55,.04,.22),gold)
	b.finish()
	var tag := Label3D.new()
	tag.text = label
	tag.position = top+Vector3.BACK*.13
	tag.font_size = 42
	tag.pixel_size = .006
	tag.modulate = light
	base.add_child(tag)

func hide_surface(c,dest) -> void:
	previous.clear()
	c.yard.guide.reparent(dest)
	for item in c.road.get_children():
		if item is Node3D and item!=dest and item.visible:
			previous.append(item)
			item.hide()
	saved_quay = c.quay
	saved_refuge = c.refuge
	c.quay = null
	c.refuge = null
	c.yard.sun.light_energy = 0.
	c.yard.env.ambient_light_energy = .6 if mine else .54
	c.yard.env.fog_density = .015 if mine else .009
	c.yard.env.fog_light_color = Color("374663" if mine else "436987")
	dest.show()
func show_surface(c) -> void:
	c.yard.guide.reparent(c.yard)
	c.yard.guide.show()
	for item in previous:
		if is_instance_valid(item): item.show()
	previous.clear()
	c.quay = saved_quay
	c.refuge = saved_refuge
	c.yard.env.fog_light_color = fog
	c.yard.weather(c.book.d.day,c.climate.strength,c.yard.position+PAD)
	c.vault.free()
	c.vault = null

func anchor(c) -> Vector3:
	if c.vault: return c.vault.global_position+(MINE if c.vault is Gallery else DECK)
	return c.yard.global_position+PAD
func near(c) -> bool:
	return c.mode=="foot" and not c.busy and not c.drone.visible and not c.following and c.player.position.distance_to(anchor(c))<=1.6
func toggle(c) -> void:
	tracked = not tracked
	c.resume()
func choose(c) -> void:
	if waiting or not near(c): return
	if c.vault: begin(c,false)
	elif c.yard.zone==3:
		c.panel("Deepcore lift","Choose a landing. The rover stays on the surface.",c.resume)
		c.ui.choice("Air shaft",begin.bind(c,false))
		c.ui.choice("Breakline gallery",begin.bind(c,true))
		c.ui.choice("Stay here",c.resume)
	else: begin(c,false)
func begin(c,to_mine:bool) -> void:
	if waiting or restore_ticks>0 or c.lift!=self or not c.playing() or not near(c) or not c.player.is_on_floor(): return
	if to_mine and c.yard.zone!=3: return
	if c.ui.modal.visible: c.resume()
	if c.save_error:
		c.save_now()
		if c.save_error: return
	inside = c.vault!=null
	mine = to_mine
	epoch += 1
	started = Time.get_ticks_msec()
	elapsed = 0.
	revision = c.book.d.revision
	origin = c.player.position
	parked = c.car.global_transform
	c.car.freeze = true
	waiting = true
	screen = Screen.new()
	screen.reduced = c.feedback.reduced
	screen.route = c.Book.ZONES[c.yard.zone] if inside else ("Breakline" if mine else c.Vault.NAMES[c.yard.zone])
	screen.phase = "Checking landing"
	c.ui.add_child(screen)
	c.radio.play_event("servo",c.yard.zone)
	record("requested","source pad occupied")

func landing(c) -> Vector3:
	if inside: return c.yard.global_position+PAD
	return room.global_position+(MINE if mine else DECK)

func safe(c,spot:Vector3,dir:Vector3) -> bool:
	var space = c.get_world_3d().direct_space_state
	var query := PhysicsShapeQueryParameters3D.new()
	var body := CapsuleShape3D.new()
	body.height = 1.86
	body.radius = .36
	query.shape = body
	query.collision_mask = 1|4|256
	for i in 4:
		var foot := spot+dir*(i*.34)
		var floor_hit:Dictionary = space.intersect_ray(PhysicsRayQueryParameters3D.create(foot+Vector3.UP*.32,foot-Vector3.UP*.32,1|256))
		if floor_hit.is_empty() or floor_hit.normal.y<.92 or absf(floor_hit.position.y-foot.y)>.13: return false
		query.transform = Transform3D(Basis.IDENTITY,foot+Vector3.UP*1.08)
		if not space.intersect_shape(query,1).is_empty(): return false
	query.transform = Transform3D(Basis.IDENTITY,spot+Vector3.UP*1.08)
	query.motion = dir*1.02
	var fractions:PackedFloat32Array = space.cast_motion(query)
	return fractions.size()==2 and fractions[0]>=.999

func run(c,dt:float) -> void:
	if not waiting: return
	elapsed += dt
	if state=="active":
		screen.amount = maxf(0.,screen.amount-dt*4.)
		screen.queue_redraw()
		if screen.amount<=0.: close(c)
		return
	if c.yard.get_instance_id()!=zone_id or c.book.d.revision!=revision or c.player.position.distance_to(origin)>.1:
		cancel(c,"Source changed")
		return
	if Time.get_ticks_msec()-started>=LIMIT:
		cancel(c,"Landing timed out",true)
		return
	screen.amount = minf(1.,elapsed*4.)
	screen.queue_redraw()
	match state:
		"requested":
			if elapsed<.25: return
			if not inside: room = c.Gallery.new() if mine else c.Vault.new()
			record("loaded","local room kit")
		"loaded":
			if not inside:
				c.road.add_child(room)
				room.hide()
				room.setup(c,true)
				mark(room,MINE if mine else DECK,"SURFACE",true)
			record("staged","collision registered")
		"staged":
			record("collidable","physics boundary")
		"collidable":
			if not safe(c,landing(c),Vector3.FORWARD if not inside else Vector3.LEFT):
				cancel(c,"Landing obstructed",true)
				return
			screen.phase = "Landing clear"
			record("navigable","capsule sweep and floor route")
		"navigable":
			if elapsed<.51: return
			if not safe(c,landing(c),Vector3.FORWARD if not inside else Vector3.LEFT):
				cancel(c,"Route changed",true)
				return
			commit(c)

func commit(c) -> void:
	var old:Dictionary = c.book.d.duplicate(true)
	if inside:
		c.book.d.erase("mine")
		c.book.d.erase("interior")
		c.book.d.erase("lift_park")
	else:
		c.book.d["mine" if mine else "interior"] = true
		var p := parked.origin
		c.book.d.lift_park = [p.x,p.y,p.z,parked.basis.get_euler().y]
	c.save_now()
	if c.save_error:
		c.book.d = old
		cancel(c,"Cannot save landing",true)
		return
	var spot := landing(c)
	if inside:
		show_surface(c)
	else:
		c.vault = room
		hide_surface(c,room)
		room = null
	tracked = false
	c.stand(spot+Vector3.UP*.09)
	c.camera(0.016)
	c.radio.play_event("servo",c.yard.zone)
	c.ui.clear_notes()
	c.ui.caption("[Lift doors opening]")
	c.ui.note("Surface   /   Rover parked" if inside else "Lift   /   Use the gold ring to return",3.)
	record("active","checkpoint verified")

func close(c) -> void:
	if is_instance_valid(screen): screen.queue_free()
	screen = null
	waiting = false
	c.car.freeze = c.ui.modal.visible or c.vault!=null
	c.input.use_pressed = false
	c.input.jump_pressed = false
func cancel(c,reason:String,retry:=false) -> void:
	if not waiting: return
	if state=="active":
		close(c)
		return
	record("draining",reason)
	if is_instance_valid(room): room.free()
	room = null
	close(c)
	record("absent",reason)
	if retry:
		c.panel(reason,"Your starting pad is still available. Clear any obstruction or check save space before retrying.",c.resume)
		c.ui.choice("Retry",begin.bind(c,mine))
		c.ui.choice("Stay here",c.resume)

