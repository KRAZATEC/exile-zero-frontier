extends SceneTree
const Session = preload("res://boot/session.gd")
var session := Session.new()
var c
func _initialize() -> void:
	run.call_deferred()
func sample(label:String) -> void:
	for i in 24: await process_frame
	var timings:Array[float] = []
	var draws := 0
	var bytes_used := 0
	var video := 0
	for i in 96:
		var begin := Time.get_ticks_usec()
		await process_frame
		timings.append((Time.get_ticks_usec()-begin)/1000.)
		draws = maxi(draws,int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		bytes_used = maxi(bytes_used,int(Performance.get_monitor(Performance.MEMORY_STATIC)))
		video = maxi(video,int(Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED)))
	timings.sort()
	print("%s | %d | %.2f | %.2f | %.2f | %d | %.1f | %.1f"%[label,timings.size(),timings[47],timings[91],timings[95],draws,bytes_used/1048576.,video/1048576.])
func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://test_perf"
	print("Scene | Frames | Median ms | P95 ms | Max ms | Peak draws | Engine static MiB | GPU reported MiB")
	await sample("Title")
	c.open_menu()
	c.start(1)
	session._play()
	c.beacon_done()
	c.resume()
	await sample("Haven")
	for z in [1,2,3,4,5]:
		c.book.d.id = [0,2,3,5,7,9][z]
		c.book.d.step = 1 if z in [1,2] else 0
		c.book.d.stage = "field"
		c.build_zone()
		await sample(c.Book.ZONES[z])
		if z==2:
			c.book.d.front = 245.
			c.book.d.day = 1512.
			await sample("Echo wet night")
			c.book.d.day = 640.
			c.book.d.front = 0.
	c.book.d.id = 0
	c.book.d.stage = "hub"
	c.book.d.step = 0
	c.book.fact("stop3")
	c.Vault.enter(c,3)
	await sample("Deepcore air shaft")
	c.title()
	for i in 5: await process_frame
	print("BENCHMARK DONE")
	session.exit_game()
