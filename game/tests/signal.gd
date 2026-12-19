extends SceneTree
const Session = preload("res://boot/session.gd")
const Route = preload("res://world/route.gd")
var session := Session.new()
var c
class NoSpace extends "res://campaign/storage.gd":
	func write(_book,_tag:="auto") -> bool: return false
var errors := 0
var movie := false
func _initialize() -> void: run.call_deferred()
func check(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: errors += 1
func ticks(n:=12) -> void:
	for i in n: await physics_frame
func snap(label:String) -> void:
	if not movie: return
	for i in 8: await process_frame
	await RenderingServer.frame_post_draw
	var file := ProjectSettings.globalize_path("res://../evidence/signal/"+label+".png")
	check(root.get_texture().get_image().save_png(file)==OK,label)
func run() -> void:
	movie = DisplayServer.get_name()!="headless"
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://signal_capture" if movie else "user://signal_tests"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	var radio = c.radio
	check(radio.Spanish.RADIO.size()==radio.LINES.size(),"complete mission radio key set")
	radio.spanish = true
	for key in radio.LINES:
		var english:String = radio.LINES[key]
		check(radio.localized(english)!=english and radio.localized(english).split("\n").size()==english.split("\n").size(),"radio "+key)
	check(radio.clips.values().size()>=41 and not radio.play_take("unknown"),"voice bank routing and fallback")
	c.player.suit.field_pose(.016,false,0.,0.,100.,0.,5,false)
	check(c.player.suit.condensation!=null,"cold breath")
	c.player.suit.field_pose(.016,false,0.,0.,100.,0.,5,true)
	check(not c.player.suit.condensation.visible,"reduced motion")
	check(radio.localized("unknown")=="unknown","fallback")
	for z in range(1,6): c.book.fact("stop"+str(z))
	c.roam(1)
	await ticks()
	var net = preload("res://link/network.gd")
	net.preview(c,2)
	for i in 150:
		await process_frame
		if c.staged and c.staged.composed: break
	check(c.staged and c.staged.composed and not c.staged.is_inside_tree(),"road built without active colliders")
	var previous = weakref(c.staged)
	net.preview(c,4)
	check(previous.get_ref()==null,"obsolete route released")
	for i in 150:
		await process_frame
		if c.staged and c.staged.composed: break
	var candidate = c.staged
	net.depart(c,4,c.road.get_instance_id())
	check(c.road==candidate and c.reused_roads==1,"staged road adopted")
	check(c.ui.message==radio.Spanish.ARRIVALS[4],"Spanish arrival")
	await ticks()
	await snap("quay")
	radio.acoustics(2.,3,true)
	check(radio.rooms.size()==2 and is_equal_approx(radio.rooms[0].wet,.21),"interior reflection")
	radio.acoustics(2.,1,false)
	check(is_equal_approx(radio.rooms[1].wet,.035),"dry exterior")
	c.settings(c.resume)
	check(c.ui.buttons[-1].text.contains("Español"),"language switch")
	var original:int = c.render_mode
	var ui_size:Vector2 = c.ui.size
	for offset in range(1,4):
		c.ui.buttons[-2].pressed.emit()
		await process_frame
		var mode := (original+offset)%3
		check(c.render_mode==mode and is_equal_approx(root.scaling_3d_scale,[1.,.8,.7][mode]) and c.ui.size==ui_size,"independent 3D quality "+str(mode))
	c.resume()
	c.ui.clear_notes()
	c.ui.note(radio.LINES["3.drop"].replace("\n","      "),5.)
	check(c.ui.message.contains("Cada once"),"two speakers")
	c.title()
	await ticks()
	check(c.staged==null,"release on title")
	print("SIGNAL DONE ",errors)
	if errors: quit(errors)
	else: session.exit_game()
