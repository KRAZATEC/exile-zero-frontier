extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
func _initialize() -> void: run.call_deferred()
func snap(file:String) -> void:
	for i in 11: await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../evidence/resonance/"+file+".png"))
	print("SHOT ",file," ",error)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://dawn_capture"
	session.preferences.intro = true
	session.preferences.reduced = false
	c.open_menu()
	session.replay_opening()
	for t in [1,12,18,28,37,52]:
		session.front.shot_time = float(t)
		await snap("arrival"+str(t))
	session._play()
	c.start(1)
	session._play()
	c.beacon_done()
	for z in range(1,6):
		c.book.fact("stop"+str(z))
		c.survey(z)
		var p:Vector3 = c.road.frontier.point(0)
		c.car.recover(p+Vector3.LEFT*25.,-PI*.5)
		c.facing = -PI*.5
		await snap("circuit"+str(z))
		c.stand(p+Vector3.RIGHT*5.+Vector3.UP*.12)
		c.rig.yaw = -PI*.5
		await snap("radio"+str(z))
		c.abandon()
	for id in c.Book.RESCUE: c.book.fact("done"+str(id))
	c.build_zone()
	c.Voices.talk(c,3,c.resume)
	await snap("resident")
	c.book.d.ending = "Ridge"
	c.Voices.epilogue(c)
	await snap("finale")
	c.resume()
	session.input.touch = true
	session.input.mirror = true
	await snap("mirror_touch")
	session.input.touch = false
	session.input.mirror = false
	c.title()
	await snap("title")
	session.exit_game()
