extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var session := Session.new()
var c
var errors := 0
var movie := false
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label," ",c.player.position)
	if not ok: errors += 1
func ticks(n:=12) -> void:
	for i in n: await physics_frame
func snap(label:String) -> void:
	if not movie: return
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var file := ProjectSettings.globalize_path("res://../evidence/foothold/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://foothold_capture" if movie else "user://foothold_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.book.d.id = 9
	c.book.d.stage = "field"
	c.book.d.step = 1
	c.book.fact("9.lock")
	c.build_zone()
	c.resume()
	var tag = c.yard.frost_ladder
	var suit = c.player.suit
	c.stand(tag.to_global(Vector3(-.128,.04,1.681)))
	await ticks(12)
	check(c.ladder_action()=="Climb ladder","bottom focus")
	var obstruction := StaticBody3D.new()
	var col := CollisionShape3D.new()
	col.shape = BoxShape3D.new()
	col.shape.size = Vector3(2,.2,2)
	obstruction.add_child(col)
	tag.add_child(obstruction)
	obstruction.position = Vector3(0,2.4,.7)
	await ticks(4)
	c.interact()
	check(not c.ascent.active and c.action()=="climb","blocked ascent refused")
	obstruction.queue_free()
	await ticks(4)
	c.interact()
	await ticks(40)
	check(c.ascent.active and c.player.position.y>.3,"mounted")
	var height:float = c.player.position.y
	c.pause()
	await ticks(4)
	check(c.player.position.y==height,"pause freezes motion")
	c.resume()
	c.flight()
	check(not c.drone.visible,"drone excluded")
	c.input.use_pressed = true
	await ticks(50)
	check(c.player.position.y<.05 and c.action()=="climb" and not c.ascent.active,"cancel returns without credit")
	c.interact()
	var fingers := 0
	var feet := 0
	var palm := 0.
	var sole := 0.
	var captured := false
	for frame in 166:
		await physics_frame
		if not c.ascent.active: break
		if c.ascent.progress>.42 and not captured:
			captured = true
			c.ui.clear_notes()
			await snap("climb")
		for i in 2:
			if suit.gripping[i]:
				fingers += 1
				palm = maxf(palm,suit.hands[i].global_position.distance_to(suit.grip_goals[i]))
			if suit.rung_foot[i]>=1 and suit.rung_foot[i]<=13:
				feet += 1
				var boot:Vector3 = tag.to_local(suit.boots[i].to_global(Vector3(0,-.1275,-.13)))
				sole = maxf(sole,boot.distance_to(Vector3((i*2.-1.)*.155,suit.rung_foot[i]*.30+.033,.18)))
	print("CONTACT peaks m ",palm," ",sole," samples ",fingers," ",feet)
	check(fingers>40 and palm<.02 and feet>40 and sole<.03,"rung contact")
	await ticks(10)
	check(c.action()=="summit" and c.player.position.y>3.95 and c.store.newest().has("9.climb"),"upper landing and disk checkpoint")
	check(c.ladder_action()=="Descend","descent offered")
	var rev:int = c.book.d.revision
	c.interact()
	await ticks(158)
	check(c.player.position.y<.1 and c.book.d.revision==rev and c.action()=="summit","descent keeps progress")
	c.interact()
	await ticks(42)
	c.recover()
	await ticks(8)
	check(not c.ascent.active and not suit.gripping.has(true),"recovery releases contacts")
	check(c.target().is_equal_approx(c.yard.position+Vector3(0,0,-24)) and not c.ui.prompt.contains("ladder"),"recovery guides back without distant prompt")
	c.stand(c.yard.position+Vector3(4,.06,-12))
	await ticks(20)
	c.interact()
	check(c.action()=="summit" and not c.ascent.active,"distant use cannot bypass climb")
	c.flight()
	await ticks(28)
	check(c.drone.visible and c.motion.tablet.visible and c.motion.level>.99,"drone slate deployed")
	if c.drone.visible:
		check(c.drone.global_position.distance_to(suit.head.global_position)>.96,"launch clears helmet")
		for i in 2:
			var grip:Vector3 = c.motion.tablet.to_global(Vector3((i*2.-1.)*.19,0,.06))
			check(grip.distance_to(suit.hands[i].global_position)<.02,"slate hand "+str(i))
		if movie: await portrait(suit,"slate")
	c.flight()
	await ticks(45)
	check(not c.drone.visible and not c.motion.tablet.visible,"normal recall stows tablet")
	c.recover()
	check(not c.motion.tablet.visible,"controller stows on recall")
	c.stand(Vector3(7,.05,-147))
	await ticks(14)
	Input.action_press("forward")
	await ticks(72)
	Input.action_release("forward")
	await ticks(10)
	check(c.impressions.pools[0].visible_instance_count>4,"walking contacts leave impressions")
	if movie: await tread_view(0,"snow")
	c.car.freeze = true
	c.car.recover(Vector3(7,0,-140))
	await ticks(3)
	c.car.freeze = false
	c.drive()
	Input.action_press("forward")
	await ticks(120)
	Input.action_release("forward")
	check(c.impressions.pools[1].visible_instance_count>=4,"rear wheels leave impressions")
	if movie: await tread_view(1,"trail")
	for n in 220: c.impressions.stamp(1,Transform3D.IDENTITY)
	check(c.impressions.pools[1].visible_instance_count==c.impressions.capacity,"bounded track reuse")
	for id in [3,5,8,10]: c.book.fact("done"+str(id))
	c.abandon()
	c.resume()
	await ticks(16)
	var seen := {}
	for person in c.yard.residents:
		var role:String = person.get_meta("role","")
		if role not in ["Sela","Olan","Jun","Nima"]: continue
		for n in 120:
			person.stride(0.,.016,false,true)
			c.PerformancePose.inhabitant(person,person.global_position+Vector3.ONE*6.,n*.06,.016,false)
			for hand in person.hands:
				if not hand.global_transform.is_finite(): errors += 1
		seen[role] = true
		if movie: await portrait(person,role.to_lower())
	check(seen.size()==4,"all four residents animated")
	c.title()
	await ticks()
	print("FOOTHOLD DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
func portrait(actor,label:String) -> void:
	c.yard.update_people(actor.global_position)
	var cam := Camera3D.new()
	c.add_child(cam)
	cam.position = actor.to_global(Vector3(1.24,1.47,-1.84))
	cam.look_at(actor.to_global(Vector3(0,1.24,0)))
	cam.fov = 41.
	await capture_camera(cam,label)

func tread_view(kind:int,label:String) -> void:
	var cam := Camera3D.new()
	c.add_child(cam)
	var middle:Vector3 = c.impressions.pools[kind].get_instance_transform(maxi(0,c.impressions.cursor[kind]-6)).origin
	cam.position = middle+Vector3(1.3,2.8,2.7)
	cam.look_at(middle)
	await capture_camera(cam,label)

func capture_camera(cam:Camera3D,label:String) -> void:
	var previous:Camera3D = root.get_camera_3d()
	c.set_physics_process(false)
	c.ui.hide()
	cam.current = true
	await snap(label)
	previous.current = true
	c.ui.show()
	c.set_physics_process(true)
	cam.queue_free()

