extends RefCounted
# The caller always retains final control of the pump. Residents can advise Iri.
const LINES := {
	3:["SELA   Hear the spoon? It keeps time against the side of this cup. I used to blame the tram.",
		"Was that your tap at the shelter?",
		"SELA   Mine, then a boy on the next pipe, then his father down the line. You heard a whole street.",
		"Why leave the brake engaged?",
		"SELA   A rolling car wouldn't have carried the sound. I kept one wheel on the seam and listened.",
		"SELA   I mapped that street on your receiver. Look for the second row of windows."],
	5:["OLAN   Eleven seconds is a long time to wait for a roof to answer. You can forget why you're counting.",
		"I signed the common clock test.",
		"OLAN   I know. You had a clean room. I had twenty tonnes of rock and a watch that ran slow. Come see the difference.",
		"Did you know the delays would be erased?",
		"OLAN   I labelled them drift so nobody could take the pumps offline. I should have written the truth.",
		"OLAN   I relit the refuge lamps. Take the silver line if the air thins."],
	8:["JUN   I kept the old tide chart. That little notch at the top was my kitchen table.",
		"Who drew the kite?",
		"JUN   A little girl with a broken pencil. She gave every house its own shape, so we could find people in the dark.",
		"Can the families go back?",
		"JUN   They can visit. They need a dry clinic before they can stay. Keep that in mind when you choose.",
		"JUN   I packed a fresh filter. The first breath on the other side is always the hardest."],
	10:["NIMA   There was a voice just under the wind. I thought it was you, until I heard it counting backwards.",
		"Who was it?",
		"NIMA   The night crew. Every time a pump reset they counted down the safe interval together.",
		"Will you transmit my statement?",
		"NIMA   Every word. Then I'll open the channel so they can answer you.",
		"NIMA   I saved the carrier. Open the final channel when you're ready."]}
const TASKS := {3:"Calibrating the tram receiver",5:"Marking the refuge rail",8:"Sorting clinic supplies",10:"Recording the return signal"}
const GIFTS := {3:"Wire",5:"Ore",8:"Cloth",10:"Aerogel"}
static func nearby(c) -> int:
	if c.book.d.stage!="hub" or c.driving or c.drone.visible: return 0
	for actor in c.yard.residents:
		if actor.global_position.distance_to(c.player.position)>2.7: continue
		for id in LINES:
			if c.Book.RESCUE[id]==actor.get_meta("role",""): return id
	return 0
static func talk(c,id:int,back:Callable) -> void:
	if not c.book.done(id): return
	var line:String = LINES[id][0] if not c.book.has("voice."+str(id)) else LINES[id][5]
	c.panel(c.Book.RESCUE[id]+"   /   Haven",line,back)
	c.radio.read(line)
	c.ui.copy(TASKS[id],c.ui.MINT)
	for i in [1,3]:
		var heard:bool = c.book.has("talk.%d.%d"%[id,i])
		c.ui.choice(("Replay    /    " if heard else "")+LINES[id][i],answer.bind(c,id,i,back))
	c.ui.choice("Back",back)
static func answer(c,id:int,q:int,back:Callable) -> void:
	if c.book.d.stage!="hub" or not c.book.done(id): return
	var line:String = LINES[id][q+1]
	var token := "talk.%d.%d"%[id,q]
	var award := "voice."+str(id)
	var grant:bool = not c.book.has(award)
	if not c.book.has(token):
		c.book.fact(token)
		c.book.d.log.append(line)
		if grant:
			c.book.fact(award)
			c.book.give(GIFTS[id],1)
			c.yard.gifts[id].show()
		c.save_now()
	c.panel(c.Book.RESCUE[id],line,back)
	c.radio.read(line)
	if grant: c.ui.copy("Added to your pack    /    "+GIFTS[id],c.ui.MINT)
	c.ui.choice("Keep talking",talk.bind(c,id,back))
	c.ui.choice("Back",back)
static func epilogue(c) -> void:
	var high:bool = c.book.d.ending=="Ridge"
	var speech := ["IRI   My name is Iri Sen. I signed the test that made our clocks agree.",
		"IRI   I didn't hear the delays. I heard an error, and I called the test a success.",
		"NIMA   The line is open. Someone is tapping back.",
		"JUN   The ferry has a light to steer by. We can take the morning shift up to the workshop." if high else "JUN   That's my kitchen window. The water is below the sill.",
		"SELA   One carriage moving. Eleven seconds to the next.",
		"OLAN   Leave the line open, Iri."]
	c.panel("Home Signal   /   "+c.book.d.ending,"The last transmission",c.dispatch)
	for line in speech: c.ui.copy(line,c.ui.MINT if line.begins_with("IRI") else c.ui.SNOW)
	var found := 0
	for z in range(1,6): found += c.Relays.count(c.book,z)
	c.ui.copy("Field recordings restored   /   %d of 20"%found,c.ui.GOLD)
	c.ui.choice("Walk through Haven",c.resume)
	c.ui.choice("Credits",c.credits)
	c.ui.choice("Dispatch",c.dispatch)
	c.radio.read("\n".join(speech))
static func gift(site,id:int,p:Vector3) -> void:
	var root := Node3D.new()
	site.add_child(root)
	root.position = p+Vector3(-1.23,1.17,-1.36)
	var b := preload("res://world/batch.gd").new(root,"Cargo")
	b.box(Vector3.ZERO,Vector3(1.02,.07,.58),site.INK)
	b.box(Vector3.DOWN*.58,Vector3(.12,1.16,.12),site.BLUE)
	for i in 3:
		var q := Vector3(.28*i-.28,.12,0)
		match id:
			3:
				b.box(q,Vector3(.19,.21,.21),site.MILK)
				b.ring(q+Vector3.RIGHT*.12,.04,.071,site.GOLD,14)
			5:
				b.box(q,Vector3(.24,.12,.42),site.BLUE)
				b.box(q+Vector3.UP*.07,Vector3(.17,.032,.36),site.LIT)
			8:
				b.box(q,Vector3(.29,.21,.43),site.MILK)
				b.box(q+Vector3.UP*.11,Vector3(.12,.01,.15),site.RED)
			10:
				b.box(q,Vector3(.23,.19,.21),site.INK)
				b.beam(q,q+Vector3.UP*(.42+.16*i),.039,site.LIT)
	b.finish()
	root.visible = site.book.has("voice."+str(id))
	site.gifts[id] = root
