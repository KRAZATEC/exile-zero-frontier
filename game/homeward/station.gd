extends Control
const Batch = preload("res://world/batch.gd")
const ACCENTS = [Color("ffc06c"),Color("74efbd"),Color("8fd6ff"),Color("dbafff")]
const INK = Color("112635")
const STEEL = Color("3d5563")
const PALE = Color("e2ece6")
const NAMES = ["Bell tower","Air manifold","Night lantern","Snow fence"]
const CLUE = [
	"SELA   The tram descends three steps. For the shelter, start low, ring the highest bell, then settle in the middle.",
	"OLAN   Eight units of air. The lift takes twice what the bench takes. The refuge needs two. Send the rest to the lift and bench.",
	"JUN   Light the middle lamp first. The other two switch on together. Leave the middle dark so the pilot can see the gap.",
	"NIMA   The old receiver marked 86.4. Add 0.5 to find our channel. Each large notch moves two tenths."]
const HELP = [
	"Ring Low, High, Middle. A wrong note resets the phrase.",
	"Start with all eight at the lift. Send two units each to the bench and refuge.",
	"Press Centre, then Pair, then Centre again.",
	"From 86.4 choose +0.2 twice and +0.1 once."]
const GOAL = ["Low, high, middle","Lift 4     Bench 2     Refuge 2","Left on     Centre off     Right on","Tune to 86.9 MHz"]
const BUTTONS = [["Low","Middle","High"],["Bench +1","Refuge +1","Return both"],["Centre","Pair","All off"],["+0.1 MHz","+0.2 MHz","−0.1 MHz"]]
const START = [[0,0,0],[8,0,0],[0,0,0],[864,0,0]]
const END = [[1,3,2],[4,2,2],[1,0,1],[869,0,0]]
const REST = Vector3(5,0,-29)
var index := 0
var values := []
var dial:Label
var complete:Button
var actor
var revision := -1
var enabled_pair := false
static func protected_at(c) -> bool:
	return c.yard.zone>=2 and c.book.done(18+c.yard.zone) and c.mode=="foot" and c.player.position.distance_to(c.yard.position+REST)<2.85
static func hint(c) -> String:
	if c.action()=="tune": return HELP[c.book.d.id-20]
	return "Follow the amber marker along the right side. Use the marked station on foot."
static func near(c,id:int,key:String,rev:int) -> bool:
	return c.playing() and c.book.d.id==id and c.book.d.stage=="field" and c.action()==key and c.book.d.revision==rev and c.mode=="foot" and c.player.position.distance_to(c.target())<=3.1
static func interact(c) -> void:
	var id:int = c.book.d.id
	var i := id-20
	var key:String = c.action()
	var rev:int = c.book.d.revision
	if i<0 or i>=4 or not near(c,id,key,rev): return
	if key=="light":
		c.panel(NAMES[i],"Connect the station to the district. Return to Haven to register the shelter and collect two alloy and two "+c.Book.DROP[c.yard.zone]+".",c.resume)
		c.ui.choice("Switch on",commit.bind(c,id,key,rev))
	elif key=="listen":
		c.panel(NAMES[i]+"   /   Field note",CLUE[i],c.resume)
		c.radio.read(CLUE[i])
		c.ui.choice("Take the note",commit.bind(c,id,key,rev))
	else:
		c.panel(NAMES[i],CLUE[i],c.resume)
		var panel = load("res://homeward/station.gd").new()
		panel.install(c,i,rev)
	c.ui.choice("Leave controls",c.resume)
static func commit(c,id:int,key:String,rev:int) -> void:
	if not near(c,id,key,rev): return
	var old:Dictionary = c.book.d.duplicate(true)
	c.resume()
	c.advance(key)
	if c.save_error:
		c.book.d = old
		c.manifest()
		c.ui.note("Unable to save. Try the station again.")
		return
	if key=="light":
		c.yard.get_node("StationLamp").show()
		c.ui.note("Station online   /   Dispatch for Haven intake")
	elif key=="tune": c.ui.note("Signal matched   /   Connect the shelter")
	else: c.ui.note("Field note stored   /   Use the next console")
func install(c,i:int,rev:int) -> void:
	index = i
	values = START[index].duplicate()
	revision = rev
	actor = c
	custom_minimum_size.y = 115
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.ui.sheet.add_child(self)
	c.ui.copy("Target   /   "+GOAL[index],c.ui.MINT)
	c.ui.copy("")
	dial = c.ui.sheet.get_child(-1)
	for j in 3: c.ui.choice(BUTTONS[i][j],adjust.bind(j))
	complete = c.ui.choice("Confirm signal",confirm)
	c.ui.choice("Reset",reset)
	c.ui.choice("Show hint",assist)
	update_dial()
func assist() -> void:
	dial.text = HELP[index]
func reset() -> void:
	values = START[index].duplicate()
	enabled_pair = false
	update_dial()
func adjust(button:int) -> void:
	if not is_inside_tree() or not near(actor,index+20,"tune",revision): return
	actor.host.sound.signal_tone(false)
	match index:
		0:
			var slot := values.find(0)
			if slot==-1 or END[0][slot]!=button+1:
				reset()
				dial.text = "Phrase reset. Begin with the low bell."
				return
			values[slot] = button+1
		1:
			if button==2: reset()
			elif values[0]>0:
				values[0] -= 1
				values[button+1] += 1
		2:
			if button==2: reset()
			elif button==0:
				values[1] = 1-values[1]
				enabled_pair = true
			elif enabled_pair:
				values[0] = 1-values[0]
				values[2] = values[0]
			else:
				dial.text = "The centre lamp powers the pair. Switch it on first."
				return
		3: values[0] = clampi(values[0]+[1,2,-1][button],860,880)
	update_dial()
func update_dial() -> void:
	match index:
		0:
			var notes := PackedStringArray()
			for v in values: notes.append(["…","Low","Middle","High"][v])
			dial.text = "Phrase   /   "+"     ".join(notes)
		1: dial.text = "Lift %d     Bench %d     Refuge %d"%values
		2: dial.text = "Left %s     Centre %s     Right %s"%values.map(func(n):return "on" if n else "off")
		3: dial.text = "Receiver   /   %.1f MHz"%(values[0]*.1)
	complete.disabled = values!=END[index]
	if not complete.disabled:
		dial.text += "     •     Matched"
		complete.grab_focus()
	queue_redraw()
func confirm() -> void:
	if is_inside_tree() and values==END[index]: commit(actor,index+20,"tune",revision)
func _draw() -> void:
	var tint:Color = ACCENTS[index]
	draw_rect(Rect2(Vector2.ZERO,size),INK)
	for j in 21:
		var x := size.x*(j+.5)/21.
		draw_line(Vector2(x,7),Vector2(x,17 if j%5==0 else 12),STEEL,2.)
	if index==3:
		for wave in [869,values[0]]:
			var pts := PackedVector2Array()
			for j in 241:
				var t := j/240.
				pts.append(Vector2(t*size.x,65+30*sin(t*TAU*(wave-856)*.5)))
			draw_polyline(pts,STEEL if wave!=values[0] else tint,2.,true)
		return
	for j in 3:
		var x := size.x*(j+.5)/3.
		if index==2:
			draw_circle(Vector2(x,62),31,tint if values[j] else STEEL,false,3.,true)
			if values[j]: draw_circle(Vector2(x,62),22,tint)
		else:
			var cap := 3 if index==0 else 8
			for n in cap:
				draw_rect(Rect2(x-size.x*.1,98.-(n+1)*73./cap,size.x*.2,73./cap-3),tint if n<values[j] else STEEL)
static func build(c,z:int) -> void:
	var i := z-2
	var tint:Color = ACCENTS[i]
	var b := Batch.new(c.yard,"Body")
	var neon := Batch.new(c.yard,"Beacon")
	var light := Batch.new(c.yard,"RunningLight")
	light.body.name = "StationLamp"
	light.body.visible = c.book.done(i+20) or (c.book.d.id==i+20 and c.book.d.stage=="return")
	if not c.book.done(i+20):
		for j in 2:
			var p := Vector3(5,0,-11-j*10)
			b.box(p+Vector3(.86,.68,0),Vector3(.46,1.36,.41),INK)
			b.box(p+Vector3(.86,1.43,0),Vector3(.97,.54,.28),STEEL,Basis(Vector3.RIGHT,-.33))
			neon.box(p+Vector3(.86,1.44,.16),Vector3(.78,.36,.04),tint,Basis(Vector3.RIGHT,-.33))
			neon.ring(p+Vector3.UP*.034,.91,.99,tint,36,4)
			c.yard.sign_at(["01   /   NOTE","02   /   LINK"][j],p+Vector3(.86,2.15,0),.006)
	for side in [-1,1]:
		b.box(REST+Vector3(side*2,1.75,-1),Vector3(.25,3.5,.42),STEEL)
		neon.box(REST+Vector3(side*2,1.75,-.77),Vector3(.11,2.6,.04),tint)
		b.box(REST+Vector3(side*1.68,.46,-1),Vector3(.41,.92,1.8),INK)
	b.box(REST+Vector3(0,3.55,-.5),Vector3(4.7,.38,3.3),INK)
	b.box(REST+Vector3(0,3.4,1.17),Vector3(4.73,.1,.07),tint)
	c.yard.sign_at(NAMES[i].to_upper(),REST+Vector3(0,3.04,1.12),.008)
	for j in 3:
		var p := REST+Vector3((j-1)*1.13,3.75,0)
		var h:float = [1.1,1.9,1.5][j]
		b.box(p+Vector3.UP*h*.5,Vector3(.12,h,.12),PALE)
		if i==0:
			for n in 5: b.ring(p+Vector3.UP*(h-.09*n),0.,.19+n*.045,tint,24)
		elif i==1:
			for n in 8: b.ring(p+Vector3.UP*h*n/8.,.19,.4,STEEL,20)
		elif i==2: neon.box(p+Vector3.UP*h,Vector3(.52,.66,.52),PALE)
		else:
			for n in 4: b.box(p+Vector3.UP*(h-.24*n),Vector3(.45+.18*n,.051,.09),PALE)
		light.ring(p+Vector3.UP*(h+.05),.33,.45,tint)
	light.ring(REST+Vector3.UP*.04,2.7,2.8,tint)
	b.finish()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	neon.finish(mat,false)
	light.finish(mat,false)

