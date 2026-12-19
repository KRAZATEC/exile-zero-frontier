extends RefCounted
const Terrain = preload("res://crosswind/terrain.gd")
const LINES = [
	"",
	"Sela   /   See those rails in the dust? We used to walk them home in pairs. One to watch the sky, one to count the ties.",
	"Olan   /   The last tram bell is still on the wire. Every time the wind turns, somebody looks up.",
	"Olan   /   We left a lamp burning below the lift. It was the only way the night shift could tell we were still up here.",
	"Jun   /   The clinic used to be two streets from the water. Now the boat ties up at the front door.",
	"Nima   /   I heard Haven through the snow this morning. For a second I could hear the cups in the kitchen."
]
static func available(c,z:int) -> bool:
	return c.playing() and c.book.d.stage=="roam" and c.book.d.id==0 and not c.vault and not c.busy and not c.Relays.live(c.book) and c.mode=="foot" and not (c.quay and c.quay.riding) and z>=1 and z<=5 and z!=c.yard.zone and c.book.has("stop"+str(c.yard.zone)) and c.book.has("stop"+str(z))
static func menu(c) -> void:
	c.discard_road()
	c.panel("District shuttle","Choose a registered stop. The rover travels with you. Charge and wear carry over.",c.dispatch)
	for z in range(1,6):
		if available(c,z): c.ui.choice(c.Book.ZONES[z],preview.bind(c,z))
	c.ui.choice("Back to dispatch",c.dispatch)
static func preview(c,z:int) -> void:
	if not available(c,z): return
	c.anticipate(z)
	var info := "Archive recorded" if c.book.has("archive"+str(z)) else "Archive signal open"
	info += "   /   Cache collected" if c.book.has("cache"+str(z)) else "   /   Cache available"
	c.panel(c.Book.ZONES[z],info,menu.bind(c))
	c.ui.choice("Travel from "+c.Book.ZONES[c.yard.zone],depart.bind(c,z,c.road.get_instance_id()))
	c.ui.choice("Stay here",stay.bind(c))
static func stay(c) -> void:
	c.discard_road()
	c.resume()
static func depart(c,z:int,owner:int) -> void:
	if not available(c,z) or c.road.get_instance_id()!=owner or not c.ui.modal.visible or c.ui.page!=c.Book.ZONES[z]: return
	var old:Dictionary = c.book.d
	c.book.d = old.duplicate(true)
	for key in ["survey","lift_park","landing","mine","interior"]: c.book.d.erase(key)
	c.book.d.roam = z
	c.book.d.step = 0
	c.save_now()
	if c.save_error:
		c.book.d = old
		c.panel("Departure held","Checkpoint failed. Your crew is still here.",c.resume)
		c.ui.choice("Retry",preview.bind(c,z))
		c.ui.choice("Stay here",stay.bind(c))
		return
	c.build_zone()
	c.resume()
	arrival(c,z)
static func arrival(c,z:int) -> void:
	c.radio.play_event("servo",z)
	var line:String = LINES[z]
	c.ui.note(line,8.)
	c.radio.read(line)
	if not c.book.has("archive"+str(z)): c.ui.note("Follow the archive signal. Open dispatch to travel.",4.)
