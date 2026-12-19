extends SceneTree
const Session = preload("res://boot/session.gd")
const Vault = preload("res://resonance/vault.gd")
var session := Session.new()
var c
func _initialize() -> void: run.call_deferred()
func snap(file:String) -> void:
	for i in 10: await process_frame
	await RenderingServer.frame_post_draw
	var error := root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../evidence/resonance/"+file+".png"))
	print("SHOT ",file," ",error)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://gallery_resonance"
	session.preferences.intro = false
	await snap("title")
	c.open_menu()
	c.start(1)
	c.beacon_done()
	c.resume()
	await snap("yard")
	c.wardrobe()
	await snap("suit")
	c.resume()
	for z in range(1,6): c.book.fact("stop"+str(z))
	Vault.list(c)
	await snap("stations")
	for z in range(1,6):
		Vault.enter(c,z)
		c.rig.pitch = .08
		await snap("hall"+str(z))
		if z!=3:
			c.stand(c.vault.target()+Vector3(-1,.1,1.3))
			for i in 18: await physics_frame
			c.interact()
			await snap("panel"+str(z))
			c.resume()
		if z==3:
			c.stand(c.vault.target()+Vector3(-1,.1,1.3))
			for i in 18: await physics_frame
			c.interact()
			await snap("vents")
			c.resume()
			c.stand(c.vault.global_position+Vector3(-8,2.22,0))
			await snap("ramp")
			c.stand(c.vault.global_position+Vector3(4,8.24,10))
			c.rig.pitch = -.4
			await snap("deck")
		c.abandon()
	c.resume()
	c.drive()
	for i in 40: await physics_frame
	c.flight()
	await snap("kite")
	c.title()
	await snap("home")
	print("GALLERY DONE")
	session.exit_game()

