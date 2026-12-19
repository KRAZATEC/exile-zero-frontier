extends Node3D

const Batch = preload("res://world/batch.gd")
const NAMES := ["","The counterweight","Last tram exchange","Deepcore air shaft","Saltwater works","Polar observatory"]
const TASK := ["","Balance the lift","Play the reply","Route the air","Move the water","Point the lens"]
const ACCENT := [Color.WHITE,Color("ff9347"),Color("e695e8"),Color("ffc45d"),Color("55e3ce"),Color("89c2ff")]
const SLATE := Color("304457")
const INK := Color("132430")
const STEEL := Color("8b9ea7")
const MILK := Color("e9e4cf")
const LIVE := Color("63ffdf")
const LOG := [
	[],
	["A pay slip, folded into a wedge. Someone used it to keep the switch closed.",
	"Foreman’s book. Eleven empty cars came up before the first one carried a passenger.",
	"TEV   They paid us by the ton. I put my own weight in the book and brought up my brother."],
	["Two bells in the public hall. The brass one is polished smooth. The smaller one is almost black.",
	"A strip of punched paper winds around the spindle. These are door numbers.",
	"SELA   I took a bell off my bicycle and tied it to the line. That small, bright sound at the end is me."],
	["An arrow scratched into the intake points back towards the shift cages.",
	"With both fans turning you can hear a third rhythm in the duct.",
	"OLAN   We kept the children counting between taps. At eleven we started over. They thought it was a game."],
	["A patch of dried salt outlines a cot on the inspection platform.",
	"Someone divided the measuring rod into days. The last seven scratches are very close together.",
	"JUN   It took a week to get the water down a handspan. When I woke up, my slippers were still side by side."],
	["The log begins with a sketch of the flood wall, seen through a break in the snow.",
	"A second set of coordinates follows the tram, not the stars.",
	"NIMA   I saw each window light up. I thought if I stood still enough I could keep them all in view."]]
const FINAL := "IRI   I signed for eleven seconds of silence. I have five recordings of what people did with them. I want their names on the first page."
const TONES := ["LHL","HLLH","HLHHL"]
const DIAL := ["North","North-east","East","South-east","South","South-west","West","North-west"]
const CLUE := ["Face east, then turn one eighth towards the south.","Start at south-west. Turn a quarter clockwise.","Take the opposite of north-west, then turn three eighths clockwise."]
const POS := [Vector3(-4,0,12),Vector3(0,4,-12),Vector3(3,8,12)]
var zone := 0
var stage := 0
var mirror := 1.
var lit:Array[Node3D] = []
var motors:Array[Node3D] = []
var state := 0
var sequence := ""
var turns := 0
var water := [8,0,0]
var message := ""
var timer := 0.
var finish := ShaderMaterial.new()
var tracked:Node3D
var audio:AudioStreamPlayer
var notes:Array[AudioStreamWAV] = []

static func count(book,z:int) -> int:
	for i in 3:
		if not book.has("shaft.%d.%d"%[z,i]): return i
	return 3
static func complete(book) -> int:
	var n := 0
	for z in range(1,6):
		if count(book,z)==3: n += 1
	return n
static func list(c) -> void:
	c.panel("Inside Nacre   /   %d of 5"%complete(c.book),"Restore the three decks of each station. Register a district stop to unlock its entrance. Every deck saves separately.",c.dispatch)
	for z in range(1,6):
		var title:String = c.Book.ZONES[z]+"   /   "+NAMES[z]
		if c.book.has("stop"+str(z)):
			c.ui.choice(title+"    •    %d/3"%count(c.book,z),enter.bind(c,z))
		else: c.ui.copy(title+"    •    Awaiting stop",c.ui.MINT)
	if complete(c.book)==5: c.ui.choice("Listen to Iri’s dedication",dedicate.bind(c))
	c.ui.choice("Dispatch",c.dispatch)
static func dedicate(c) -> void:
	c.panel("The names on the first page",FINAL,list.bind(c))
	c.ui.choice("Back",list.bind(c))
	c.radio.read(FINAL)
static func enter(c,z:int) -> void:
	if c.book.d.stage!="hub" or z<1 or z>5 or not c.book.has("stop"+str(z)): return
	c.book.d.erase("survey")
	c.book.d.stage = "roam"
	c.book.d.roam = z
	c.book.d.interior = true
	c.build_zone()
	c.save_now()
	c.resume()
	c.ui.note(NAMES[z]+"   /   Use the marked consoles. Use Hint for directions.",5.)

func setup(c,staged:=false) -> void:
	tracked = c.player
	zone = c.yard.zone
	mirror = -1. if zone%2==0 else 1.
	stage = count(c.book,zone)
	position = c.yard.position+Vector3.UP*44.
	# The vault owns the only visible geometry inside the sealed structure.
	# Leave the district physics intact for vehicle and checkpoint ownership.
	if not staged:
		c.yard.guide.reparent(self)
		for exterior in c.road.get_children():
			if exterior is Node3D and exterior!=self: exterior.hide()
		c.yard.sun.light_energy = 0.
		c.yard.env.ambient_light_energy = .54
		c.yard.env.fog_density = .009
		c.yard.env.fog_light_color = Color("436987")
	audio = AudioStreamPlayer.new()
	add_child(audio)
	for pitch in [392.,587.33]:
		var samples := PackedByteArray()
		samples.resize(13230)
		for i in 6615:
			var t := i/22050.
			var wave := sin(pitch*t*TAU)+.18*sin(pitch*2.01*t*TAU)
			samples.encode_s16(i*2,int(wave*14000.*minf(t*120.,1.)*exp(-17.*t)))
		var clip := AudioStreamWAV.new()
		clip.format = AudioStreamWAV.FORMAT_16_BITS
		clip.mix_rate = 22050
		clip.data = samples
		notes.append(clip)
	build()
	reset()

func loc(i:int) -> Vector3:
	return POS[i]*Vector3(mirror,1,1)
func goal() -> String:
	if stage==3: return "Station restored   /   Dispatch for Haven"
	return "Deck %d   /   "%(stage+1)+TASK[zone]
func target() -> Vector3:
	return global_position+loc(mini(2,stage))
func landing() -> Vector3:
	return global_position+[Vector3(0,.12,13),Vector3(-8*mirror,4.12,-11),Vector3(8*mirror,8.12,11)][mini(stage,2)]
func hint(c) -> String:
	var p:Vector3 = c.player.position-global_position
	if stage==3: return "Dispatch has the recordings and the route home."
	if stage>0 and p.y<stage*4.-.5:
		var next := 1 if p.y<3.5 and p.x*mirror<=3. else stage
		return "Take the striped ramp by the large %02d sign. Follow its lights up to deck %d."%[next+1,next+1]
	return "Follow the diamond. Use the console within two metres. Back keeps your current puzzle until you leave."
func desk(c) -> void:
	c.panel(NAMES[zone],goal()+"\n"+hint(c),c.resume)
	c.ui.choice("Resume",c.resume)
	c.ui.choice("Return to Haven",c.abandon)
	for i in stage:
		c.ui.choice("Recording %02d    /    "%(i+1)+LOG[zone][i],c.radio.read.bind(LOG[zone][i]))
func reset() -> void:
	turns = 0
	state = 0
	sequence = ""
	water = [8,0,0]
	if zone==3: state = [0,2,5][mini(stage,2)]
	message = ""
func use(c) -> void:
	if stage==3:
		desk(c)
		return
	if c.player.position.distance_to(target())>2.65 or not c.player.is_on_floor():
		c.ui.note(hint(c))
		return
	panel(c)
func panel(c) -> void:
	var readout:String
	var labels := PackedStringArray()
	match zone:
		1:
			var load_kg := 0
			for i in 4:
				var enabled := (state & (1<<i))!=0
				var kg:int = [2,3,5,9][i]
				if enabled: load_kg += kg
				labels.append(("Remove   " if enabled else "Add   ")+"%d kg"%kg)
			readout = "Match the load with the four available weights.\nLift   %d kg        /        Required   %d kg"%[load_kg,[7,12,16][stage]]
		2:
			readout = "Answer the bell strip from left to right. L is low, H is high.\nStrip    "+TONES[stage]+"        /        Reply    "+("—" if sequence.is_empty() else sequence)
			labels = ["Low    /    L","High    /    H"]
		3:
			var lamps := ""
			for i in 4: lamps += (" ON " if state&(1<<i) else " off ")+"   "
			readout = "Open all four vents. Each lever flips its own vent and its immediate neighbours.\n"+lamps
			labels = ["Lever 1","Lever 2","Lever 3","Lever 4"]
			if stage>=1: labels.append("Cross feed   /   Flip 1 and 4")
			if stage==2: labels.append("Centre bypass   /   Flip 2 and 3")
		4:
			readout = "Pour until full or empty. Leave %d litres in A.\nA   %d/8        B   %d/5        C   %d/3"%[[3,6,4][stage],water[0],water[1],water[2]]
			labels = ["A   →   B","A   →   C","B   →   A","B   →   C","C   →   A","C   →   B"]
		5:
			readout = CLUE[stage]+"\nLens   "+DIAL[state]+"     /     Each click turns 45°."
			labels = ["One click clockwise","One click back","Align lens"]
	c.panel("0%d     /     "%(stage+1)+TASK[zone],readout+"\n"+message,c.resume)
	var display := preload("res://resonance/gauge.gd").new()
	display.setup(self)
	c.ui.sheet.add_child(display)
	for i in labels.size(): c.ui.choice(labels[i],operate.bind(c,i,stage,turns))
	c.ui.choice("Reset puzzle",restart.bind(c))
	c.ui.choice("Step away",c.resume)
func restart(c) -> void:
	reset()
	panel(c)
func operate(c,i:int,expected:int,revision:int) -> void:
	if c.vault!=self or expected!=stage or stage>=3 or revision!=turns or not c.ui.modal.visible: return
	turns += 1
	var solved := false
	message = ""
	match zone:
		1:
			state ^= 1<<i
			var total := 0
			for j in 4:
				if state&(1<<j): total += [2,3,5,9][j]
			solved = total==[7,12,16][stage]
		2:
			sequence += "H" if i else "L"
			audio.stream = notes[i]
			audio.volume_db = linear_to_db(maxf(.00001,c.feedback.volume))
			audio.play()
			if not TONES[stage].begins_with(sequence):
				sequence = ""
				message = "That bell broke the pattern. Start with the first mark."
			solved = sequence==TONES[stage]
		3:
			state ^= [3,7,14,12,9,6][i]
			solved = state==15
		4:
			var a:int = [0,0,1,1,2,2][i]
			var b:int = [1,2,0,2,0,1][i]
			var amount := mini(water[a],[8,5,3][b]-water[b])
			water[a] -= amount
			water[b] += amount
			if not amount: message = "The source is empty or the destination is full."
			solved = water[0]==[3,6,4][stage]
		5:
			if i<2: state = posmod(state+(1 if i==0 else -1),8)
			else:
				solved = state==[3,7,6][stage]
				if not solved: message = "No signal on this bearing. Check the starting direction."
	if solved: commit(c)
	else:
		panel(c)
		c.ui.buttons[i].grab_focus()
func commit(c) -> void:
	var key := "shaft.%d.%d"%[zone,stage]
	if c.book.has(key): return
	c.book.fact(key)
	var line:String = LOG[zone][stage]
	c.book.d.log.append(line)
	lit[stage].show()
	stage += 1
	reset()
	if stage==3:
		c.book.give(c.Book.DROP[zone],1)
		if complete(c.book)==5: c.book.d.log.append(FINAL)
	c.save_now()
	c.panel("Deck %02d   /   Online"%stage,line,c.resume)
	c.radio.read(line)
	if stage<3: c.ui.choice("Follow the ramp to deck "+str(stage+1),c.resume)
	else:
		c.ui.copy("Recovered   /   "+c.Book.DROP[zone]+"   •   "+str(complete(c.book))+" of 5 stations online",c.ui.MINT)
		c.ui.choice("Return to Haven",c.abandon)
		c.ui.choice("Stay on the platform",c.resume)
func tick(dt:float,reduced:bool) -> void:
	timer += dt
	finish.set_shader_parameter("sole",tracked.global_position)
	finish.set_shader_parameter("contact",1. if tracked.is_on_floor() else 0.)
	for i in 3:
		if stage>i and not reduced:
			motors[i].rotation.y = timer*(.18 if zone==5 else .76)*(-1. if i%2==1 else 1.)
func label(words:String,at:Vector3,angle:float,size:float,color:Color) -> void:
	var ink := Label3D.new()
	ink.text = words
	ink.position = at
	ink.rotation.y = angle
	ink.font_size = 88
	ink.pixel_size = size/88.
	ink.modulate = color
	ink.outline_size = 4
	add_child(ink)
func lamp(p:Vector3,tint:Color,energy:float,radius:float) -> void:
	var bulb := OmniLight3D.new()
	bulb.position = p
	bulb.light_color = tint
	bulb.light_energy = energy
	bulb.omni_range = radius
	add_child(bulb)
func build() -> void:
	var b := Batch.new(self,"Gallery")
	var lamps := Batch.new(self,"Beacon")
	var tint:Color = ACCENT[zone]
	b.box(Vector3(0,16,0),Vector3(26,.5,32),INK,Basis.IDENTITY,true)
	b.box(Vector3(0,-6,0),Vector3(26,.5,32),SLATE,Basis.IDENTITY,true)
	for side in [-1.,1.]:
		b.box(Vector3(side*13,5,0),Vector3(.5,22,32),INK,Basis.IDENTITY,true)
		b.box(Vector3(0,5,side*16),Vector3(26,22,.5),INK,Basis.IDENTITY,true)
		for n in range(-3,4):
			var x := n*3.65
			b.box(Vector3(x,5,side*15.56),Vector3(3.49,21,.35),SLATE)
			for floor_id in range(4):
				var y := -4.+floor_id*5.6
				b.box(Vector3(x,y,side*15.35),Vector3(3.44,1.18,.2),INK)
				lamps.box(Vector3(x,y+.47,side*15.22),Vector3(2.79,.065,.04),tint)
			b.box(Vector3(side*12.3,4,n*4.),Vector3(.84,22,.67),SLATE)
			b.beam(Vector3(side*12,11,n*4.),Vector3(side*8,15.3,n*4.),.45,STEEL)
			lamps.box(Vector3(side*11.84,6,n*4.),Vector3(.16,8,.26),tint)
			for i in 3:
				b.box(Vector3(side*(10+i*.42),14.8,n*4.),Vector3(.33,.45,4.08),SLATE if i else tint)
		b.box(Vector3(side*6,15.5,0),Vector3(1,.92,32),SLATE)
		lamps.box(Vector3(side*6,14.99,0),Vector3(.74,.13,30),MILK)
	# Two one-in-four switchbacks connect three open decks.
	for i in 3:
		var h := 4.*i
		var dir := -1. if i==1 else 1.
		var p := loc(i)
		b.box(Vector3(0,h-.27,12.4*dir),Vector3(25.5,.54,7.2),SLATE,Basis.IDENTITY,true)
		for x in range(-12,13):
			b.box(Vector3(x,h+.004,12.4*dir),Vector3(.966,.01,6.92),Color("536a7b") if x%3==0 else Color("455667"))
		for s in [-1.,1.]:
			b.box(Vector3(s*5,h+.01,10.2*dir),Vector3(9,.025,.13),tint)
		for x in range(-12,13):
			if (i<=1 and absf(x+8*mirror)<2) or (i>=1 and absf(x-8*mirror)<2): continue
			var r := Vector3(x,h+.62,8.98*dir)
			b.box(r,Vector3(.085,1.21,.088),STEEL)
			b.box(r+Vector3.UP*.57,Vector3(1.04,.095,.092),tint)
			b.box(r,Vector3(1.04,.05,.074),STEEL)
			b.collider(r,Vector3(1.,1.23,.14))
		b.box(p+Vector3.UP*.48,Vector3(1.39,.95,.72),INK,Basis.IDENTITY,true)
		b.box(p+Vector3.UP*.94,Vector3(1.56,.22,.9),tint)
		b.box(p+Vector3.UP*1.07,Vector3(1.27,.051,.8),INK)
		for j in 8:
			lamps.box(p+Vector3((j-3.5)*.136,1.1,0),Vector3(.074,.03,.15+absf(sin(j))*.4),MILK)
		lamps.ring(p+Vector3.UP*.032,1.21,1.26,tint,48,4)
		var band := Batch.new(self,"RunningLight")
		band.ring(p+Vector3.UP*.04,1.36,1.51,LIVE,48)
		bright(band)
		lit.append(band.body)
		band.body.visible = stage>i
		var plate := Vector3(p.x,h+2.8,15.05*dir)
		label("0"+str(i+1)+"    /    "+NAMES[zone].to_upper(),plate,PI if dir>0. else 0.,.55,MILK)
		lamp(p+Vector3.UP*4.,tint,4.3,10.)
		lamp(Vector3(7.*mirror*(1 if i==2 else -1),h+3.2,dir*10),Color("b8e4ff"),2.9,9.)
	for i in 2:
		var dir := 1. if i==0 else -1.
		var x := -8.*mirror*dir
		var center := Vector3(x,2.+i*4.,0)
		var slope := Basis(Vector3.RIGHT,dir*atan(4./17.6))
		b.box(center+slope*Vector3.DOWN*.15,Vector3(3.6,.3,Vector2(17.6,4.).length()),STEEL,slope,true)
		b.box(center+slope*Vector3.UP*.005,Vector3(3.4,.025,18.),SLATE,slope)
		for s in [-1.,1.]:
			b.box(center+slope*Vector3(1.46*s,.03,0),Vector3(.16,.033,18.),tint,slope)
			b.box(center+slope*Vector3(1.77*s,1.15,0),Vector3(.094,.11,18.),MILK,slope)
			b.collider(center+slope*Vector3(1.77*s,.6,0),Vector3(.09,1.2,18.),slope)
			for j in range(-6,7):
				var post := center+slope*Vector3(1.77*s,.5,j*1.45)
				b.box(post,Vector3(.085,1.31,.086),INK,slope)
				lamps.box(post+slope*Vector3.UP*.69,Vector3(.139,.078,.25),LIVE,slope)
		for j in range(-8,9):
			for s in [-1.,1.]:
				var a := center+slope*Vector3(0,.04,j-dir*.21)
				b.beam(a,a+slope*Vector3(.67*s,0,.38*dir),.044,tint if j%2==0 else STEEL)
		var panel_base := center+Vector3(-3.42*mirror*dir,2.75,-dir*6.)
		b.box(panel_base,Vector3(2.63,2.09,.21),INK)
		label("0"+str(i+2),panel_base+Vector3(0,0,.14*dir),0. if dir>0 else PI,1.29,LIVE)
	finish.shader = preload("res://resonance/anodized.gdshader")
	finish.set_shader_parameter("trim",tint)
	b.finish(finish)
	bright(lamps)
	machinery()
func bright(batch) -> void:
	var paint := StandardMaterial3D.new()
	paint.vertex_color_use_as_albedo = true
	paint.vertex_color_is_srgb = true
	paint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	batch.finish(paint,false)
func machinery() -> void:
	var tint:Color = ACCENT[zone]
	var core := Batch.new(self,"Body")
	var lights := Batch.new(self,"Beacon")
	for j in 8:
		var axis := Vector3.RIGHT.rotated(Vector3.UP,TAU*j/8.)
		core.beam(axis*2.6+Vector3.DOWN*6.,axis*2.6+Vector3.UP*16.,.39,SLATE)
		lights.beam(axis*2.85+Vector3.DOWN*6.,axis*2.85+Vector3.UP*16.,.058,tint)
	for i in 3:
		var wheel := Batch.new(self,"Rotor")
		wheel.body.position.y = 1.+4*i
		motors.append(wheel.body)
		wheel.ring(Vector3.ZERO,3.,4.,STEEL,48)
		wheel.ring(Vector3.UP*.092,3.64,3.92,tint,48,5)
		for j in 16:
			var turn := Basis(Vector3.UP,TAU*j/16.)
			var p := turn*Vector3.RIGHT*3.31
			wheel.box(p,Vector3(1.8,.74,.44),INK,turn)
			match zone:
				1:
					wheel.box(p+Vector3.DOWN*.82,Vector3(1.5,1.46,1.),tint if j%3==0 else STEEL,turn)
					wheel.box(p-Vector3.UP*1.25,Vector3(1.56,.14,1.03),INK,turn)
				2:
					var n := 1.+sin(j*2.)*.8
					wheel.box(p+Vector3.UP*n*.5,Vector3(.44,n,.36),tint,turn)
					wheel.box(p+Vector3.UP*n,Vector3(.49,.17,.42),MILK,turn)
				3:
					wheel.box(p,Vector3(3.52,.12,1.1),tint,turn*Basis(Vector3.RIGHT,.53))
					wheel.box(p+Vector3.RIGHT.rotated(Vector3.UP,TAU*j/16.)*1.74,Vector3(.13,.18,1.13),MILK,turn*Basis(Vector3.RIGHT,.53))
				4:
					wheel.box(p,Vector3(.94,2.5,.59),tint,turn*Basis(Vector3.RIGHT,.44))
					if j==0: wheel.ring(Vector3.UP*1.26,3.,3.83,STEEL,24)
				5:
					var size := .75+1.85*absf(cos(j*.4))
					wheel.box(p+Vector3.UP*size*.5,Vector3(.1,size,1.22),tint if j%3 else MILK,turn*Basis(Vector3.BACK,-.31))
		wheel.finish()
	core.finish()
	bright(lights)
	lamp(Vector3(0,7,5),tint,5.,14.)
	lamp(Vector3(0,6,-5),tint,5.,14.)

