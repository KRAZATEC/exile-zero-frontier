extends RefCounted
const Batch = preload("res://world/batch.gd")
const DATA := {
	3:["The school bell","SELA   My sister stayed on the tram until the last child got off. She rang the bell twice for each one. The line is still open. What shall we send?",
	"Ring twice for the driver","Leave the microphone open",
	"SELA   Two strikes, then one back. She used to do that with a spoon on the radiator when she knew I was awake.",
	"SELA   Listen. Little shoes on the stairs. I thought that part of the tape was blank.","Wire","Signal bench"],
	5:["The empty cage","OLAN   There’s a coil of names in the lift recorder. I wrote them in the order we got out. I put myself first so I could test the brake.",
	"Read from the beginning","Read from the end",
	"OLAN   I’ve skipped my own name for six winters. Can we play that again?",
	"OLAN   That last one is my mother. She held the counter down with her foot and sang until the lift came back.","Alloy","Clock bench"],
	8:["The tide ledger","JUN   A woman at the clinic marked every high tide on the doorway. Her son got taller than the water the day the ferry stopped.",
	"Send his height to the clinic","Send the new low tide",
	"JUN   A metre and a hand. His mother always measured with her left. I can see her doing it now.",
	"JUN   A reply from the lower ward. They’ve taken down the planks and put the door on its hinges.","Polymer","Clinic"],
	10:["The missing star","NIMA   That dark space in the chart is where Haven should be. I used to shade it in so the people in the tower could sleep.",
	"Mark a point of light","Draw the whole road",
	"NIMA   Just one dot. Small enough to cover with a thumb. We’ll leave the porch lamp on for the next one.",
	"NIMA   I’ve drawn our tyre marks as far as the last bend. You can take the pencil from here.","Alloy","Radio bench"]}
const TINT := {3:Color("63ebe4"),5:Color("ffb44c"),8:Color("99e6ad"),10:Color("fca6b8")}
static func key(id:int) -> String: return "passage."+str(id)
static func active(c) -> bool:
	return c.book.d.stage=="return" and c.book.d.id in DATA and c.book.has(key(c.book.d.id)+".pin") and not c.book.has(key(c.book.d.id))
static func dock(c) -> Vector3:
	return Vector3(0,0,-roundf(c.road.length*.52))
static func endpoint(c) -> Vector3: return dock(c)+Vector3(4.7,0,0)
static func offer(c) -> void:
	var id:int = c.book.d.id
	if not id in DATA or c.book.has(key(id)): return
	c.panel(DATA[id][0],c.Book.RESCUE[id]+" has a message to send on the ride home. Park between the lamps and walk to the transmitter. You can also answer later at Haven.",c.dispatch)
	c.ui.choice("Mark the transmitter",pin.bind(c,id))
	c.ui.choice("Keep driving",c.resume)
static func pin(c,id:int) -> void:
	if c.book.d.stage!="return" or id!=c.book.d.id or c.book.has(key(id)): return
	c.book.fact(key(id)+".pin")
	if not c.road.has_node("ListeningPost"): station(c)
	c.save_now()
	c.resume()
	c.ui.note("Look for the paired lamps. Stop on the ring.")
static func station(c) -> void:
	var base := Node3D.new()
	base.name = "ListeningPost"
	c.road.add_child(base)
	base.position = dock(c)
	var b := Batch.new(base,"Transmitter")
	var led := Batch.new(base,"Beacon")
	var steel := Color("395469")
	var ivory := Color("e6e1d4")
	var color:Color = TINT[c.book.d.id]
	led.ring(Vector3.UP*.105,2.55,2.7,color,64,4)
	for s in [-1.,1.]:
		for i in range(-2,3):
			var pt := Vector3(s*3.45,.01,i*2.8)
			b.box(pt+Vector3.UP*.56,Vector3(.14,1.12,.14),steel)
			led.box(pt+Vector3.UP*1.25,Vector3(.16,.33,.16),color)
	var p := Vector3(4.7,0,0)
	b.box(p+Vector3.UP*.64,Vector3(.66,1.32,1.48),steel,Basis.IDENTITY,true)
	b.box(p+Vector3.UP*1.33,Vector3(.85,.17,1.62),ivory)
	for i in 12:
		led.box(p+Vector3(-.339,.77,-.55+i*.10),Vector3(.025,.11+.39*absf(sin(i)),.061),color)
	b.collider(p+Vector3(1.4,3.5,0),Vector3(.35,7,1.4))
	for i in 4:
		var q := p+Vector3(1.4,i*1.75,0)
		for s in [-1.,1.]:
			b.beam(q+Vector3(0,0,s*.63),q+Vector3(0,1.75,-s*.63),.1,ivory)
			b.beam(q+Vector3(0,0,s*.63),q+Vector3(0,1.75,s*.63),.13,steel)
		led.ring(q+Vector3.UP*1.76,.93,1.03,color,32)
	b.finish()
	var light := StandardMaterial3D.new()
	light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	light.albedo_color = color
	led.finish(light,false)
static func available(c,id:int) -> bool:
	return id in DATA and (c.book.done(id) and c.book.d.stage=="hub" or active(c) and c.book.d.id==id and c.mode=="foot" and c.player.position.distance_to(endpoint(c))<2.65)
static func listen(c,id:int) -> void:
	if not available(c,id): return
	var row:Array = DATA[id]
	var back:Callable = c.roster if c.book.d.stage=="hub" else c.resume
	var answered:bool = c.book.has(key(id))
	var line:String = row[5 if c.book.has(key(id)+".second") else 4] if answered else row[1]
	c.panel(row[0],line,back)
	c.radio.read(line)
	if not answered:
		for i in 2: c.ui.choice(row[i+2],send.bind(c,id,i,c.book.d.revision))
	c.ui.choice("Back",back)
static func send(c,id:int,choice:int,rev:int) -> void:
	if not available(c,id) or c.book.has(key(id)) or choice not in [0,1] or rev!=c.book.d.revision: return
	c.book.fact(key(id))
	if choice: c.book.fact(key(id)+".second")
	c.book.give(DATA[id][6],1)
	c.book.d.log.append(DATA[id][4+choice])
	c.save_now()
	listen(c,id)
	c.ui.copy("Transmission saved   /   +1 "+DATA[id][6] if not c.save_error else "Storage error   /   Save again before leaving",c.ui.MINT)
static func status(c) -> String:
	var id:int = c.book.d.id
	if not id in DATA: return ""
	var name:String = c.Book.RESCUE[id]
	if c.book.d.stage=="return": return name+"   /   Aboard   •   1 of 1"
	if c.following:
		var gap:float = c.follower.global_position.distance_to(c.player.position)
		return name+("   /   Waiting" if c.waiting else "   /   Following")+"   •   %d m"%ceili(gap)
	if c.action()=="escort": return name+"   /   Route open"
	if c.book.has("3.drop") and id==3: return name+"   /   Warm   •   Route pending"
	if c.book.has("3.scan") and id==3 or c.book.has("5.locate") and id==5: return name+"   /   Located"
	return name+"   /   Signal only"
static func journal(c) -> void:
	c.panel("Rescue log",status(c)+"\n"+c.goal(),c.dispatch)
	c.ui.choice("Resume",c.resume)
	var id:int = c.book.d.id
	if id in DATA:
		var path := PackedStringArray()
		for step in c.Book.PLAN[id]:
			if c.book.has("%d.%s"%[id,step[0]]): path.append(step[1])
		if path.size(): c.ui.copy("Completed   /   "+"   •   ".join(path),c.ui.MINT)
		if c.book.d.stage=="return" and not c.book.has(key(id)):
			c.ui.choice("Passenger request   /   "+DATA[id][0],offer.bind(c))
	for n in DATA:
		if c.book.done(n): c.ui.copy(c.Book.RESCUE[n]+"   /   Home   •   "+DATA[n][7],c.ui.MINT)
	c.ui.choice("Dispatch",c.dispatch)

