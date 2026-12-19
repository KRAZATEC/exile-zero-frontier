extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var failures := 0
func _initialize() -> void: run.call_deferred()
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	var c = session.campaign
	c.store.folder = "user://qa_homeward_transitions"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	for id in range(1,12): c.book.fact("done"+str(id))
	for id in range(20,24): c.book.fact("done"+str(id))
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.save_now()
	print("transition,zone,build_us,static_bytes,nodes,orphan_nodes,resources")
	for i in 50:
		var z := 0 if i%2==1 else 1+int(i/2)%5
		var previous = weakref(c.road)
		var start := Time.get_ticks_usec()
		if z: c.roam(z)
		else:
			c.abandon()
			c.resume()
		var cost := Time.get_ticks_usec()-start
		for frame in 5: await process_frame
		if previous.get_ref()!=null or c.yard.zone!=z or not c.playing() or c.save_error or c.vault!=null:
			print("FAIL transition ",i+1)
			failures += 1
		if z>=2 and (not c.yard.has_node("StationLamp") or not c.yard.get_node("StationLamp").visible):
			print("FAIL lost shelter ",i+1)
			failures += 1
		print("%d,%d,%d,%d,%d,%d,%d"%[i+1,z,cost,OS.get_static_memory_usage(),get_node_count(),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)])
	c.title()
	for frame in 5: await process_frame
	print("TRANSITIONS DONE ",failures)
	if failures: quit(1)
	else: session.exit_game()

