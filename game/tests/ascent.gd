extends SceneTree

const Session = preload("res://boot/session.gd")
var game := Session.new()
var capture := false
var failed := false
var max_drift := 0.
var contacts := 0
var frames := 0
var planted := [Vector3.ZERO,Vector3.ZERO]
var marker := [-1,-1]
var sample := true

func _initialize() -> void:
	capture = DisplayServer.get_name()!="headless"
	run.call_deferred()

func verify(condition: bool, label: String) -> void:
	print("PASS  " if condition else "FAIL  ",label,"  ",where() if game.course else "")
	if not condition:
		failed = true
		quit(1)

func where() -> Vector3:
	return game.course.to_local(game.player.position)

func tick(count: int) -> void:
	for n in count:
		await physics_frame
		if not sample or not game.course:
			continue
		var rig := game.player.suit
		for i in 2:
			if not rig.plant[i] or not is_instance_valid(rig.support[i]):
				marker[i] = -1
				continue
			var sole := rig.boots[i].to_global(Vector3(0,-.1275,0))
			var point := rig.support[i].to_local(sole)
			if marker[i]!=rig.strike_id[i]:
				planted[i] = point
				marker[i] = rig.strike_id[i]
				contacts += 1
			else:
				max_drift = maxf(max_drift,point.distance_to(planted[i]))
				frames += 1

func key(action: String) -> void:
	var event: InputEventKey = InputMap.action_get_events(action)[0].duplicate()
	event.pressed = true
	root.push_input(event)
	event = event.duplicate()
	event.pressed = false
	root.push_input(event)

func shot(label: String) -> void:
	if capture:
		await RenderingServer.frame_post_draw
		var file := ProjectSettings.globalize_path("res://../evidence/ascent/"+label+".png")
		verify(root.get_texture().get_image().save_png(file)==OK,"capture "+label)

func walk(to: float) -> void:
	Input.action_press("forward")
	for i in 350:
		if -where().z>=to or game.mode==Session.Mode.ARRIVED:
			break
		await tick(1)
	Input.action_release("forward")
	await tick(18)
	verify(-where().z>=to-.1 or game.mode==Session.Mode.ARRIVED,"advance %.2f"%to)

func run() -> void:
	var path := "user://ascent_test_%d.cfg"%Time.get_ticks_usec()
	game.preferences.path = path
	game.input.manage_pointer = false
	root.add_child(game)
	await tick(40)
	await shot("title")
	game.front.rows[1].pressed.emit()
	await tick(36)
	verify(game.course!=null and game.mode==Session.Mode.PLAY,"launch trial")
	verify(not game.course.running and game.elapsed==0.,"timer waits for movement")
	await shot("start")
	for i in 2:
		await walk(4.54+i*5.)
		verify(game.hud.action=="Vault","vault prompt")
		await tick(22)
		if i==0:
			await shot("vault_prompt")
		key("use")
		await tick(21)
		verify(game.traverse.active,"swept vault")
		await shot("vault_%d"%i)
		await tick(50)
		verify(game.course.stage==i+1,"land on other side")
		if i==1:
			print("Flat contacts ",contacts," stance samples ",frames," maximum drift ",max_drift," m")
			verify(max_drift<.03 and frames>80 and contacts>=8,"flat stance drift under 3 cm")
			sample = false
	await walk(16.4)
	verify(absf(where().y-.54)<.04,"three steps")
	await shot("steps")
	key("crouch")
	await tick(21)
	await walk(17.95)
	key("crouch")
	await tick(16)
	verify(game.player.crouched,"ceiling blocks standing")
	await shot("shutter")
	await walk(21.57)
	verify(not game.player.crouched and game.course.stage==3,"walk out and stand")
	verify(game.hud.action=="Climb ladder","ladder prompt")
	await shot("ladder_prompt")
	await tick(25)
	key("use")
	await tick(37)
	Input.action_press("forward")
	await tick(58)
	Input.action_release("forward")
	var mid := where()
	await tick(20)
	verify(game.traverse.active and where().distance_to(mid)<.005,"stop mid-climb")
	await shot("ladder")
	Input.action_press("back")
	await tick(23)
	Input.action_release("back")
	verify(where().y<mid.y-.35,"reverse")
	Input.action_press("forward")
	await tick(149)
	Input.action_release("forward")
	verify(game.course.stage==4,"ladder exit")
	await shot("summit")
	await walk(27.0)
	await tick(203)
	verify(game.mode==Session.Mode.RESULTS and game.objective.phase==game.Objective.Phase.COMPLETE,"summit finish")
	var prior := game.Preferences.new()
	prior.path = path
	prior.read()
	verify(game.course.new_best and prior.best_splits==game.course.splits and prior.best_splits.size()==5,"finish saves all five checkpoints")
	print("Splits ms ",prior.best_splits)
	await shot("results")
	await tick(46)
	game.hud.primary.pressed.emit()
	await tick(30)
	verify(game.course!=null and game.course.stage==0 and not game.traverse.active and where().length()<.1,"fresh trial on restart")
	verify(game.course.best==prior.best_splits and game.course.splits.is_empty(),"restart keeps prior best only")
	await shot("retry")
	game.toggle_pause()
	game.hud.menu_button.pressed.emit()
	await tick(3)
	verify(game.mode==Session.Mode.MENU and game.course==null,"trial returns to title")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("ASCENT DONE")
	game.exit_game()
