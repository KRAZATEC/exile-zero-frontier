extends SceneTree
const Session = preload("res://boot/session.gd")
const Net = preload("res://link/network.gd")
var session := Session.new()
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	var c = session.campaign
	c.store.folder = "user://regional_soak"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.roam(1)
	var failed := 0
	print("hop,district,prepared,commit_us,static_bytes,nodes,orphan_nodes")
	for i in 50:
		await physics_frame
		var z := 1+(i+1)%5
		var owner:int = c.road.get_instance_id()
		var old = weakref(c.road)
		Net.preview(c,z)
		if i%2==0:
			for frame in 120:
				await process_frame
				if c.staged and c.staged.composed: break
		var prepared:bool = c.staged!=null and c.staged.composed
		var before := Time.get_ticks_usec()
		Net.depart(c,z,owner)
		var cost := Time.get_ticks_usec()-before
		for frame in 4: await process_frame
		print("%d,%d,%s,%d,%d,%d,%d"%[i+1,z,prepared,cost,OS.get_static_memory_usage(),get_node_count(),Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)])
		var saved = c.store.newest()
		if old.get_ref()!=null or c.staged or c.yard.zone!=z or not saved or saved.d.roam!=z or c.save_error:
			failed += 1
			print("FAIL route ",i+1)
			break
	c.title()
	for i in 8: await process_frame
	print("SOAK DONE ",failed)
	if failed: quit(1)
	else: session.exit_game()
