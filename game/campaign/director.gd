extends "res://campaign/gameplay.gd"

var guide := preload("res://campaign/atlas.gd").new()
const Instrument = preload("res://production/instrument.gd")
const Terrain = preload("res://crosswind/terrain.gd")
const OutfitConsole = preload("res://outfitter/console.gd")
const History = preload("res://homeward/history.gd")
const Chart = preload("res://campaign/chart.gd")
func setup(session) -> void:
	menu = self
	host = session
	input = host.input
	input.pause_requested.connect(pause)
	input.text_requested.connect(_atlas_key)
	Input.joy_connection_changed.connect(_pad_changed)
	add_child(feedback)
	add_child(radio)
	radio.init(host,feedback.tracks)
	render_mode = clampi(int(radio.cfg.get_value("player","render_mode",1 if OS.has_feature("mobile") else 0)),0,2)
	apply_quality()
	add_child(ui)
	ui.setup(host,self)
	input.mirror = radio.mirror
	ui.text_scale = [1.,1.5,2.][radio.style]

func _process(dt:float) -> void:
	Terrain.poll()
	if active:
		stream_road()
		radio.tick(dt,self)

func _pad_changed(_device:int,connected:bool) -> void:
	if not connected and playing() and not ui.modal.visible and input.pad:
		input.pad = false
		pause()

func _atlas_key() -> void:
	if playing() and not ui.modal.visible and not (lift and lift.waiting): atlas()

func open_menu() -> void:
	shortcuts.refresh(host.preferences.shortcuts)
	host.front.hide()
	panel("Choose a campaign","Three local profiles   /   Automatic checkpoints   /   Offline",title)
	for i in range(1,4):
		store.slot = i
		var save = store.newest()
		var summary := "New expedition"
		if save:
			var count := 0
			for k in range(1,13):
				if save.done(k): count += 1
			var location:String = Book.ZONES[save.d.roam] if save.d.stage=="roam" else Book.NAMES[save.d.id]
			if save.d.get("mine",false): location = "Breakline"
			if save.d.get("interior",false): location = Vault.NAMES[save.d.roam]
			summary = "%s   •   %d / 12   %s"%[location,count,save.d.ending]
		ui.choice("0%d      %s"%[i,summary],profile.bind(i))
	ui.choice("Sound, speech and display",settings.bind(open_menu))
	ui.choice("Replay opening   /   Descent",host.replay_opening)
	ui.choice("Controls and motion",shortcuts.show_controls.bind(self,open_menu))
	ui.choice("Back to title",title)
	ui.copy("Iri Sen   /   "+host.preferences.suit_id.capitalize()+" suit     •     Change colours in the suit locker.",ui.MINT)

func profile(index:int) -> void:
	store.slot = index
	var saved = store.newest()
	panel("Profile 0%d"%index,store.warning,open_menu)
	if store.newer:
		ui.choice("Back",open_menu)
		return
	if saved:
		ui.choice("Continue   /   "+Book.NAMES[saved.d.id],load_slot.bind(saved))
		var district:int = saved.d.roam if saved.d.stage=="roam" else saved.zone()
		if saved.d.stage in ["hub","load","home","beacon"]: district = 0
		ui.copy(Book.ZONES[district]+"    •    "+saved.d.stage.capitalize()+"    •    "+str(saved.d.get("content","Legacy")),ui.MINT)
		ui.copy("Schema 3    •    Revision %d    •    %s UTC"%[saved.d.revision,str(saved.d.get("timestamp","")).replace("T","  ")],ui.MINT)
		ui.choice("Checkpoint history",History.browse.bind(self,index))
		for key in ["manual","selector"]:
			var previous = store.newest(key)
			if previous and previous.d.get("run","")==saved.d.get("run",""):
				ui.choice("Restore "+("before the final choice" if key=="selector" else "manual save")+"   /   "+Book.NAMES[previous.d.id],load_slot.bind(previous))
		ui.choice("Start over…",new_profile.bind(true))
		ui.choice("Back",open_menu)
	else:
		new_profile(false)

func new_profile(overwrite:bool) -> void:
	panel("New expedition","Replace this profile with a new campaign?" if overwrite else "Your suit carries across missions. Choose your exposure settings.",open_menu)
	if overwrite: ui.choice("Keep this save",open_menu)
	for i in 3:
		ui.choice(["Story   /   Half exposure","Standard   /   Normal exposure","Expedition   /   20% more exposure"][i],start.bind(i))
	if not overwrite: ui.choice("Back",open_menu)

func start(level:int) -> void:
	ui.transcript.clear()
	var fresh := Book.new()
	fresh.d.difficulty = level
	fresh.d.run = str(Time.get_unix_time_from_system())
	if not store.write(fresh):
		panel("Save unavailable","Check free space and try again.",open_menu)
		ui.choice("Back",open_menu)
		return
	load_slot(fresh)

func load_slot(save) -> void:
	discard_road()
	ui.transcript.clear()
	book = save
	climate.stamina = book.d.get("stamina",100.)
	feedback.volume = host.Preferences.VOLUMES[host.preferences.volume]
	feedback.reduced = host.preferences.reduced
	radio.scene_level = feedback.volume
	active = true
	if book.d.id==1:
		ui.hide()
		host.front.show()
		host.begin()
		return
	book.d.o2 = maxf(60.,book.d.o2)
	book.d.power = maxf(50.,book.d.power)
	book.d.dust = 0.
	book.d.heat = 0.
	begin_field()
	if book.d.stage=="home": finish_trip()
	elif book.d.stage=="hub": dispatch()
	else: resume()

func begin_field() -> void:
	host.suspended = true
	host.mode = host.Mode.MENU
	host.hud.hide()
	host.preview.hide()
	host.front.hide()
	host.sound.mute(false)
	host.sound.tap.stop()
	host.sound.relay.stop()
	host.remove_child(host.world)
	player = host.player
	rig = host.rig
	player.suit.set_palette(host.preferences.suit_id)
	apply_saved()
	player.suit.payload.hide()
	player.collision_mask |= 4
	build_zone()

func beacon_done() -> void:
	if not active or not book.intake(): return
	begin_field()
	save_now()
	debrief(1)

func title() -> void:
	discard_road()
	radio.silence()
	if road:
		save_now()
		destroy_zone()
		host.add_child(host.world)
		host._reset()
	active = false
	ui.hide()
	host._title()

func pause() -> void:
	if lift and lift.waiting: lift.cancel(self,"paused")
	if not ui.visible or not is_inside_tree(): return
	if ui.modal.visible:
		if ui.panel_back.is_valid(): ui.panel_back.call()
	elif playing():
		save_now()
		panel("Expedition paused","Profile 0%d     •     %s     /     %s"%[store.slot,Book.ZONES[yard.zone],Book.NAMES[book.d.id]],resume)
		ui.choice("Resume",resume)
		ui.choice("Dispatch and map",dispatch)
		ui.choice("Pack and equipment",pack)
		ui.choice("ATLAS   /   Offline log",atlas)
		ui.choice("Save checkpoint",manual)
		ui.choice("Recover at safe pad",recover_and_resume)
		ui.choice("Sound, speech and display",settings.bind(resume))
		ui.choice("Controls and motion",shortcuts.show_controls.bind(self,resume))
		ui.choice("Recent captions",captions)
		ui.choice("Save and return to title",title)

func captions() -> void:
	panel("Recent captions","Most recent first   /   Current expedition",resume)
	ui.choice("Resume",resume)
	if ui.transcript.is_empty(): ui.copy("No messages yet.")
	for i in range(ui.transcript.size()-1,-1,-1):
		ui.choice(radio.localized(ui.transcript[i]),radio.read.bind(ui.transcript[i]))

var render_mode := 0
const QUALITY := ["Native 100%","Balanced 80%","Performance 70%"]
func apply_quality() -> void:
	var viewport := get_viewport()
	viewport.msaa_3d = Viewport.MSAA_2X if render_mode==0 else Viewport.MSAA_DISABLED
	viewport.scaling_3d_scale = [1.,.8,.7][render_mode]
func cycle_quality(back:Callable,index:int) -> void:
	render_mode = (render_mode+1)%QUALITY.size()
	apply_quality()
	radio.cfg.set_value("player","render_mode",render_mode)
	if radio.ready_audio: radio.cfg.save(radio.PATH)
	settings(back,index)
func settings(back:Callable,focus:=0) -> void:
	panel("Sound and display","Spoken text uses voices installed on this device. Captions stay available.",back)
	ui.choice("Back",back)
	var speech := "Unavailable" if radio.voices.is_empty() and (not radio.spanish or radio.es_voices.is_empty()) else ("On" if radio.enabled else "Off")
	ui.choice("System narration     /     "+speech,mix_option.bind("speech",back,1))
	ui.choice("Night mix     /     "+("On" if radio.night else "Off"),mix_option.bind("night",back,2))
	ui.choice("Text scale     /     "+["100%","150%","200%"][radio.style],mix_option.bind("style",back,3))
	for i in radio.CHANNELS.size():
		var channel:String = radio.CHANNELS[i]
		ui.choice("%s     /     %d%%"%[channel,25*radio.levels[channel]],mix_option.bind(channel,back,4+i))
	ui.choice("Touch movement    /    "+("Right thumb" if input.mirror else "Left thumb"),mix_option.bind("mirror",back,12))
	if not OS.has_feature("mobile") and DisplayServer.get_name()!="headless":
		ui.choice("Display    /    "+("Windowed" if get_window().mode==Window.MODE_WINDOWED else "Fullscreen"),preview_screen.bind(back))
	ui.choice("3D rendering    /    "+QUALITY[render_mode],cycle_quality.bind(back,ui.buttons.size()))
	ui.choice("Mission radio captions    /    "+("Español" if radio.spanish else "English"),mix_option.bind("spanish",back,ui.buttons.size()))
	restore_focus.call_deferred(ui.buttons[focus])
func restore_focus(button:Button) -> void:
	if is_instance_valid(button) and button.is_inside_tree() and button.is_visible_in_tree():
		button.grab_focus()

func mix_option(key:String,back:Callable,index:int) -> void:
	radio.adjust(key)
	input.mirror = radio.mirror
	ui.text_scale = [1.,1.5,2.][radio.style]
	settings(back,index)
	if key=="speech": radio.read("ATLAS   Haven communications online.")

var display_epoch := 0
func preview_screen(back:Callable) -> void:
	var old := get_window().mode
	display_epoch += 1
	var token := display_epoch
	get_window().mode = Window.MODE_FULLSCREEN if old==Window.MODE_WINDOWED else Window.MODE_WINDOWED
	var undo := resolve_screen.bind(old,back,token)
	panel("Keep this display mode?","Previous mode will be restored after 15 seconds.",undo)
	ui.choice("Keep",resolve_screen.bind(get_window().mode,back,token))
	ui.choice("Revert",undo)
	for left in range(15,0,-1):
		if token!=display_epoch: return
		ui.buttons[1].text = "Revert    /    %d s"%left
		await get_tree().create_timer(1.,true,false,true).timeout
	if token==display_epoch: undo.call()
func resolve_screen(mode:Window.Mode,back:Callable,token:int) -> void:
	if token!=display_epoch: return
	display_epoch += 1
	get_window().mode = mode
	settings(back,13)

func manual() -> void:
	save_now()
	var ok := store.write(book,"manual")
	resume()
	ui.note("Saved at last safe pad." if ok else "Could not write manual checkpoint.")

func recover_and_resume() -> void:
	resume()
	recover()

const Network = preload("res://link/network.gd")
func dispatch() -> void:
	if book.d.id!=11: discard_road()
	if quay and quay.riding:
		panel("Water bus","Sailing to "+Quay.NAMES[quay.destination],resume)
		ui.choice("Resume",resume)
		ui.choice("Arrive now",finish_sailing)
		return
	if vault:
		vault.desk(self)
		if lift and not busy: ui.choice("Stop tracking lift" if lift.tracked else "Locate surface lift",lift.toggle.bind(self))
		return
	if Relays.live(book):
		Relays.planner(self)
		return
	var id:int = book.d.id
	if book.d.stage=="roam":
		panel(Book.ZONES[yard.zone],goal(),resume)
		ui.choice("Resume",resume)
		for target_zone in range(1,6):
			if Network.available(self,target_zone):
				ui.choice("District shuttle",Network.menu.bind(self))
				break
		if lift: ui.choice("Stop tracking lift" if lift.tracked else "Locate station lift",lift.toggle.bind(self))
		ui.choice("Return to Haven",abandon)
		if quay:
			var found := quay.next_kite(self)
			if found<5: ui.choice("Stop tracking roof mail" if quay.tracking else "Roof mail   /   Drone   •   %d of 5"%found,quay.toggle.bind(self))
			else: ui.copy("Roof mail delivered   /   Polymer × 2 collected",ui.MINT)
		if yard.zone==4 and book.done(17): ui.choice("Ferry   /   Clinic stop",local_stop.bind(4))
		if yard.zone==5 and book.done(18): ui.choice("Lookout   /   Radio stop",local_stop.bind(5))
		return
	if id!=0:
		panel(Book.NAMES[id],Book.INTRO[id]+"\n"+goal(),resume)
		ui.choice("Resume",resume)
		if book.d.stage=="drive" and book.has("stop"+str(book.zone())) and id!=19:
			ui.choice("Fast travel   /   "+Book.ZONES[book.zone()],fast_travel)
		if book.d.stage=="return": ui.choice("Fast travel   /   Haven",finish_trip)
		if not road.pads.points.is_empty(): ui.choice("Charging network",road.pads.guide.bind(self))
		if id>=13: ui.choice("Leave this call and return to Haven",abandon)
		if id in Book.RESCUE:
			ui.choice("Rescue log   /   "+Passage.status(self),Passage.journal.bind(self))
			if book.d.stage=="return" and not book.has(Passage.key(id)):
				ui.choice("Passenger request   /   "+Passage.DATA[id][0],Passage.offer.bind(self))
		ui.choice("World map   /   Routes",map_chart)
		ui.choice("Rescue operations",Signals.board.bind(self))
		ui.choice("ATLAS   /   Get a hint",atlas)
		ui.choice("Pack",pack)
		return
	var tip := "Choose a signal or explore the yard. M opens dispatch at any time."
	if book.done(4) and "Survey head" not in book.d.modules: tip = "Build the survey head to open Deepcore. The flood route is ready now."
	elif book.done(8) and book.done(6) and not book.available(9) and not book.done(9): tip = "Fit the winter liner and clock relay at the bench to unlock Frost."
	elif book.done(12): tip = book.d.ending+" is online. Remaining calls, archives and freight are open."
	panel("Haven   /   Dispatch",tip,resume)
	for mission in range(2,13):
		if book.available(mission):
			ui.choice("M%02d     %s     /     %s"%[mission,Book.NAMES[mission],Book.ZONES[Book.ZONE[mission]]],brief.bind(mission))
	if book.d.has("watch_call"):
		var pinned:int = book.d.watch_call
		ui.choice("Pinned   /   "+Signals.SUBJECT[pinned]+"   •   "+Signals.state(self,pinned),Signals.detail.bind(self,pinned))
	ui.choice("Rescue operations",Signals.board.bind(self))
	ui.choice("Workshop   /   Fabricate and service",bench)
	ui.choice("World map   /   Routes",map_chart)
	ui.choice("Side calls and free travel",calls)
	ui.choice("Suit mirror and field kit",wardrobe)
	ui.choice("Residents and archives",roster)
	ui.choice("Inside Nacre   /   Stations   •   %d of 5"%Vault.complete(book),Vault.list.bind(self))
	if book.done(3): ui.choice("Supper   /   Sit with the crew",Supper.menu.bind(self))
	if book.has("stop3"): ui.choice("Deepcore   /   Breakline gallery",Gallery.enter.bind(self))
	ui.choice("Explore Haven",resume)
	if book.done(12):
		ui.choice("Replay the final transmission",Voices.epilogue.bind(self))
		ui.choice("Credits",credits)

func map_chart() -> void:
	panel("Nacre   /   World map","Select a stop for travel details. Drag to pan and scroll or pinch to zoom.",dispatch)
	var view := Chart.new()
	view.init(book,yard.zone)
	ui.sheet.add_child(view)
	view.selected.connect(route_detail)
	ui.choice("Back to dispatch",dispatch)
	for i in 6: ui.choice(Book.ZONES[i],route_detail.bind(i))

func route_detail(z:int) -> void:
	Terrain.request(z,book.d.seed)
	var stop:bool = book.has("stop"+str(z)) or z==0
	var desc:String = ["Central yard","Restore Haven power","Receive the Iron tower signal","Complete Last Tram and fit a survey head","Restore the Echo junction","Install winter liner and clock relay"][z]
	panel(Book.ZONES[z],"Safe landing registered" if stop else desc,map_chart)
	for id in Signals.SOS:
		if Signals.known(book,id) and Book.ZONE[id]==z:
			ui.choice(Signals.SUBJECT[id]+"   /   "+Signals.state(self,id)+"   •   "+Signals.evidence(self,id),Signals.detail.bind(self,id))
	if Network.available(self,z): ui.choice("District shuttle",Network.preview.bind(self,z))
	if stop and book.d.stage=="hub" and z!=0:
		ui.choice("Revisit",roam.bind(z))
		ui.choice("Relay circuit    /    %d of 4 restored"%Relays.count(book,z),survey.bind(z))
	if book.d.stage=="roam" and z==0: ui.choice("Return to Haven",abandon)
	if book.d.stage=="return" and z==0: ui.choice("Return to Haven",finish_trip)
	if book.d.stage=="drive" and stop and z==book.zone() and book.d.id!=19: ui.choice("Fast travel",fast_travel)
	if book.d.id==0 and yard.zone==0:
		for mission in range(2,Book.PLAN.size()):
			if book.available(mission) and Book.ZONE[mission]==z: ui.choice(Book.NAMES[mission],brief.bind(mission))
	ui.choice("Map",map_chart)
	ui.choice("Resume",resume)

func calls() -> void:
	panel("Local signals","Detours remain available after the broadcast.",dispatch)
	for mission in range(20,24):
		if book.available(mission): ui.choice(Book.RESCUE[Signals.ROSTER[mission-20]]+"   /   "+Book.NAMES[mission],brief.bind(mission))
	for id in range(13,20):
		if book.available(id):
			var label := "S%02d     "%(id-12) if id!=19 else ("Best   %.1f s     "%book.d.best if book.d.best>0 else "Timed     ")
			ui.choice(label+Book.NAMES[id]+"     /     "+Book.ZONES[Book.ZONE[id]],brief.bind(id))
	for z in range(1,6):
		if book.has("stop"+str(z)):
			ui.choice("Revisit   /   "+Book.ZONES[z],roam.bind(z))
			ui.choice("Relay circuit   /   "+Book.ZONES[z]+"   •   %d of 4"%Relays.count(book,z),survey.bind(z))
	ui.choice("Dispatch",dispatch)

func survey(z:int) -> void:
	if book.d.stage!="hub" or not book.has("stop"+str(z)): return
	book.d.stage = "roam"
	book.d.roam = z
	book.d.survey = true
	build_zone()
	save_now()
	resume()
	ui.note("Drive between the paired posts. Stop at the ring and walk to the terminal.",6.)
func roam(z:int) -> void:
	book.d.erase("survey")
	book.d.id = 0
	book.d.stage = "roam"
	book.d.roam = z
	build_zone()
	resume()
	Network.arrival(self,z)

func finish_sailing() -> void:
	if not quay or not quay.riding: return
	resume()
	quay.land(self,quay.destination,true)
func local_stop(z:int) -> void:
	if book.d.stage!="roam" or z!=yard.zone or z not in [4,5] or not book.done(z+13): return
	drone.dock()
	stand(yard.position+(Vector3(4,.12,-25) if z==4 else Vector3(-4,.12,-29)))
	resume()
	ui.note("Stop reached   /   Recover to return to the rover")
func brief(id:int) -> void:
	anticipate(Book.ZONE[id])
	panel(Book.NAMES[id],Book.INTRO[id],dispatch)
	radio.read(Book.INTRO[id])
	if id==3:
		ui.copy("Both roads lead to the clinic. Follow the amber posts on the left for higher ground. Stay straight for the wet crossing.",ui.MINT)
		ui.choice("Spillway    /    Early roof signal, wet metal",echo_route.bind(false))
		ui.choice("Ridge    /    Raised track, better grip",echo_route.bind(true))
	else:
		ui.choice("Accept   /   "+Book.ZONES[Book.ZONE[id]],launch.bind(id))
		if shuttle_available(id): ui.choice("Accept and take shuttle   /   Skip drive",shuttle.bind(id))
	ui.choice("Back",dispatch)

func shuttle_available(id:int) -> bool:
	return book.d.stage=="hub" and book.available(id) and id not in [2,3,19] and Book.ZONE[id]>0 and book.has("stop"+str(Book.ZONE[id]))
func shuttle(id:int) -> void:
	if not shuttle_available(id): return
	launch(id)
	if book.d.id==id and not save_error: fast_travel()

func echo_route(high:bool) -> void:
	if not book.available(3) or book.d.stage!="hub": return
	book.d.high_route = high
	launch(3)
func launch(id:int) -> void:
	if not book.accept(id): return
	book.d.log.append(Book.INTRO[id])
	if id==12: book.d.ending = ""
	book.d.patched = false
	save_now()
	build_zone()
	resume()
	ui.note("Snow tyres fitted on loan." if id==9 and book.has("loan") else "Route loaded   /   "+Book.NAMES[id])

var transit := preload("res://crosswind/transit.gd").new()
func fast_travel() -> void:
	transit.travel(self)

func abandon() -> void:
	book.d.erase("lift_park")
	book.d.erase("landing")
	book.d.erase("mine")
	book.d.erase("interior")
	book.d.erase("survey")
	book.d.id = 0
	book.d.stage = "hub"
	book.d.step = 0
	build_zone()
	save_now()
	dispatch()

func finish_trip() -> void:
	var id:int = book.d.id
	if not book.intake(): return
	book.d.erase("landing")
	book.d.log.append(Book.OUT[id])
	book.d.drone = 100.
	if "Battery" in book.d.modules: book.d.charge = 140.
	build_zone()
	save_now()
	if id==12: Voices.epilogue(self)
	else: debrief(id)

func debrief(id:int) -> void:
	var line:String = Book.OUT[id]
	if id==12:
		line = ("RIDGE    A high workshop overlooks the ferry lights." if book.d.ending=="Ridge" else "QUAY    Apartment windows shine across the drained basin.")+"\n"+line
	if id==19: line += "    %.1f s     /     Best %.1f s"%[book.d.timer,book.d.best]
	panel("Haven   /   "+Book.NAMES[id],line,dispatch)
	radio.read(line)
	ui.choice("Dispatch",dispatch)
	if id==12: ui.choice("Hear the final transmission",Voices.epilogue.bind(self))
	if id in [4,6,8]: ui.choice("Visit the workshop",bench)
	ui.choice("Walk through Haven",resume)
	if id in Book.RESCUE: ui.choice("Supper   /   "+Book.RESCUE[id],Supper.open.bind(self,Supper.IDS.find(id),0))
	if id==12: ui.choice("Credits",credits)
	host.sound.signal_tone(true)

func credits() -> void:
	preload("res://outfitter/credits.gd").new().show_roll(self)

func bench() -> void:
	panel("Workshop","Reserved story stock is protected. Select a blueprint to review costs.",dispatch)
	var i := 0
	for name in Book.COST:
		if name not in book.d.modules: ui.choice(name+"    /    "+Book.EFFECT[i],quote.bind(name))
		i += 1
	ui.choice("Rover bay   /   Change modules",bay)
	ui.choice("Free service and rest until clear",service)
	ui.choice("Dispatch",dispatch)

const PARTS = ["Brace","Long struts","Battery","Winch","Scanner","Fast dock","Cutter cradle","Repair kit"]
const SUPPLY := [1,1,5,2,3,5,3,4]
const DETAILS = ["+80 kg capacity, +40 kg mass","+6 cm suspension travel","140 charge at service","Recall to a nearby road anchor","Extended deposit signal","Double drone recharge","Free cutting energy","Repair 30 condition once per outing"]
func bay() -> void:
	panel("Rover bay","Fitted parts remain installed until removed. New parts need two alloy and matching salvage. The cradle and repair kit share one socket.\nMass   %d kg    /    Capacity   %d kg"%[car.mass,car.capacity()],bench)
	for i in PARTS.size():
		var part:String = PARTS[i]
		var status := "Remove" if part in book.d.modules else ("Fit" if book.has("owned"+part) else "Build")
		ui.choice(status+"   /   "+part+"   •   "+DETAILS[i],part_preview.bind(i))
	ui.choice("Workshop",bench)
func part_preview(i:int) -> void:
	var part:String = PARTS[i]
	var cost := 0 if book.has("owned"+part) or part in book.d.modules else 2
	var district:int = SUPPLY[i]
	var material:String = Book.DROP[district]
	var have := int(book.d.stock.get(material,0))
	var stock := "Already owned   /   Free to refit"
	if cost:
		stock = "Alloy   %d → %d     •     %s   %d → %d\nSalvage route   /   %s"%[book.d.stock.Alloy,book.d.stock.Alloy-cost,material,have,have-1,Book.ZONES[district]]
	panel(part,OutfitConsole.compare(self,i)+"\n\n"+stock,bay)
	if cost<=book.d.stock.Alloy and (cost==0 or have>0):
		ui.choice("Remove" if part in book.d.modules else "Confirm installation",fit.bind(part,cost,book.d.revision))
	else: ui.copy("Revisit the district through Local signals. Read the archive and recover the marked crate.",ui.GOLD)
	ui.choice("Back",bay)
func fit(part:String,cost:int,rev:int) -> void:
	if book.d.revision!=rev or book.d.stage!="hub" or part not in PARTS: return
	var supply:String = Book.DROP[SUPPLY[PARTS.find(part)]]
	var owned:bool = book.has("owned"+part) or part in book.d.modules
	if cost!=(0 if owned else 2) or book.d.stock.Alloy<cost or (cost and book.d.stock.get(supply,0)<1): return
	var old := OutfitConsole.snapshot(self)
	if part in book.d.modules:
		book.fact("owned"+part)
		book.d.modules.erase(part)
	else:
		if part=="Repair kit": book.d.modules.erase("Cutter cradle")
		if part=="Cutter cradle": book.d.modules.erase("Repair kit")
		if cost>0: book.give(supply,-1)
		book.give("Alloy",-cost)
		book.fact("owned"+part)
		book.d.modules.append(part)
	manifest()
	car.charge = 140. if "Battery" in book.d.modules else 100.
	if OutfitConsole.persist(self,old,bay): bay()
func service() -> void:
	book.service()
	car.charge = 140. if "Battery" in book.d.modules else 100.
	car.wear = 100.
	book.d.day = fposmod(book.d.day+345.-book.d.front,2160.)
	book.d.front = 0.
	book.d.erase("fronts")
	book.d.erase("weather_zone")
	save_now()
	dispatch()

func quote(name:String) -> void:
	var desc:String = Book.EFFECT[Book.COST.keys().find(name)]
	var source:String = ["Sela   /   M03 sample and M04 tram","Jun   /   M08 motor","Olan   /   M06 lab","Iron   /   M02","Salvage","Deepcore archive","Flood archive","Iron archive"][Book.COST.keys().find(name)]
	panel(name,desc+"\n"+source+"\n\nStock after fabrication\n"+book.quote(name),bench)
	var missing := PackedStringArray()
	for resource in Book.COST[name]:
		var shortfall:int = Book.COST[name][resource]-book.d.stock.get(resource,0)
		if shortfall>0: missing.append("%d × %s   /   %s"%[shortfall,resource,OutfitConsole.ORIGIN.get(resource,"District salvage")])
	if not missing.is_empty(): ui.copy("Missing\n"+"\n".join(missing),ui.GOLD)
	elif name=="Field patch" and book.d.wear<=0.: ui.copy("The rover is already at full condition.",ui.MINT)
	elif name not in book.d.modules: ui.choice("Fabricate and fit",fabricate.bind(name,book.d.revision))
	ui.choice("Back",bench)

func fabricate(name:String,rev:int) -> void:
	if book.d.stage!="hub" or rev!=book.d.revision: return
	var old := OutfitConsole.snapshot(self)
	if book.craft(name,rev):
		car.wear = 100.-book.d.wear
		manifest()
		if OutfitConsole.persist(self,old,bench): bench()
	else:
		panel(name,"Insufficient materials, equipment already installed or no repairs required.",bench)
		ui.choice("Workshop",bench)

func pack() -> void:
	OutfitConsole.section(self,0)

func field_patch(rev:int) -> void:
	if rev!=book.d.revision or car.wear>=100. or (not driving and player.position.distance_to(car.position)>=5.): return
	if book.d.stock.get("Wire",0)<1 or book.d.stock.get("Alloy",0)<1:
		panel("Field patch","Requires 1 ordinary wire and 1 alloy. Starred wire is reserved.",pack)
		ui.choice("Back",pack)
		return
	var old := OutfitConsole.snapshot(self)
	book.give("Wire",-1)
	book.give("Alloy",-1)
	car.wear = minf(100.,car.wear+30.)
	if OutfitConsole.persist(self,old,pack): pack()

const KITS = ["Engineering","Survey","Rescue"]
var draft := {}
func wardrobe() -> void:
	draft = book.d.get("outfit",{"suit":host.preferences.suit_id,"visor":0,"kit":0,"call":"Iri","patch":0}).duplicate()
	for key in ["face","hair","helmet"]:
		if not draft.has(key): draft[key] = 0
	appearance()

func appearance() -> void:
	panel("Suit mirror   /   Iri Sen","Choose a shell, visor and field kit. Story tools are always available.",dispatch)
	var stage := SubViewportContainer.new()
	stage.custom_minimum_size.y = 190
	stage.stretch = true
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.sheet.add_child(stage)
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	stage.add_child(view)
	var actor := preload("res://actors/player/suit.gd").new()
	view.add_child(actor)
	actor.rotation.y = PI-.38
	actor.set_palette(draft.suit)
	actor.visor.set_shader_parameter("tint",host.Preferences.GLASS[int(draft.visor)])
	preload("res://production/outfit.gd").face(actor,draft.face if draft.helmet==1 else -1,draft.hair)
	var face := Camera3D.new()
	view.add_child(face)
	face.position = Vector3(0,1.43,1.6)
	face.fov = 39. if draft.helmet==0 else 23.
	if draft.helmet==1: face.position.y = 1.59
	var key := DirectionalLight3D.new()
	view.add_child(key)
	key.rotation_degrees = Vector3(-32,-32,0)
	key.light_energy = 1.35
	var fill := DirectionalLight3D.new()
	view.add_child(fill)
	fill.rotation_degrees = Vector3(5,46,0)
	fill.light_energy = .6
	var callsign := LineEdit.new()
	callsign.text = draft["call"]
	callsign.max_length = 14
	callsign.placeholder_text = "Callsign"
	callsign.custom_minimum_size.y = 48.
	callsign.add_theme_font_size_override("font_size",20)
	callsign.text_changed.connect(func(value:String): draft["call"] = value)
	ui.sheet.add_child(callsign)
	ui.choice("Shell    /    "+host.Preferences.SUIT_NAMES[host.Preferences.SUITS.find(draft.suit)],cycle.bind("suit",4))
	ui.choice("Visor    /    "+["Copper","Teal","Indigo","Violet"][draft.visor],cycle.bind("visor",4))
	ui.choice("Field kit    /    "+KITS[draft.kit]+"    •    "+["Faster cutting","Longer scan range","Faster bracelet lock"][draft.kit],cycle.bind("kit",3))
	ui.choice("Patch    /    "+["Fork","Pulse","Ridge"][draft.patch],cycle.bind("patch",3))
	ui.choice("Haven helmet    /    "+("On" if draft.helmet==0 else "Off"),cycle.bind("helmet",2))
	ui.choice("Face    /    Preset "+str(draft.face+1),cycle.bind("face",4))
	ui.choice("Hair    /    "+["Side part","Knot","Curls","Bob"][draft.hair],cycle.bind("hair",4))
	ui.choice("Apply",apply_look)
	ui.choice("Cancel",dispatch)

func cycle(key:String,count:int) -> void:
	if key in ["face","hair"]: draft.helmet = 1
	if key=="suit":
		draft.suit = host.Preferences.SUITS[(host.Preferences.SUITS.find(draft.suit)+1)%count]
	else: draft[key] = (int(draft[key])+1)%count
	appearance()

func apply_look() -> void:
	if str(draft.get("call","")).strip_edges()=="": draft["call"] = "Iri"
	book.d.outfit = draft.duplicate()
	helm()
	apply_saved()
	save_now()
	dispatch()

func apply_saved() -> void:
	if not book.d.has("outfit"): return
	var outfit:Dictionary = book.d.outfit
	player.suit.set_palette(outfit.suit)
	player.suit.visor.set_shader_parameter("tint",host.Preferences.GLASS[int(outfit.visor)])
	var patch = player.suit.hips.get_node_or_null("Insignia")
	if not patch:
		patch = Label3D.new()
		patch.name = "Insignia"
		patch.font_size = 36
		patch.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
		patch.pixel_size = .0025
		patch.position = Vector3(0,.36,.39)
		player.suit.hips.add_child(patch)
	patch.text = ["Y","II","Λ"][int(outfit.patch)]
	patch.modulate = host.Preferences.ACCENTS[host.Preferences.SUITS.find(outfit.suit)]

func roster() -> void:
	panel("Haven residents","Select a resident for field notes.",dispatch)
	for id in Book.RESCUE:
		if book.done(id):
			ui.choice(Book.RESCUE[id]+"   /   "+{3:"Signal analysis",5:"Clock isolation",8:"Clinic",10:"Radio"}[id],resident.bind(id))
	for z in range(1,6):
		if book.has("archive"+str(z)): ui.copy(Book.ZONES[z]+"    /    "+ARCHIVES[z],ui.MINT)
	ui.choice("Back",dispatch)

func resident(id:int) -> void:
	panel(Book.RESCUE[id],Book.OUT[id]+"\n\n"+{3:"Research   /   Survey head     •     Ghost Fare",5:"Research   /   Clock relay     •     Aftershift",8:"Research   /   Winter liner     •     Letters Afloat",10:"Radio archive     •     Clear Skies"}[id],roster)
	var work := 20+Signals.ROSTER.find(id)
	if book.available(work): ui.choice("Field request   /   "+Book.NAMES[work],brief.bind(work))
	ui.choice("Talk to "+Book.RESCUE[id],Voices.talk.bind(self,id,roster))
	ui.choice(("Replay   /   " if book.has(Passage.key(id)) else "Send a message   /   ")+Passage.DATA[id][0],Passage.listen.bind(self,id))
	ui.choice("Local signals",calls)
	ui.choice("Back",roster)

func atlas(intent:=0) -> void:
	var key := action()
	var hint := "The amber diamond marks your next action. Get close and use the indicated control."
	if book.d.stage=="drive": hint = "Follow the amber tracks. Brake on the ring and leave the rover when stationary."
	if book.d.stage=="return": hint = "Use recovery to face Haven. Drive through the return lights or open Dispatch for fast travel."
	if book.d.stage=="roam": hint = "Read the kiosk and follow the diamond to a salvage crate. Dispatch returns you to Haven."
	if vault: hint = vault.hint(self)
	if quay and quay.ready_line(self): hint = "Find a green ring on the west edge of the causeway. Wait for the boat and use the landing. Bring Jun within five metres."
	if quay and quay.tracking: hint = "The kites are nine to ten metres up along the west edge. Rise above the basket cables, stop near the diamond and pulse."
	if key in ["scan","drop"]: hint = "Launch the drone outside the canopy. Aim over the gold hatch, pulse to locate, then stop below three metres to drop aid. The wired link left of the canopy can do either action."
	if key=="drop" and book.d.id==3: hint = "Give Sela warmth now for a faster escort, or light the service rail first for safe passage. Both actions remain available."
	if key=="door": hint = "Wait for the iris to turn away or activate the service light on the left."
	if key.begins_with("cut"): hint = "Work left to right. Each blue fracture has a separate clearance test. Manual operation is always available."
	if key=="align": hint = "Subtract each earlier time from the next one. The two differences match."
	if key=="board": hint = "Stay within nine metres of your passenger. Stop at the rover and wait for them to catch up."
	var names := PackedStringArray()
	for id in Book.RESCUE:
		if book.done(id): names.append(Book.RESCUE[id])
	var rescue := "Home   /   "+(", ".join(names) if names else "No residents registered yet")
	if book.d.id in Book.RESCUE:
		rescue += "\n"+Book.RESCUE[book.d.id]+"   /   "+("Aboard" if book.d.stage=="return" else ("Following" if following else goal()))
	var discovery := "Inspect archive kiosks on return visits."
	for z in range(1,6):
		if book.has("archive"+str(z)): discovery += "\n"+Book.ZONES[z]+"   /   "+ARCHIVES[z]
	var advice := ["Current task   /   "+goal(),hint,"Use Q on foot to launch, F to scan, Space to rise, Ctrl to descend. Park before changing seats. Recovery preserves your cargo.","The workshop shows fabrication costs. Starred wire is reserved. Revisit archive kiosks for salvage.",rescue,["Rest at service to clear a storm.","Avoid dust in sand fronts.","The service light stops inspection.","Return to the air bay when oxygen is low.","Stay on the green causeway.","The liner reduces cold. Shelter at the rover."][yard.zone],discovery]
	if book.d.id in Book.RESCUE: advice[4] = Passage.status(self)+"\n"+rescue
	if Passage.active(self): advice[1] = "Park between the lamps. Walk to the tower beside the road and use the console. You can also send this message at Haven."
	if vault is Gallery: advice[2] = vault.hint(self)
	elif vault: advice[2] = "Drone docked. Use Hint for the next ramp. Each completed deck saves independently."
	elif drone.visible: advice[2] = "Charge %d%%   /   Return reserve %d%%. Recall returns control to the %s."%[drone.battery,ceili(drone.reserve),"rover" if rover_link else "suit"]
	advice[3] = "Alloy   %d     •     Wire   %d     •     Polymer   %d\n"%[book.d.stock.get("Alloy",0),book.d.stock.get("Wire",0),book.d.stock.get("Polymer",0)]+advice[3]
	if driving and not road.pads.points.is_empty():
		advice[2] = "Rover   /   %d charge. Stop on a blue ring east of the road for a full charge. Dispatch lists distances and recordings."%car.charge
	if book.d.id>=20 and book.d.stage=="field": advice[1] = Station.hint(self)
	advice[4] = Signals.summary(self)+"\n"+rescue
	panel("ATLAS   /   Offline",advice[intent],resume)
	if intent==4: ui.choice("Rescue operations",Signals.board.bind(self))
	ui.copy("Evidence   /   "+Book.ZONES[yard.zone]+"     •     "+Book.NAMES[book.d.id]+"     •     Checkpoint "+str(book.d.revision),ui.MINT)
	var query := LineEdit.new()
	query.placeholder_text = "Ask about a route, resource or rescue"
	query.max_length = 240
	query.custom_minimum_size.y = 50.
	query.add_theme_font_size_override("font_size",20)
	ui.sheet.add_child(query)
	query.text_submitted.connect(func(question:String): atlas(guide.classify(question)))
	ui.choice("Resume",resume)
	ui.choice("Dispatch",dispatch)
	for i in guide.INTENTS.size(): ui.choice(guide.INTENTS[i],atlas.bind(i))
	for i in range(book.d.log.size()-1,-1,-1): ui.choice(radio.localized(book.d.log[i]),radio.read.bind(book.d.log[i]))

func selector() -> void:
	store.write(book,"selector")
	panel("Last working pump","Both routes preserve all residents and safe passage. A checkpoint has been made before this decision.",resume)
	ui.choice("Ridge   /   High workshop and ferry network",preview.bind("Ridge"))
	ui.choice("Quay   /   Drain the lower basin and light the apartments",preview.bind("Quay"))
	ui.choice("Step away",resume)
func preview(choice:String) -> void:
	panel("Forecast   /   "+choice,"The high workshop stays powered. Ferries keep the clinic connected." if choice=="Ridge" else "The basin drains. The tram serves the lower apartments and clinic.",selector)
	ui.sheet.add_child(Instrument.new(choice))
	ui.choice("Assign pump to "+choice,confirm.bind(choice))
	ui.choice("Compare",selector)
func confirm(choice:String) -> void:
	if action()!="selector": return
	book.d.ending = choice
	resume()
	advance("selector")
	build_zone()

func alignment() -> void:
	panel("Lab   /   Oscillograph","Match the markers to the pulses at 3, 14 and 25 seconds.",resume)
	var scope := Instrument.new()
	ui.sheet.add_child(scope)
	for seconds in [7,11,14,22]:
		var button := ui.choice("%d seconds"%seconds,tune.bind(seconds))
		button.focus_entered.connect(scope.select.bind(seconds))
	scope.select(7)
func tune(seconds:int) -> void:
	if seconds==11:
		resume()
		advance("align")
	else:
		panel("Phase mismatch","Your %d second markers miss a pulse. Compare the gaps between adjacent peaks."%seconds,alignment)
		ui.sheet.add_child(Instrument.new("",seconds))
		ui.choice("Try again",alignment)
