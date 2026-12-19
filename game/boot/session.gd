extends Node3D

const Route = preload("res://world/route.gd")
const Valley = preload("res://world/valley.gd")
const Explorer = preload("res://actors/player/explorer.gd")
const Rig = preload("res://actors/player/rig.gd")
const Objective = preload("res://core/objective.gd")
const Router = preload("res://core/input_router.gd")
const Display = preload("res://presentation/hud.gd")
const Sound = preload("res://presentation/sound.gd")
const Front = preload("res://presentation/front_end.gd")
const Preferences = preload("res://core/preferences.gd")

const Ascent = preload("res://world/ascent.gd")
const Traverse = preload("res://interaction/traversal.gd")
const ModuleUse = preload("res://interaction/module_use.gd")
var campaign := preload("res://campaign/director.gd").new()
var course: Ascent
var traverse := Traverse.new()
var use := ModuleUse.new()

enum Mode { MENU, INTRO, PLAY, ARRIVED, RESULTS }
var mode := Mode.MENU
var world: Valley
var player: Explorer
var rig: Rig
var objective: Objective
var input := Router.new()
var hud := Display.new()
var sound := Sound.new()
var front := Front.new()
var preferences := Preferences.new()
var preview := Explorer.Suit.new()
var shot := Camera3D.new()
var elapsed := 0.
var walking := 0.
var suspended := false
var exiting := false
var near_module := false
var arrival_time := 0.
var fork_seen := false
var tapped := false
var preview_clock := 0.

func _ready() -> void:
	get_tree().auto_accept_quit = false
	preferences.read()
	_new_level()
	add_child(sound)
	add_child(input)
	add_child(hud)
	add_child(preview)
	add_child(shot)
	input.pause_requested.connect(toggle_pause)
	input.text_requested.connect(_toggle_text)
	hud.pause_requested.connect(toggle_pause)
	hud.restart_requested.connect(restart)
	hud.menu_requested.connect(return_to_menu)
	hud.use_requested.connect(func() -> void: input.use_pressed = true)
	hud.jump_requested.connect(func() -> void: input.jump_pressed = true)
	hud.crouch_requested.connect(func() -> void: input.low = not input.low)
	front.preferences = preferences
	front.preview_changed.connect(preview.set_palette)
	front.launch.connect(begin)
	front.trial_requested.connect(begin_trial)
	front.quit_requested.connect(exit_game)
	front.options_changed.connect(_settings)
	front.skip_requested.connect(_play)
	add_child(front)
	add_child(campaign)
	campaign.setup(self)
	front.campaign_requested.connect(campaign.open_menu)
	_settings()
	_title()

func _exit_tree() -> void:
	if is_instance_valid(world) and not world.is_inside_tree() and not world.get_parent():
		world.free()

func _settings() -> void:
	input.configure(preferences)
	campaign.shortcuts.refresh(preferences.shortcuts)
	sound.set_level(Preferences.VOLUMES[preferences.volume])
	hud.large = preferences.large
	hud.queue_redraw()

func _toggle_text() -> void:
	if mode == Mode.MENU:
		return
	preferences.large = not preferences.large
	preferences.commit()
	_settings()

func _new_level() -> void:
	if world:
		for node in [world,player,rig]:
			remove_child(node)
			node.queue_free()
	course = null
	hud.course = null
	hud.detour = -1
	hud.action = ""
	hud.progress = -1.
	use = ModuleUse.new()
	traverse = Traverse.new()
	world = Valley.new()
	player = Explorer.new()
	rig = Rig.new()
	objective = Objective.new()
	add_child(world)
	add_child(player)
	add_child(rig)
	rig.follow(player.position)
	near_module = false
	suspended = false
	arrival_time = 0.
	elapsed = 0.
	walking = 0.
	tapped = false
	fork_seen = false
	hud.remaining = 0.
	input.low = false

func _title() -> void:
	mode = Mode.MENU
	hud.hide()
	front.show()
	front.open_page(Front.Page.TITLE,5)
	input.reset(true)
	player.hide()
	preview.show()
	preview.position = Route.point(Route.POINTS[0])
	shot.current = true
	shot.fov = 48.
	shot.far = 850.
	_portrait(0.)

func _portrait(dt: float) -> void:
	var locker := front.page == Front.Page.LOCKER
	if not preferences.reduced:
		preview_clock += dt
	var sway := 0. if preferences.reduced else sin(preview_clock*.34)*.018
	var yaw := -1.047 + sway
	var pose := Basis(Vector3.UP,yaw)
	var distance := 2.94 if locker else 1.74
	var aspect := get_viewport().get_visible_rect().size.aspect()
	var side := minf(.68,.235*aspect*.89)*distance
	shot.position = preview.position + pose*Vector3(-side,1.12 if locker else 1.28,distance)
	shot.rotation = Vector3(-.056 if locker else .038,yaw,0.)
	preview.rotation.y = yaw+PI-.96+front.rotation_offset
	preview.hips.rotation.z = sway
	preview.hips.rotation.x = -.035
	preview.arms[0].rotation.x = .14
	preview.arms[1].rotation.x = -.09
	preview.thighs[0].rotation.x = -.125
	preview.thighs[1].rotation.x = .125

func begin_trial() -> void:
	if mode!=Mode.MENU or exiting:
		return
	course = Ascent.new()
	world.add_child(course)
	hud.course = course
	course.best = preferences.best_splits.duplicate()
	var start := course.to_global(Vector3.UP*.045)
	player.reset_at(start,course.YAW)
	player.anchor = start
	rig.yaw = course.YAW
	rig.pitch = -.145
	rig.follow(start)
	_play()

var descent:Node3D
var replay := false
func replay_opening() -> void:
	if mode!=Mode.MENU or campaign.active: return
	campaign.ui.hide()
	front.show()
	replay = true
	begin()
func begin() -> void:
	if mode != Mode.MENU or exiting:
		return
	preview.hide()
	player.suit.set_palette(preferences.suit_id)
	player.show()
	if not preferences.intro and not replay:
		_play()
		return
	mode = Mode.INTRO
	shot.current = true
	descent = preload("res://dawn/descent.gd").new()
	shot.add_child(descent)
	front.open_page(Front.Page.OPENING)
	front.shot_time = 0.
	sound.knock()
	_intro(0.)

func _intro(dt: float) -> void:
	front.shot_time += dt
	descent.sample(front.shot_time,self)
	if front.shot_time>=55.: _play()

func _play() -> void:
	if exiting or mode == Mode.PLAY:
		return
	if is_instance_valid(descent):
		descent.hide()
		descent.queue_free()
		descent = null
		campaign.radio.halt()
	if replay:
		replay = false
		sound.tap.stop()
		_title()
		campaign.open_menu()
		return
	mode = Mode.PLAY
	suspended = false
	sound.mute(false)
	front.hide()
	preview.hide()
	player.show()
	player.suit.set_palette(preferences.suit_id)
	rig.camera.current = true
	hud.modal(false,false,0.,0.)
	hud.show()
	input.reset(false)
	sound.tap.stop()
	if campaign.active and campaign.book.has("beacon.picked") and objective.phase==Objective.Phase.SEEK:
		objective.recover(0.,true)
		world.stations.restore()
		player.suit.payload.show()
		player.reset_at(world.stations.target+Vector3(0,-1.,1.3),rig.yaw)
		rig.follow(player.position)
		hud.announce("Module secured   /   Call the shuttle or follow the lights",4.)
	present()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_inside_tree():
		exit_game()
	elif mode == Mode.INTRO and is_node_ready() and is_instance_valid(input) and input.manage_pointer:
		if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
			suspended = true
			sound.mute(true)
		elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
			suspended = false
			sound.mute(false)

func exit_game() -> void:
	if exiting:
		return
	exiting = true
	suspended = true
	input.reset(true)
	campaign.feedback.cancel()
	campaign.radio.silence()
	sound.stop_all()
	await get_tree().create_timer(.12, true, false, true).timeout
	get_tree().quit()

func toggle_pause() -> void:
	if exiting or mode != Mode.PLAY:
		return
	if use.active:
		use.cancel()
	suspended = not suspended
	input.reset(suspended)
	hud.modal(suspended,false,elapsed,walking)
	sound.mute(suspended)

func restart() -> void:
	if exiting or (not suspended and mode != Mode.RESULTS):
		return
	var retry_trial := course!=null
	if campaign.active:
		campaign.book.d.facts.erase("beacon.picked")
		campaign.save_now()
	_reset()
	mode = Mode.MENU
	if retry_trial:
		begin_trial()
	else:
		_play()

func return_to_menu() -> void:
	if exiting or (not suspended and mode != Mode.RESULTS):
		return
	campaign.active = false
	_reset()
	_title()

func _reset() -> void:
	input.reset(true)
	sound.mute(false)
	sound.relay.stop()
	sound.tap.stop()
	sound.steps.stop()
	_new_level()

func _process(dt: float) -> void:
	if suspended or exiting:
		return
	if mode == Mode.MENU:
		_portrait(dt)
	elif mode == Mode.INTRO:
		_intro(dt)

func _physics_process(delta: float) -> void:
	if suspended or exiting or mode == Mode.MENU or mode == Mode.INTRO or mode == Mode.RESULTS:
		return
	rig.turn(input.consume_look(delta))
	hud.remaining = maxf(0.,hud.remaining-delta)
	if mode == Mode.ARRIVED:
		arrival_time += delta
		rig.follow(player.position,delta)
		player.suit.stride(0.,delta,false,true)
		if arrival_time>=3. or input.use_pressed:
			mode = Mode.RESULTS
			if campaign.active:
				campaign.beacon_done.call_deferred()
				return
			input.reset(true)
			hud.modal(true,true,elapsed,walking)
		present()
		return
	if course and not course.running:
		course.running = input.movement().length_squared()>.001 or input.jump_pressed
	if not course or course.running:
		elapsed += delta
	var old := player.position
	var stick := input.movement()
	var direction := rig.direction(stick)
	var view := Vector3.FORWARD.rotated(Vector3.UP,rig.yaw)
	if course:
		var prior := course.stage
		_trial(delta,stick,view,direction)
		if course.stage>prior and course.running and course.splits.size()>=prior:
			course.checkpoint(elapsed)
			if course.new_best:
				preferences.best_splits = course.splits.duplicate()
				preferences.commit()
	else:
		_expedition(delta,view,direction)
	input.jump_pressed = false
	input.use_pressed = false
	var traveled := old.distance_to(player.position)
	if traveled<1.:
		walking += traveled
	rig.low_offset = move_toward(rig.low_offset,.62 if player.crouched else 0.,delta*5.)
	if traverse.active and traverse.ladder and not rig.climbing:
		rig.climb_yaw = traverse.tag.global_rotation.y+.22
	rig.climbing = traverse.active and traverse.ladder
	rig.follow(player.position-Vector3.UP*player.step_offset,delta)
	player.suit.fade(rig.extension)
	present()

func _motor(direction: Vector3, dt: float, using := false) -> void:
	if player.tick(direction,dt,input.sprinting() and not using,input.low,input.jump_pressed and not using,Input.is_action_pressed("walk") and not using):
		sound.footfall()

func _expedition(dt: float, view: Vector3, direction: Vector3) -> void:
	var station := world.stations
	if campaign.active and objective.phase==Objective.Phase.RETURN and input.use_pressed:
		player.reset_at(Route.point(Route.POINTS[0]),rig.yaw)
		rig.follow(player.position)
		input.use_pressed = false
	var bridge := station.gate.catwalk
	var leg := bridge.guidance(player.position)
	hud.detour = leg if objective.phase==Objective.Phase.SEEK else -1
	if leg==0 and bridge.to_local(player.position).z>31. and not fork_seen and hud.remaining<=0.:
		fork_seen = true
		hud.announce("Straight ahead   /   Service deck          Left   /   Broken Bridge",3.)
	if hud.detour>=0:
		hud.bridge_goal = Route.flat(bridge.target(leg))
		if traverse.active or _start_crossing(bridge,view):
			_travel(dt,input.movement())
			if traverse.interrupted and not traverse.active:
				hud.announce("Traversal canceled",1.2)
			elif not traverse.active:
				sound.signal_tone(false)
			return
	if not tapped and player.position.distance_to(station.target)<10.:
		tapped = true
		sound.knock()
		hud.announce("[ Metallic tap inside the relay ]",2.3)
	var focused := use.focus(player,station,objective,view)
	var interrupt := direction.length_squared()>.02 or input.jump_pressed or input.low
	if use.active and (not focused or interrupt):
		use.cancel()
		hud.announce("Pickup canceled",1.)
	elif input.use_pressed and focused and not use.active and not input.jump_pressed and not input.low:
		use.begin(player,station)
	_motor(use.approach(player,dt) if use.active else direction,dt,use.active)
	focused = use.focus(player,station,objective,view)
	if use.active and not focused:
		use.cancel()
	if use.active and use.contact(player,dt):
		if objective.recover(player.position.distance_to(station.target-Vector3.UP*1.18),focused):
			station.restore()
			if campaign.active:
				campaign.book.fact("beacon.picked")
				campaign.save_now()
			player.suit.payload.show()
			sound.signal_tone(false)
			hud.announce("Signal gate open   /   Follow the cyan lights",4.)
			focused = false
	else:
		use.release_hand(player,dt)
	near_module = focused and not use.active
	if hud.detour>=0:
		hud.action = _crossing_action(bridge,view)
	else:
		hud.action = "Take module" if near_module else ""
		if campaign.active and objective.phase==Objective.Phase.RETURN: hud.action = "Shuttle home"
	hud.progress = clampf(use.reach_time/.32,0.,1.) if use.active else -1.
	if Route.flat(player.position).distance_to(Route.POINTS[0])<=Objective.HOME_RADIUS and player.is_on_floor() and objective.arrive():
		_arrive("Haven is transmitting again")

func _crossing_action(bridge: Node3D, view: Vector3) -> String:
	for tag in bridge.tags:
		var option := traverse.focus(player,tag,view)
		if not option.is_empty():
			return option
	return ""

func _start_crossing(bridge: Node3D,view: Vector3) -> bool:
	if not input.use_pressed:
		return false
	for tag in bridge.tags:
		if traverse.focus(player,tag,view).is_empty():
			continue
		if traverse.begin(player,tag,view):
			sound.footfall()
			input.use_pressed = false
			return true
		hud.announce("Path blocked. Step back and try again.",2.)
	return false

func _travel(dt: float,stick: Vector2) -> void:
	input.low = false
	if traverse.tick(player,dt,-stick.y,input.jump_pressed or (input.use_pressed and traverse.ladder)):
		sound.footfall()
	hud.progress = traverse.progress if traverse.active else -1.
	hud.action = "Let go" if traverse.active and traverse.ladder and not traverse.retreat else ""

func _arrive(line: String) -> void:
	mode = Mode.ARRIVED
	sound.signal_tone(true)
	hud.announce(line,2.8)
	hud.action = ""
	hud.progress = -1.

func _trial(dt: float, stick: Vector2, view: Vector3, direction: Vector3) -> void:
	var stage := course.stage
	var target := course.targets[mini(stage,2)]
	var option := traverse.focus(player,target,view)
	if stage==2 or (stage==4 and option!="Descend"):
		option = ""
	if not traverse.active and input.use_pressed and not option.is_empty():
		if traverse.begin(player,target,view):
			sound.footfall()
			input.use_pressed = false
		else:
			hud.announce("Path blocked. Step back and try again.",2.)
	hud.progress = -1.
	if traverse.active:
		_travel(dt,stick)
		if traverse.active:
			return
		if traverse.interrupted:
			hud.announce("Climb canceled" if traverse.ladder else "Vault canceled",1.35)
		elif traverse.landed and stage!=4:
			course.advance()
			sound.signal_tone(false)
		elif not traverse.landed and stage==4:
			course.stage = 3
	else:
		_motor(direction,dt)
	var pos := course.to_local(player.position)
	var meters := -pos.z
	if stage==2 and meters>=19.45 and player.crouched:
		course.advance()
		sound.signal_tone(false)
	if course.stage==4 and pos.y<course.TOP-.4:
		course.stage = 3
	if course.stage==4 and player.is_on_floor() and player.global_position.distance_to(course.finish.global_position)<1.49:
		course.advance()
		objective.phase = Objective.Phase.COMPLETE
		_arrive("Summit signal online")
		return
	var missed := course.stage<2 and meters>6.65+5.*course.stage
	if missed or absf(pos.x)>3.6 or meters< -4. or (meters>15. and pos.y<.09):
		var d: float = [0.,8.4,12.7,20.5,24.6][course.stage]
		var y := .06 if course.stage<3 else (.58 if course.stage==3 else course.TOP+.04)
		player.reset_at(course.to_global(Vector3(0,y,-d)),course.YAW)
		rig.yaw = course.YAW
		input.low = false
		hud.announce("Use the marked barrier" if missed else "Back on the course",1.4)
	hud.action = option if stage==course.stage else ""

func present() -> void:
	hud.refresh(input,objective,rig,Route.flat(player.position),near_module,elapsed)
