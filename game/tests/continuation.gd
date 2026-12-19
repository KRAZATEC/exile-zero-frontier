extends "res://tests/expedition.gd"
# Continue the actual M03 save produced by expedition.gd. Take registered stops anywhere possible.
func run() -> void:
	game.input.manage_pointer = false
	root.add_child(game)
	c = game.campaign
	c.store.folder = "user://no_fixture"
	await wait_ticks(8)
	c.open_menu()
	c.profile(3)
	var state = c.store.newest()
	if not state or not state.done(3) or state.done(4): state = c.store.newest("after_echo")
	if not state:
		state = c.store.newest()
		if state==null or not state.done(3) or state.done(4):
			print("FAIL run expedition.gd first")
			quit(1)
			return
	c.store.write(state,"after_echo")
	c.load_slot(state)
	for id in [4,7,8,5,6,9,10,11,12,13,14,15,16,17,18,19]:
		if not c.book.available(id):
			verify(false,"unlock "+str(id))
			return
		c.brief(id)
		c.ui.first.pressed.emit()
		await wait_ticks(25)
		verify(c.book.d.id==id,"mission "+str(id))
		for objective in c.Book.PLAN[id]:
			if c.book.d.stage=="drive":
				if c.book.has("stop"+str(c.book.zone())) and id!=19:
					c.fast_travel()
				else:
					await drive(false)
					game.input.use_pressed = true
				await wait_ticks(28)
				verify(not c.driving and c.book.d.stage=="field","landing "+str(id))
			var key = objective[0]
			verify(c.action()==key,"task "+key)
			match key:
				"clock","card":
					for point in [Vector2(2,9),Vector2(-1,11),Vector2(-2.55,15),Vector2(-2.6,20),Vector2(-5.1,19)]: await go(point,.48)
				"dial":
					await go(Vector2(0,24))
					await go(Vector2(5.2,31))
				"junction","ticket":
					await go(Vector2(0,34))
					await go(Vector2(0,40))
					await go(Vector2(1.6,42))
					await go(Vector2(1.6,47.8))
				"scan":
					await go(Vector2(2,8))
					await go(Vector2(-2.2,7.7))
				"drop": pass
				"drain":
					await go(Vector2(-1,8))
					await go(Vector2(2.55,13))
					await go(Vector2(2.55,20))
					await go(Vector2(4,26.5))
				"motor","bag1","chalk","a","lock","plate","camp1":
					await go(Vector2(2.1,9),.5)
					await go(Vector2(-5.4,12.45))
				"ferry","bag2","locate","install":
					await go(Vector2(-2.5,12))
					await go(Vector2(-2.5,20))
					await go(Vector2(4.7,26))
				"escort":
					if id==10:
						await go(Vector2(-4.8,37))
						await go(Vector2(2,42))
					elif id==5:
						await go(Vector2(2.1,44))
						await go(Vector2(1.2,50))
					else:
						await go(Vector2(2,27))
						await go(Vector2(1,42))
				"board":
					if id==5:
						for point in [Vector2(2.2,44),Vector2(0,40),Vector2(0,35)]: await go(point)
					elif id==10:
						for point in [Vector2(4.8,38),Vector2(5,34),Vector2(4.25,29),Vector2(4.7,22)]: await go(point,.48)
					await go(Vector2(2.55,20),.4)
					await go(Vector2(2.55,11),.4)
					await go(Vector2(2.25,3),.45)
					await go(Vector2(2.25,c.yard.position.z-c.car.position.z),.4)
					await wait_ticks(75)
					if c.stuck>=5.:
						game.input.use_pressed = true
						await wait_ticks(20)
				"cut1":
					await go(Vector2(0,36))
				"cut2","cut3": pass
				"lift": await go(Vector2(0,42))
				"b": await go(Vector2(5.5,23))
				"c": await go(Vector2(-5.5,31))
				"align":
					await go(Vector2(0,35.5),.4)
					await go(Vector2(0,42))
					game.input.use_pressed = true
					await wait_ticks(5)
					c.ui.buttons[1].pressed.emit()
					continue
				"strip":
					await go(Vector2(2.1,44))
					await go(Vector2(1.2,50))
				"climb":
					await go(Vector2(0,23.6))
					game.input.use_pressed = true
					await wait_ticks(154)
					verify(c.player.position.y>3.7,"summit platform")
					continue
				"summit": await go(Vector2(0,31.5))
				"part": await go(Vector2(5.3,13))
				"radio":
					await go(Vector2(-4.8,20))
					await go(Vector2(-4.8,30))
				"iron","freight": await go(Vector2(0,15))
				"echo":
					await go(Vector2(2.5,12))
					await go(Vector2(2.5,21))
					await go(Vector2(5.2,31))
				"quay":
					await go(Vector2(2.5,12))
					await go(Vector2(2.5,21))
					await go(Vector2(1,42))
				"selector":
					await go(Vector2(0,11))
					game.input.use_pressed = true
					await wait_ticks(5)
					c.ui.buttons[1].pressed.emit()
					c.ui.first.pressed.emit()
					await wait_ticks(25)
					verify(c.book.d.ending=="Quay","physical settlement switch")
					continue
				"walk":
					await go(Vector2(2,16))
					await go(Vector2(.3,25))
				"one":
					await go(Vector2(2.1,5))
					await go(Vector2(-7,5.6))
					await go(Vector2(-12,5.8))
					await go(Vector2(-12,2.6))
				"two":
					await go(Vector2(-12,6))
					await go(Vector2(-5,6))
					await go(Vector2(10,6))
				"three":
					await go(Vector2(3,10))
					await go(Vector2(-5.5,14))
				"table": await go(Vector2(8,1.3))
				"seam":
					await go(Vector2(2,10))
					await go(Vector2(-5,22))
					await go(Vector2(-7,26))
				"roll":
					await go(Vector2(0,35.5),.4)
					await go(Vector2(0,42))
				"camp2":
					await go(Vector2(-4.75,20))
					await go(Vector2(-4.75,37))
					await go(Vector2(5.5,41))
			await use(key)
		if c.book.d.stage=="return":
			c.dispatch()
			c.ui.buttons[1].pressed.emit()
		await wait_ticks(15)
		verify(c.book.done(id),"intake "+str(id))
		if id in [4,6,8]:
			var item:String = {4:"Survey head",6:"Clock relay",8:"Winter liner"}[id]
			c.bench()
			c.quote(item)
			c.ui.first.pressed.emit()
			verify(item in c.book.d.modules,item)
	c.title()
	await wait_ticks(8)
	print("CONTINUATION DONE 0")
	quit()
