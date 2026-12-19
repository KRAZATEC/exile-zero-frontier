extends SceneTree
# Staged footage for review, with fixed shot lengths. No player progress is used.
const Session = preload("res://boot/session.gd")
const Vault = preload("res://resonance/vault.gd")
var session := Session.new()
var c
func _initialize() -> void: record.call_deferred()
func frames(n:int) -> void:
	for i in n: await process_frame
func record() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://resonance_movie"
	await frames(54)
	c.open_menu()
	session.preferences.intro = true
	session.preferences.reduced = false
	c.start(1)
	session.front.shot_time = 16.
	await frames(96)
	session._play()
	c.beacon_done()
	c.wardrobe()
	await frames(30)
	c.cycle("suit",4)
	c.cycle("visor",4)
	await frames(48)
	c.apply_look()
	c.resume()
	c.drive()
	await frames(36)
	c.flight()
	Input.action_press("forward")
	await frames(44)
	Input.action_release("forward")
	Input.action_press("jump")
	await frames(28)
	Input.action_release("jump")
	c.flight()
	await frames(49)
	c.recover()
	for z in range(1,6): c.book.fact("stop"+str(z))
	Vault.list(c)
	await frames(54)
	Vault.enter(c,3)
	c.rig.pitch = .09
	await frames(48)
	c.stand(c.vault.target()+Vector3(-1,.15,1.3))
	await frames(15)
	c.interact()
	await frames(31)
	c.ui.first.pressed.emit()
	await frames(34)
	c.ui.buttons[3].pressed.emit()
	await frames(54)
	c.resume()
	c.stand(c.vault.global_position+Vector3(-8,.16,11.))
	Input.action_press("forward")
	await frames(144)
	Input.action_release("forward")
	await frames(18)
	c.abandon()
	for z in [4,2,5]:
		Vault.enter(c,z)
		c.stand(c.target()+Vector3(-.8,.18,1.4))
		await frames(18)
		c.interact()
		await frames(34)
		c.ui.buttons[1].pressed.emit()
		await frames(33)
		c.resume()
		c.abandon()
	for id in range(1,11): c.book.fact("done"+str(id))
	c.book.d.id = 0
	c.book.d.stage = "hub"
	c.build_zone()
	c.resume()
	c.stand(Vector3(2,.1,-6))
	Input.action_press("forward")
	await frames(58)
	Input.action_release("forward")
	c.Voices.talk(c,3,c.dispatch)
	await frames(72)
	c.title()
	await frames(52)
	print("REEL DONE")
	session.exit_game()

