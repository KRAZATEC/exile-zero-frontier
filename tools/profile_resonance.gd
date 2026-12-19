extends SceneTree
# Desktop diagnostic only. No fixed FPS or frame capture.
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
var rows := PackedStringArray(["pass,scene,frame,elapsed_ms,draws,primitives,engine_bytes,video_bytes"])
var loads := PackedStringArray(["pass,scene,activation_ms"])
var pass_id := 0
func _initialize() -> void: run.call_deferred()
func sample(label:String,start:int) -> void:
	loads.append("%d,%s,%.3f"%[pass_id,label,(Time.get_ticks_usec()-start)/1000.])
	for i in 24: await process_frame
	var timings:Array[float] = []
	var draws := 0
	var tris := 0
	var mem := 0
	var pass_frames := 0
	for i in 120:
		var begin := Time.get_ticks_usec()
		await process_frame
		var ms := (Time.get_ticks_usec()-begin)/1000.
		var d := int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		var prim := int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		var m := int(Performance.get_monitor(Performance.MEMORY_STATIC))
		var v := int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED))
		rows.append("%d,%s,%d,%.3f,%d,%d,%d,%d"%[pass_id,label,i,ms,d,prim,m,v])
		draws = maxi(draws,d)
		tris = maxi(tris,prim)
		mem = maxi(mem,m)
		timings.append(ms)
		if ms<=17.667: pass_frames += 1
	timings.sort()
	print("%d | %s | %.2f | %.2f | %.2f | %.2f | %d | %d | %.1f | %.1f%%"%[pass_id,label,timings[59],timings[113],timings[118],timings[-1],draws,tris,mem/1048576.,pass_frames/1.2])
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://resonance_profile"
	session.preferences.intro = false
	c.open_menu()
	c.start(1)
	c.beacon_done()
	for id in c.Book.RESCUE: c.book.fact("done"+str(id))
	for z in range(1,6): c.book.fact("stop"+str(z))
	print(OS.get_name()," ",OS.get_version()," / ",OS.get_processor_name()," / ",OS.get_memory_info().get("physical",0)," bytes / ",root.size," / seed ",c.book.d.seed)
	print("Pass | Scene | Median | P95 | P99 | Max | Peak draws | Primitives | Engine MiB | Within 17.67 ms")
	for number in range(1,4):
		pass_id = number
		var start := Time.get_ticks_usec()
		c.abandon()
		c.resume()
		await sample("Settled Haven",start)
		for z in [1,2,4,5]:
			start = Time.get_ticks_usec()
			c.book.d.id = [0,2,3,5,7,9][z]
			c.book.d.step = 1 if z in [1,2] else 0
			c.book.d.stage = "drive" if z==1 else "field"
			c.build_zone()
			c.book.d.day = 1512. if z==2 else 580.
			c.book.d.front = 245. if z!=4 else 12.
			if z==1:
				c.car.recover(Vector3(0,0,-115))
				Input.action_press("forward")
			if z==4:
				c.stand(c.yard.position+Vector3(0,.11,-6))
				for i in 12: await physics_frame
				c.flight()
				if not c.drone.visible: push_error("Flight did not launch")
				Input.action_press("jump")
			await sample(["","Dust crossing","Wet Echo","Deepcore","Flood flight","Frost front"][z],start)
			Input.action_release("forward")
			Input.action_release("jump")
		c.book.d.stage = "hub"
		c.book.d.id = 0
		c.book.d.step = 0
		start = Time.get_ticks_usec()
		c.Vault.enter(c,3)
		await sample("Air shaft",start)
	for data in [["frames",rows],["activation",loads]]:
		var file := FileAccess.open("res://../evidence/resonance/"+data[0]+".csv",FileAccess.WRITE)
		file.store_string("\n".join(data[1])+"\n")
		file.close()
	c.title()
	for i in 6: await process_frame
	print("PROFILE DONE")
	session.exit_game()

