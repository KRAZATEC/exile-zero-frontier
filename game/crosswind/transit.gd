extends RefCounted
# The road, yard and rover are already owned by one district. Keep them alive
# through the pad check and save. Never move the party on a failed write.
var serial := 0
var trace := []
func record(state:String) -> void:
	trace.append([serial,state,Time.get_ticks_msec()])
	if trace.size()>32: trace.pop_front()
func eligible(c) -> bool:
	return c.playing() and c.book.d.stage=="drive" and c.book.d.id!=19 and c.book.has("stop"+str(c.yard.zone)) and c.book.zone()==c.yard.zone and not c.drone.visible and not c.busy
func cancel(c,token:int) -> void:
	if token!=serial: return
	serial += 1
	record("cancelled")
	c.resume()
func owns(c,token:int,owner:int,rev:int) -> bool:
	return token==serial and eligible(c) and c.road.get_instance_id()==owner and c.book.d.revision==rev and c.ui.modal.visible and c.ui.page=="Transit   /   "+c.Book.ZONES[c.yard.zone]
func failure(c,reason:String) -> void:
	record(reason)
	c.panel("Transit held",reason+"\nYour party is still at the departure point.",c.resume)
	c.ui.choice("Resume here",c.resume)
	c.ui.choice("Retry landing",c.fast_travel)
static func clear_pad(c,where:=Vector3.INF) -> bool:
	var space = c.get_world_3d().direct_space_state
	var pad:Vector3 = c.yard.position if not where.is_finite() else where
	for x in [-.95,.95,2.1]:
		for z in [-1.55,.5,1.55]:
			var origin := pad+Vector3(x,2,z)
			var floor_hit = space.intersect_ray(PhysicsRayQueryParameters3D.create(origin,origin-Vector3.UP*2.25,1))
			if floor_hit.is_empty() or floor_hit.normal.y<.96 or absf(floor_hit.position.y-pad.y)>.12: return false
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	var box := BoxShape3D.new()
	box.size = Vector3(2.45,2.24,4.8)
	query.shape = box
	query.transform = Transform3D(Basis.IDENTITY,pad+Vector3.UP*1.24)
	if not space.intersect_shape(query,1).is_empty(): return false
	var capsule := CapsuleShape3D.new()
	capsule.radius = .45
	capsule.height = 1.9
	query.shape = capsule
	for offset in [Vector3(2.1,1.02,.5),Vector3(2.1,1.02,-.6),Vector3(2.1,1.02,-1.7)]:
		query.transform = Transform3D(Basis.IDENTITY,pad+offset)
		if not space.intersect_shape(query,1).is_empty(): return false
	return true
func travel(c) -> void:
	if not eligible(c): return
	serial += 1
	var token := serial
	var owner:int = c.road.get_instance_id()
	var rev:int = c.book.d.revision
	var deadline := Time.get_ticks_msec()+8000
	var stop:Vector3 = c.yard.position
	record("requested")
	c.panel("Transit   /   "+c.Book.ZONES[c.yard.zone],"Checking the rover pad and the walking route…",cancel.bind(c,token))
	c.ui.choice("Stay here",cancel.bind(c,token))
	var field = c.road.frontier
	var pad_id = field.cell(stop)
	for i in 12:
		await c.get_tree().physics_frame
		if not owns(c,token,owner,rev): return
		if Time.get_ticks_msec()>=deadline:
			failure(c,"The landing check timed out.")
			return
		field.update(stop,1./60.,Vector3.ZERO,[c.car.position,stop])
		if i>=2 and field.cells.has(pad_id) and clear_pad(c):
			record("clear")
			var before:Dictionary = c.book.d.duplicate(true)
			if not c.book.arrive():
				failure(c,"The route changed.")
				return
			c.save_now()
			if c.save_error:
				c.book.d = before
				failure(c,"The checkpoint could not be saved.")
				return
			c.driving = false
			c.car.recover(stop)
			c.car.charge = c.book.d.charge
			c.safe = stop
			c.arrival_hold = false
			c.zone_time = 0.
			c.stand(stop+Vector3(2.1,.12,.5))
			c.spawn_survivor()
			c.resume()
			c.ui.note("Arrived   /   "+c.Book.ZONES[c.yard.zone])
			record("active")
			return
	failure(c,"The walking route or rover pad is blocked.")

