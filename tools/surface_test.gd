extends SceneTree

const Session = preload("res://boot/session.gd")
var session := Session.new()

func _initialize() -> void: run.call_deferred()

func ticks(count:int) -> void:
	for i in count: await physics_frame

func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	var c = session.campaign
	c.store.folder = "user://surface_test"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	for mission in [9,2]:
		c.book.d.id = mission
		c.book.d.stage = "drive"
		c.build_zone()
		c.resume()
		await ticks(10)
		await process_frame
		c.car.recover(Vector3(-8,0,-160))
		c.drive()
		await ticks(18)
		print("Start ",c.car.position," zone ",c.yard.zone)
		Input.action_press("forward")
		await ticks(165)
		Input.action_release("forward")
		if not c.impressions:
			print("No imprints for mission ",mission)
			quit(1)
			return
		var pool:MultiMesh = c.impressions.pools[1]
		print("Finish ",c.car.position," marks ",pool.visible_instance_count)
		if pool.visible_instance_count<12 or absf(c.car.position.x+8.)>2. or c.car.position.z> -164. or c.car.position.z< -215.:
			quit(1)
			return
		if DisplayServer.get_name()!="headless":
			var cam := Camera3D.new()
			c.add_child(cam)
			var at := pool.get_instance_transform(6).origin
			cam.position = at+Vector3(1,2,3)
			cam.look_at(at+Vector3.FORWARD*2.)
			cam.current = true
			c.ui.hide()
			await ticks(5)
			await RenderingServer.frame_post_draw
			var path := "res://../evidence/foothold/surface%d.png"%mission
			if root.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))!=OK:
				quit(1)
				return
			cam.queue_free()
			c.ui.show()
		c.pause()
	c.title()
	await ticks(5)
	print("SURFACE DONE 0")
	quit()

