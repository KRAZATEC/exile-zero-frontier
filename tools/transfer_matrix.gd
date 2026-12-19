extends "res://tests/threshold.gd"

func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://transfer_matrix"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.book.fact("done12")
	for ending in ["Ridge","Quay"]:
		c.book.d.ending = ending
		c.feedback.reduced = ending=="Quay"
		var order := [1,2,3,4,5]
		if c.feedback.reduced: order.reverse()
		for z in order:
			c.roam(z)
			await ticks(15)
			var lift = c.lift
			c.stand(lift.anchor(c)+Vector3.UP*.12)
			await ticks(16)
			var rev:int = c.book.d.revision
			lift.begin(c,false)
			for i in 50:
				if lift.state=="staged": break
				await physics_frame
			if lift.state!="staged":
				check(false,"staged physics "+str(z))
				quit(1)
				return
			check(lift.screen.reduced==c.feedback.reduced,"motion preference")
			var removed := 0
			for body in lift.room.find_children("*","StaticBody3D",true,false):
				body.collision_layer = 0
				removed += 1
			await settle(lift)
			check(removed>0 and c.vault==null and c.yard.visible and c.ui.modal.visible and c.book.d.revision==rev and c.player.is_on_floor(),"missing floor "+ending+" "+str(z))
			c.resume()
			await ticks(4)
			lift.begin(c,false)
			await settle(lift)
			check(c.vault!=null and c.store.newest().d.ending==ending,"retry after missing floor")
			c.interact()
			await settle(lift)
			check(not c.vault and c.store.newest().d.ending==ending and c.player.is_on_floor(),"surface "+ending+" "+str(z))
			c.abandon()
	c.title()
	await ticks()
	print("MATRIX DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()

