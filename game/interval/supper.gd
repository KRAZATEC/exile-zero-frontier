extends SubViewportContainer
const Suit = preload("res://actors/player/suit.gd")
const Outfit = preload("res://production/outfit.gd")
const Batch = preload("res://world/batch.gd")
const IDS := [3,5,8,10]
const PART := ["Second cup","Chalk line","A dry place","Porch light"]
const TEXT := [
	["SELA   You heard me?","IRI   Every eleven seconds.","SELA   Good. Now listen to the space in between.","ATLAS   I classified the gaps as an error. Shall I play them back?",
	"SELA   There. Mine is the thin sound. The heavy one is a tram brake on the other side of the water.",
	"SELA   Put your finger on the rim. Feel the second knock? The brake was answering me."],
	["OLAN   Don’t wipe the table just yet. Can you see that line in the chalk?","IRI   It runs right through the salt.","OLAN   That’s the tunnel. Here’s where I held the lift for eleven seconds.","IRI   How did you know how long to wait?",
	"OLAN   I didn’t. I counted the steps of the last man. His left boot had a nail coming loose.",
	"OLAN   See this notch? The cage could take one more person. I kept looking at that empty space."],
	["JUN   You put the plates upside down.","IRI   To keep the dust off.","JUN   We did that too, only the dust was salt. The ferry bell meant it was safe to turn them over.","SELA   Can I ring it?",
	"JUN   Once is enough. There. Now I can eat.",
	"JUN   If we leave the last plate like that, people will know to come in unannounced."],
	["NIMA   I can see our kitchen from the pass.","IRI   Through that much snow?","NIMA   Only when somebody opens the door. It makes a little stripe of gold.","OLAN   We should put something there.",
	"NIMA   A lamp at boot height. People coming off the pass look at their feet.",
	"NIMA   A chair. It takes a while for your hands to work again. I remember standing there for ages."]]
const REPLIES := [["Play both pulses","Listen through the cup"],["Ask about the footsteps","Ask about the lift"],["Ring the bell","Save a place"],["Hang a lamp","Bring a chair"]]
const COLORS := [Color("51c8c5"),Color("eba659"),Color("709ea1"),Color("da594c")]
var crew := {}
var cam := Camera3D.new()
var moment := 0.
var focus := 0
var reduced := false
var lights:Array[Node3D] = []
var stages := 0
var audio := AudioStreamPlayer.new()
var strikes := [0.,.84,2.04,2.88]
var cursor := 0
static func menu(c) -> void:
	if c.book.d.stage!="hub": return
	c.panel("Haven   /   Supper","The table changes as the crew comes home. Sit with a resident to hear their account.",c.dispatch)
	for i in IDS.size():
		if c.book.done(IDS[i]):
			c.ui.choice(c.Book.RESCUE[IDS[i]]+"     /     "+PART[i]+("    •    Replay" if c.book.has("supper."+str(i)) else ""),open.bind(c,i,0))
	c.ui.choice("Back to Dispatch",c.dispatch)
static func open(c,i:int,n:int) -> void:
	if c.book.d.stage!="hub" or not c.book.done(IDS[i]): return
	var key := "supper."+str(i)
	var back := menu.bind(c)
	if n>=4 and not c.book.has(key):
		c.book.fact(key)
		if n==5: c.book.fact(key+".alt")
		c.book.d.log.append(TEXT[i][n])
		c.save_now()
	c.panel(PART[i],"",back)
	var window := new()
	window.custom_minimum_size.y = 228.
	window.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.ui.sheet.add_child(window)
	window.compose(c,i,n)
	var line:String = TEXT[i][n]
	c.ui.copy(line)
	c.radio.read(line)
	if n<3: c.ui.choice("Continue",open.bind(c,i,n+1))
	elif n==3:
		if c.book.has(key): c.ui.choice("Replay your answer",open.bind(c,i,5 if c.book.has(key+".alt") else 4))
		else:
			for j in 2: c.ui.choice(REPLIES[i][j],open.bind(c,i,4+j))
	else: c.ui.choice("Back to the table",back)
	c.ui.choice("Stand up",c.resume)
func compose(c,i:int,n:int) -> void:
	# Each page owns a private 3D world. No campaign actor is teleported.
	reduced = c.feedback.reduced
	focus = i
	stages = n
	stretch = true
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.size = Vector2i(800,228)
	viewport.msaa_3d = Viewport.MSAA_2X
	add_child(viewport)
	var room := Node3D.new()
	viewport.add_child(room)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("163446")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("a2c9e1")
	env.ambient_light_energy = .62
	cam.environment = env
	cam.fov = 25
	room.add_child(cam)
	var fill := DirectionalLight3D.new()
	fill.rotation = Vector3(-.55,.4,0)
	fill.light_color = Color("ffe0b9")
	fill.light_energy = 1.32
	room.add_child(fill)
	var b := Batch.new(room,"Body")
	var dark := Color("192c40")
	var trim := Color("b18a62")
	var white := Color("efddc3")
	b.box(Vector3(0,.43,0),Vector3(5.2,.91,1.3),dark)
	b.box(Vector3(0,.94,0),Vector3(5.34,.13,1.45),trim)
	b.box(Vector3(0,1.01,0),Vector3(5.39,.03,1.48),white)
	for side in [-1.,1.]:
		b.box(Vector3(0,1.93,side*3.),Vector3(12.,4.,.18),dark)
	for k in range(-6,7):
		var p := Vector3(k*.93,1.63,-2.8)
		b.box(p,Vector3(.845,1.7,.12),Color("39637a"))
		for j in 6:
			b.box(p+Vector3(0,.13+j*.127,.1),Vector3(.83,.053,.18),trim)
		b.box(p+Vector3(0,-.49,.1),Vector3(.79,.06,.21),Color("ffc882"))
	for j in IDS.size():
		var x := (j-1.5)*1.09
		var chair := Vector3(x,.77,-1.22)
		b.box(chair,Vector3(.84,1.36,.15),dark)
		b.box(chair+Vector3.UP*.64,Vector3(.84,.12,.17),COLORS[j])
		if not c.book.done(IDS[j]): continue
		var actor := Suit.new()
		room.add_child(actor)
		actor.position = Vector3(x,-.10,-.93)
		actor.rotation.y = PI
		actor.set_palette(["tide","night","haven","ember"][j])
		Outfit.face(actor,(j+1)%4,j)
		actor.aerial.hide()
		crew[j] = actor
		var plate := Vector3(x,1.039,-.26)
		b.ring(plate,.001,.224,COLORS[j],36)
		b.ring(plate+Vector3.UP*.004,.191,.209,dark,36)
		for k in 3:
			b.box(plate+Vector3(.27,.004,k*.018),Vector3(.014,.013,.175),trim)
		var mug := plate+Vector3(-.29,.071,.06)
		for k in 16:
			var r := Basis(Vector3.UP,k*TAU/16.)
			b.box(mug+r.x*.074,Vector3(.012,.15,.031),COLORS[j],r)
		b.beam(mug+Vector3(-.073,.046,0),mug+Vector3(-.116,0,0),.016,dark)
		b.beam(mug+Vector3(-.116,0,0),mug+Vector3(-.073,-.05,0),.016,dark)
	b.finish()
	for j in 2:
		var light := OmniLight3D.new()
		light.light_color = Color("ffb267") if not j else Color("79ddd9")
		light.position = Vector3(-1.5+j*3,2.1,.3)
		light.light_energy = .78
		light.omni_range = 3.6
		room.add_child(light)
		lights.append(light)
	add_child(audio)
	audio.volume_db = linear_to_db(maxf(.00001,c.feedback.volume*.34))
	pose()
func pose() -> void:
	var x := (focus-1.5)*1.09
	var wide := stages in [0,3]
	var shift := 0. if reduced else sin(moment*.51)*.048
	cam.position = Vector3(shift if wide else x*.72+shift,1.69,2.8 if wide else 1.45)
	cam.look_at(Vector3(0. if wide else x,1.32,-.58))
	for j in crew:
		var actor = crew[j]
		actor.hips.position.y = .91+.005*sin(moment*2.8+j)
		actor.head.rotation.y = -.17*(focus-j)
		actor.head.rotation.x = 0. if reduced else .044*sin(3.*moment+j)
		actor._arm(0,.23,1.12)
		actor._arm(1,.34,1.12+(.25*sin(moment*2.6) if j==focus and not reduced else 0.))
func _process(dt:float) -> void:
	if not is_visible_in_tree() or crew.is_empty(): return
	moment += dt
	pose()
	if focus==0 and stages>=4 and cursor<strikes.size() and moment>=strikes[cursor]:
		var side := cursor%2
		audio.stream = preload("res://production/tools1.wav") if side else preload("res://production/servo2.wav")
		audio.pitch_scale = .84 if side else 1.38
		audio.play()
		if not reduced: lights[side].light_energy = 2.1
		cursor += 1
	for light in lights: light.light_energy = move_toward(light.light_energy,.78,dt*4.)

