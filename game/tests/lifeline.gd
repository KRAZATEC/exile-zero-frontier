extends SceneTree
const Session = preload("res://boot/session.gd")
const Post = preload("res://lifeline/passages.gd")
var session := Session.new()
var c
var failures := 0
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures += 1
func ticks() -> void:
	for i in 12: await physics_frame
func picture(label:String) -> void:
	if DisplayServer.get_name()=="headless": return
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	var file := ProjectSettings.globalize_path("res://../evidence/lifeline/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://lifeline_tests"
	var atlas = c.guide
	check(atlas.classify("Where is Sela?")==4 and atlas.classify("How much wire is left?")==3 and atlas.classify("CHAIR")==0,"specific intent without substring hits")
	for i in 6:
		var ask = atlas.brief("Where next?",1,["relay"],1000+i)
		check(not ask.is_empty(),"admit request")
		atlas.cancel()
	check(atlas.brief("where",1,[],1007).is_empty() and atlas.brief("where",1,[],61000).size()>0,"sliding request window")
	atlas.cancel()
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	for id in Post.DATA:
		c.book.d.id = id
		c.book.d.stage = "return"
		c.book.d.step = c.Book.PLAN[id].size()
		c.book.fact("%d.board"%id)
		c.build_zone()
		c.resume()
		await ticks()
		check(c.car.passengers==1 and "Aboard" in Post.status(c),"seat "+str(id))
		Post.offer(c)
		c.ui.first.pressed.emit()
		check(Post.active(c) and c.road.has_node("ListeningPost"),"pin")
		c.build_zone()
		check(c.road.has_node("ListeningPost") and c.store.newest().has(Post.key(id)+".pin"),"restore")
		c.car.recover(Post.dock(c),PI)
		c.stand(Post.dock(c)+Vector3(2,.15,4))
		await ticks()
		await picture("post"+str(id))
		var rev:int = c.book.d.revision
		Post.send(c,id,1,rev)
		check(not c.book.has(Post.key(id)),"no remote send")
		c.stand(Post.endpoint(c)+Vector3(-1.42,.16,0))
		await ticks()
		c.interact()
		check(c.ui.page==Post.DATA[id][0],"terminal")
		await picture("story"+str(id))
		if id==8:
			c.resume()
			c.finish_trip()
			await ticks()
			Post.listen(c,id)
			check(c.ui.page==Post.DATA[id][0],"answer later at Haven")
		var item:String = Post.DATA[id][6]
		var before:int = c.book.d.stock.get(item,0)
		c.ui.buttons[id%2].pressed.emit()
		Post.send(c,id,1,c.book.d.revision)
		var save = c.store.newest()
		check(save.has(Post.key(id)) and save.has(Post.key(id)+".second")==bool(id%2) and save.d.stock[item]==before+1,"one persisted reward")
		if id!=8: c.finish_trip()
		await ticks()
		c.roster()
		Post.listen(c,id)
		check(c.ui.buttons.size()==1,"replay only")
	c.book.d.id = 3
	c.book.d.stage = "field"
	c.book.d.step = 4
	c.build_zone()
	c.stand(c.target()+Vector3(0,.15,1.98))
	c.resume()
	await ticks()
	await picture("fracture")
	c.title()
	await ticks()
	print("LIFELINE DONE ",failures)
	if failures: quit(failures)
	else: session.exit_game()

