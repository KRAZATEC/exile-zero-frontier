extends Node3D
const Seam = preload("res://breakline/seam.gd")
const Room = preload("res://breakline/room.gd")
const LOCKER = Vector3(0,0,-4)
const COST = 3
var seam := Seam.new()
var blocks := {}
var stage := 0
var passage := -1
var job := -1
var timeout_ms := 4000
var tracked
var lamp:SpotLight3D
var portable_paint := ShaderMaterial.new()
var paint := ShaderMaterial.new()
static func enter(c) -> void:
	if c.book.d.stage!="hub" or not c.book.has("stop3"): return
	c.book.d.erase("survey")
	c.book.d.erase("interior")
	c.book.d.stage = "roam"
	c.book.d.roam = 3
	c.book.d.mine = true
	c.build_zone()
	c.save_now()
	c.resume()
	c.ui.note(c.vault.hint(c) if c.vault.stage>=2 else "Olan   /   Start at the twin lines. Cut low, then upper.",5.)
func setup(c,staged:=false) -> void:
	tracked = c.player
	position = c.yard.position+Vector3.UP*44.
	if not staged:
		c.yard.guide.reparent(self)
		for node in c.road.get_children():
			if node is Node3D and node!=self: node.hide()
		c.yard.sun.light_energy = 0.
		c.yard.env.ambient_light_energy = .6
		c.yard.env.fog_density = .015
		c.yard.env.fog_light_color = Color("374663")
	lamp = Room.build(self)
	paint.shader = preload("res://breakline/schist.gdshader")
	portable_paint.shader = preload("res://breakline/portable.gdshader")
	if c.book.d.has("seam"): seam.restore(c.book.d.seam)
	seam.compact_geometry = c.book.d.get("compact_rock",OS.has_feature("mobile"))
	seam.generate(true)
	swap(seam)
	refresh(c)
func refresh(c) -> void:
	passage = seam.opening()
	stage = 3 if c.book.has("breakline") else (2 if passage>=0 else (1 if seam.revision else 0))
func landing() -> Vector3:
	return global_position+Vector3(.25,.12,7.45)
func target() -> Vector3:
	if passage<0: return global_position+Vector3(.25,.08,5.32)
	if local().z>4.8: return global_position+Vector3(passage*.5-5.75,.08,4)
	return global_position+LOCKER
func local() -> Vector3:
	return tracked.global_position-global_position
func goal() -> String:
	if stage==3: return "Log recovered   /   Dispatch to return"
	if stage==2: return "Read the frost cabinet"
	return "Open a passage through the seam"
func hint(_c) -> String:
	if stage==3: return "Dispatch to replay Olan’s log or take the lift to Haven."
	if stage==2: return "Cross the seam. Use the blue cabinet at the far end."
	return "Stand on the twin lines. Use two low and two upper cuts in one column. Step closer between cuts."
func hud(c,button:String) -> void:
	c.ui.heading = "DEEPCORE    /    BREAKLINE"
	c.ui.stats = "%d power    /    %d cuts"%[c.book.d.power,seam.revision]
	c.ui.prompt = button+"   Preview cut   /   Hint for directions"
	if stage==2: c.ui.prompt = "Follow the marker through the opening"
	if stage==3: c.ui.prompt = "Dispatch   /   Shift book and return"
	if local().distance_to(LOCKER)<2.65: c.ui.prompt = button+"   Frost cabinet"
	if c.busy: c.ui.prompt = "Checking rock and clearance…"
func tick(_dt:float,_reduced:bool) -> void:
	lamp.position = local()+Vector3.UP*1.65
	lamp.rotation.y = tracked.rotation.y
	Room.contact(self,tracked.global_position)
func desk(c) -> void:
	c.panel("Breakline   /   Shift book",goal()+"\n"+hint(c),c.resume)
	c.ui.choice("Resume",c.resume)
	if not c.busy:
		c.ui.choice("Rock detail   /   "+("Portable" if seam.compact_geometry else "Sculpted"),confirm_detail.bind(c))
	if stage==3: c.ui.choice("Replay   /   Olan’s shift",recording.bind(c))
	c.ui.choice("Return to Haven",c.abandon)
func confirm_detail(c) -> void:
	if not owns(c) or c.busy: return
	var label := "Sculpted" if seam.compact_geometry else "Portable"
	c.panel("Switch to "+label+" rock?","Portable mode uses flat faces and box collisions. Sculpted mode follows rough rock edges. Changing detail returns you to the lift. Cuts, ore and shift pay stay with this profile.",desk.bind(c))
	c.ui.choice("Switch and return to lift",switch_detail.bind(c,not seam.compact_geometry))
	c.ui.choice("Keep current detail",desk.bind(c))
func switch_detail(c,compact:bool) -> void:
	if not owns(c) or c.busy or compact==seam.compact_geometry: return
	var old:Dictionary = c.book.d.duplicate(true)
	c.book.d.compact_rock = compact
	c.save_now()
	if c.save_error:
		c.book.d = old
		c.resume()
		c.ui.note("Detail unchanged. Check save space.",5.,true)
		return
	c.build_zone()
	c.resume()
func recording(c) -> void:
	c.panel("Olan   /   Last shift","I left my cup on the hot plate. By the time I heard the second bell, there was ice inside it.\n\nI counted eleven seconds between bells. I wrote it down on the door in chalk, in case the clocks were wrong again.",c.resume)
	c.ui.choice("Close the cabinet",c.resume)
	c.ui.choice("Return to Haven",c.abandon)
func owns(c) -> bool:
	return is_inside_tree() and c.vault==self and c.book.d.get("mine",false) and c.playing()
func preview(row:int) -> Dictionary:
	var at := local()
	var p := seam.face(at,row)
	if p.x<2 or p.x>21 or at.y>.35: return {}
	var origin := at+Vector3.UP*1.2
	var endpoint := Seam.center(p)
	if origin.distance_to(endpoint)>3.: return {}
	var ray := PhysicsRayQueryParameters3D.create(origin+global_position,endpoint+global_position,1)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty() or hit.collider not in blocks.values() or hit.position.distance_to(endpoint+global_position)>.49: return {}
	var draft := Seam.new()
	draft.voids = seam.voids.duplicate()
	draft.revision = seam.revision
	draft.epoch = get_instance_id()
	draft.compact_geometry = seam.compact_geometry
	var n := draft.dig(p)
	if n==0: return {}
	var gain := 0
	for i in Seam.VEINS.size():
		if p_in_ore(i,draft) and not p_in_ore(i,seam): gain += 1
	return {"field":draft,"n":n,"gain":gain,"point":p}
func p_in_ore(i:int,field:Seam) -> bool:
	return not field.solid(Seam.VEINS[i])
func use(c) -> void:
	if not owns(c) or c.busy or not tracked.is_on_floor(): return
	if local().distance_to(LOCKER)<2.65:
		if passage<0: c.ui.note("Open a full passage to connect the cabinet."); return
		if stage!=3:
			var old:Dictionary = c.book.d.duplicate(true)
			c.book.fact("breakline")
			c.book.give("Alloy",2)
			c.save_now()
			if c.save_error:
				c.book.d = old
				c.ui.note("Could not save. The cabinet is still sealed.")
				return
			refresh(c)
			c.ui.note("Shift pay   /   2 alloy")
		recording(c)
		return
	var rows := {}
	for row in [1,3,5]:
		var result := preview(row)
		if not result.is_empty(): rows[row] = result
	if rows.is_empty():
		c.ui.note("Face the seam within 3 m. Step sideways for a fresh column." if passage<0 else hint(c),5.)
		return
	c.panel("Fracture survey   /   %.2f m"%local().x,"Each cut costs 3 power. You have %d.\nCut low and upper twice each in the same column for a passage."%c.book.d.power,c.resume)
	if c.book.d.power>=COST:
		var diagram := preload("res://breakline/survey.gd").new()
		c.ui.sheet.add_child(diagram)
		for row in rows:
			var r:Dictionary = rows[row]
			var option:Button = c.ui.choice("%s    /    %d cells    •    %d ore"%[{1:"Low",3:"Upper",5:"Crown"}[row],r.n,r.gain],start.bind(c,row,seam.revision,r.point))
			option.focus_entered.connect(show_preview.bind(diagram,r))
			if option.has_focus(): show_preview(diagram,r)
	else:
		c.ui.choice("Recharge at the lift",recharge.bind(c))
	c.ui.choice("Cancel",c.resume)
func show_preview(diagram,r:Dictionary) -> void:
	diagram.configure(seam,r.field,r.point)
func recharge(c) -> void:
	c.recover()
	c.book.d.power = 100.
	c.save_now()
	c.resume()
func start(c,row:int,rev:int,p:Vector3i) -> void:
	if c.vault!=self or c.busy: return
	c.resume()
	if not owns(c) or rev!=seam.revision or c.book.d.power<COST or not tracked.is_on_floor(): return
	var offer := preview(row)
	if offer.is_empty() or offer.point!=p: return
	var draft:Seam = offer.field
	c.busy = true
	c.ui.prompt = "Checking rock and clearance…"
	c.host.sound.knock()
	var origin := local()
	var version:int = c.book.d.revision
	var deadline := Time.get_ticks_msec()+timeout_ms
	job = WorkerThreadPool.add_task(draft.generate)
	while not WorkerThreadPool.is_task_completed(job):
		await get_tree().physics_frame
		if not is_inside_tree(): return
	drain()
	if not owns(c): return
	if local().distance_to(origin)>.05 or version!=c.book.d.revision or draft.epoch!=get_instance_id() or rev!=seam.revision or Time.get_ticks_msec()>deadline or c.ui.modal.visible:
		c.busy = false
		c.ui.note("Cut cancelled. Original seam retained.")
		return
	swap(draft)
	await get_tree().physics_frame
	await get_tree().physics_frame
	if not owns(c): return
	var open := draft.opening()
	var ok:bool = not c.ui.modal.visible and Time.get_ticks_msec()<=deadline and rev==seam.revision and c.book.d.power>=COST
	ok = ok and version==c.book.d.revision and local().distance_to(origin)<=.05
	ok = ok and clear(local()+Vector3.UP*.95,Vector3(.54,1.72,.54))
	ok = ok and clear(Seam.center(p),Vector3.ONE*.29) and clear(Vector3(8,1,4),Vector3(1,1.9,4))
	if open>=0: ok = ok and clear(Vector3(open*.5-5.75,1,4),Vector3(.78,1.88,2.3))
	if ok:
		var old:Dictionary = c.book.d.duplicate(true)
		c.book.d.power -= COST
		c.book.d.seam = draft.pack()
		if offer.gain: c.book.give("Ore",offer.gain)
		c.save_now()
		if c.save_error:
			c.book.d = old
			ok = false
	if ok:
		for key in draft.surfaces: seam.surfaces[key] = draft.surfaces[key]
		draft.surfaces = seam.surfaces
		seam = draft
		refresh(c)
		c.radio.play_event("tools",3)
		c.ui.caption("[Rock breaks away]")
		c.feedback.burst(global_position+Seam.center(p),3)
		c.host.sound.knock()
		c.ui.note("%d cells cleared   /   +%d ore   /   −3 power"%[offer.n,offer.gain])
	else:
		swap(seam)
		await get_tree().physics_frame
		if not owns(c): return
		c.ui.note("Cut reversed. Check clearance and save space.")
	c.busy = false
func clear(at:Vector3,size:Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.collision_mask = 1
	var box := BoxShape3D.new()
	box.size = size
	query.shape = box
	query.transform = Transform3D(Basis.IDENTITY,global_position+at)
	return get_world_3d().direct_space_state.intersect_shape(query,1).is_empty()
func drain() -> void:
	if job>=0:
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
func _exit_tree() -> void: drain()
func swap(field:Seam) -> void:
	for key in field.surfaces:
		if blocks.has(key):
			blocks[key].free()
			blocks.erase(key)
		var a:Array = field.surfaces[key]
		if a[0].is_empty(): continue
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = a[0]
		arrays[Mesh.ARRAY_COLOR] = a[1]
		arrays[Mesh.ARRAY_NORMAL] = a[2]
		var mesh := ArrayMesh.new()
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var body := StaticBody3D.new()
		var visual := MeshInstance3D.new()
		visual.mesh = mesh
		if field.compact_geometry:
			visual.material_override = portable_paint
		else: visual.material_override = paint
		body.add_child(visual)
		if field.compact_geometry:
			for bounds:AABB in a[3]:
				var collider := CollisionShape3D.new()
				var shape := BoxShape3D.new()
				shape.size = bounds.size
				collider.position = bounds.get_center()
				collider.shape = shape
				body.add_child(collider)
		else:
			var collider := CollisionShape3D.new()
			var shape := ConcavePolygonShape3D.new()
			shape.set_faces(a[0])
			collider.shape = shape
			body.add_child(collider)
		add_child(body)
		blocks[key] = body

