extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
func _initialize() -> void: run.call_deferred()
func snap(label:String) -> void:
	for i in 9: await process_frame
	await RenderingServer.frame_post_draw
	var view := root.get_texture().get_image()
	var error := view.save_png(ProjectSettings.globalize_path("res://../evidence/harbor/"+label+".png"))
	print(label,"  ",error)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://harbor_art"
	await snap("title")
	c.open_menu()
	await snap("profiles")
	c.start(1)
	session._play()
	c.beacon_done()
	await snap("dispatch")
	c.resume()
	await snap("yard")
	for z in [0,2,4,5,1,3]:
		if z:
			c.book.fact("stop"+str(z))
			c.roam(z)
		var cam := Camera3D.new()
		c.add_child(cam)
		cam.current = true
		c.ui.hide()
		c.set_physics_process(false)
		var d := 28. if z in [1,5] else 10.
		cam.position = c.yard.position+Vector3(4.3,2.18,1.4-d)
		cam.look_at(c.yard.position+Vector3(10.,3.59,-d-1.9))
		c.yard.weather(530.,0.,cam.position)
		await snap("day"+str(z))
		c.yard.weather(1400.,.13,cam.position)
		await snap("night"+str(z))
		cam.queue_free()
		c.set_physics_process(true)
		c.ui.show()
		if z: c.abandon()
		c.resume()
	c.title()
	session.exit_game()