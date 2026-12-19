extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
func _initialize() -> void: run.call_deferred()
func snap(label:String) -> void:
	for i in 9: await process_frame
	await RenderingServer.frame_post_draw
	var view := root.get_texture().get_image()
	var error := view.save_png(ProjectSettings.globalize_path("res://../evidence/resonance/"+label+".png"))
	print(label,"  ",error)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://demo_tour"
	await snap("title")
	c.open_menu()
	await snap("profiles")
	c.start(1)
	session._play()
	c.beacon_done()
	await snap("dispatch")
	c.resume()
	await snap("yard")
	for i in range(2,11): c.book.fact("done"+str(i))
	for z in [2,1,4,3,5]:
		c.book.d.id = [0,2,3,5,7,9][z]
		c.book.d.step = 1 if z in [1,2] else 0
		c.book.d.stage = "drive"
		c.build_zone()
		if z==2:
			c.car.recover(Vector3(0,0,-246))
			await snap("road")
		c.book.arrive()
		c.build_zone()
		await snap("pad"+str(z))
		if z==2:
			c.stand(c.yard.position+Vector3(0,.1,-12))
			await snap("clinic")
			c.flight()
			c.drone.position += Vector3.UP*.65
			await snap("flight")
			c.drone.dock()
			c.stand(c.yard.position+Vector3(0,.1,-31))
			await snap("seams")
	c.book.d.stage = "hub"
	c.book.d.id = 0
	c.book.d.step = 0
	c.build_zone()
	c.wardrobe()
	c.cycle("suit",4)
	c.cycle("visor",4)
	await snap("mirror")
	c.cycle("hair",4)
	await snap("portrait")
	c.apply_look()
	c.settings(c.resume)
	await snap("settings")
	c.alignment()
	c.ui.buttons[1].grab_focus()
	await snap("scope")
	c.preview("Ridge")
	await snap("ridge")
	c.preview("Quay")
	await snap("quay")
	c.ui.text_scale = 2.
	c.resume()
	c.ui.note("SELA   Read the clock on the tram. Ignore the hands. Listen for the brake.")
	await snap("large")
	c.ui.text_scale = 1.
	c.map_chart()
	await snap("map")
	c.atlas(1)
	await snap("atlas")
	c.bench()
	await snap("bench")
	session.input.touch = true
	c.resume()
	await snap("restored")
	c.title()
	await snap("back")
	session.exit_game()
