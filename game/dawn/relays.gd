extends RefCounted
const Land = preload("res://dawn/frontier.gd")
const TAPES := [
	[],
	["A teamster scratched four names into the steering drum. Each is dated a day after the evacuation.",
	"The axle broke beside a fresh pair of tracks. One set heads for the cistern. The other circles back.",
	"There is water in the tank and a row of empty canteens upside down to keep out the dust.",
	"JUN   I drove the last hauler twice. On the second run the whole shift was waiting with their cups."],
	["SELA   Platform One went quiet at nine. The bell at the exchange kept ringing for an empty tram.",
	"A punched card is stuck between the chimes. Each hole is the start of a second shift.",
	"Someone wired the bell into every apartment. A strip of paper lists eleven different replies.",
	"SELA   They rang the tenants out, one floor at a time. Can you leave the night tram running?"],
	["OLAN   Set the trace against the copper. If it sings back, the gallery is still connected.",
	"A tin box holds eleven chalk stubs. The wall beyond it is covered in tiny measured lines.",
	"Two signatures at the end of the log. Olan signed for the delay. I signed for the common clock.",
	"IRI   I heard the roof settle just then. I think that was the first time I ever waited for an answer."],
	["JUN   We cut the first sail out of a nursery curtain. There should be a blue edge on the hem.",
	"A floor chart shows the evacuation route in a child's handwriting. Every turn is a different fish.",
	"Blue threads run through the fishing nets. Each knot marks a house with a working kitchen.",
	"JUN   The kite came back this morning. The kids have drawn us a map of the new shore."],
	["NIMA   Red knots give the bearing. White knots count the people who made it over the pass.",
	"The recorder has a clean gap in the middle of the storm. Eleven seconds of someone holding their breath.",
	"There are four names behind the heater. Below them, a fifth space has been kept warm.",
	"NIMA   We left it for you, Iri. The next time you see the pass, come in through the front door."]]
const PARTS := ["","Axle","Wire","Ore","Cloth","Aerogel"]
const INTERVALS := [0,7,11,9,6,13]
static func key(zone:int,i:int) -> String: return "relay.%d.%d"%[zone,i]
static func count(book,z:int) -> int:
	for i in 4:
		if not book.has(key(z,i)): return i
	return 4
static func live(book) -> bool:
	return book.d.stage=="roam" and book.d.get("survey",false)==true
static func console(c,i:int) -> Vector3:
	return c.road.frontier.point(i)+Vector3(10. if i<2 else -10.,0,0)
static func target(c) -> Vector3:
	var i := count(c.book,c.yard.zone)
	if i==4: return c.car.position
	return c.road.frontier.point(i) if c.driving else console(c,i)
static func recover(c) -> void:
	var i := count(c.book,c.yard.zone)
	c.safe = c.road.frontier.point(i-1) if i else Vector3(0,0,-c.road.frontier.outbound)
	c.car.recover(c.safe,[-PI*.5,PI,PI*.5,0.,-PI*.5][i])
static func task(c) -> String:
	var z:int = c.yard.zone
	var i := count(c.book,z)
	if i==4: return "All relays live   /   Dispatch to return"
	if c.driving:
		return "Park on the ring   /   "+Land.TITLES[z][i]
	if c.player.position.distance_to(console(c,i))>26.: return "Take the rover to "+Land.TITLES[z][i]
	return ["Read the log","Pulse the antenna or use its panel","Restore the repeater","Align the final reply"][i]
static func planner(c) -> void:
	var z:int = c.yard.zone
	var i := count(c.book,z)
	c.panel(c.Book.ZONES[z]+"   /   Relay circuit","Four field recordings   •   "+str(i)+" recovered\nThe rover resumes at the last restored ring. Follow the paired posts. Park and use the orange terminal.",c.resume)
	c.ui.choice("Resume",c.resume)
	c.ui.choice("Return to Haven",c.abandon)
	if i<4: c.ui.choice("Recover at last ring",c.recover_and_resume)
	for n in 4:
		var label:String = "%02d    %s"%[n+1,Land.TITLES[z][n]]
		if n<i: c.ui.choice(label+"    /    Replay",replay.bind(c,z,n))
		else: c.ui.copy(label+"    /    "+("Next relay" if n==i else "Offline"))
static func replay(c,z:int,i:int) -> void:
	if not c.book.has(key(z,i)): return
	c.panel(Land.TITLES[z][i],TAPES[z][i],planner.bind(c))
	c.radio.read(TAPES[z][i])
	c.ui.choice("Circuit",planner.bind(c))
static func pulse(c,at:Vector3) -> bool:
	if not live(c.book) or count(c.book,c.yard.zone)!=1 or at.distance_to(console(c,1))>16.: return false
	c.book.fact("sweep."+str(c.yard.zone))
	c.ui.note("Antenna locked   /   Collect the recording on foot")
	return true
static func visit(c) -> void:
	var z:int = c.yard.zone
	var i := count(c.book,z)
	if i>=4:
		planner(c)
		return
	var rev:int = c.book.d.revision
	var back:Callable = c.resume
	var title:String = Land.TITLES[z][i]
	match i:
		0:
			c.panel(title,"A maintenance recorder is ticking. Its cable runs out under the road.",back)
			c.ui.choice("Recover the first voice",commit.bind(c,z,i,rev))
		1:
			if c.book.has("sweep."+str(z)):
				commit(c,z,i,rev)
				return
			c.panel(title,"No antenna lock. Scan within 16 m on foot or by drone. A local cable can carry the recording instead.",back)
			c.ui.choice("Connect the service cable",commit.bind(c,z,i,rev))
		2:
			c.panel(title,"A broken bridge between two contacts. A fresh splice uses ordinary wire. Winding a new coil by hand preserves stock.",back)
			if c.book.d.stock.get("Wire",0)>0:
				c.ui.choice("Fit one wire   /   Restore 25 rover charge",commit.bind(c,z,i,rev,true))
			c.ui.choice("Wind a coil   /   Keep the wire",commit.bind(c,z,i,rev))
		3:
			var gap:int = INTERVALS[z]
			c.panel(title,"The reply repeats at %d, %d and %d seconds. Set the interval between taps."%[z,z+gap,z+gap*2],back)
			for n in [6,7,9,11,13]:
				c.ui.choice("%d seconds"%n,commit.bind(c,z,i,rev) if n==gap else mismatch.bind(c))
	c.ui.choice("Step away",back)
static func mismatch(c) -> void:
	c.panel("Signal drift","The first tap marks the start. Subtract its time from the second tap.",c.resume)
	c.ui.choice("Tune again",visit.bind(c))
	c.ui.choice("Step away",c.resume)
static func commit(c,z:int,i:int,rev:int,spend:=false) -> void:
	if not live(c.book) or c.yard.zone!=z or count(c.book,z)!=i or c.book.d.revision!=rev: return
	if c.mode!="foot" or c.player.position.distance_to(console(c,i))>3.2: return
	if spend:
		if i!=2 or c.book.d.stock.get("Wire",0)<1: return
		c.book.give("Wire",-1)
		c.car.charge = minf(140. if "Battery" in c.car.gear else 100.,c.car.charge+25.)
	c.book.fact(key(z,i))
	c.book.give("Alloy",1)
	if i==3: c.book.give(PARTS[z],2)
	c.book.d.log.append(TAPES[z][i])
	c.road.frontier.beacons[i].show()
	c.save_now()
	c.panel(Land.TITLES[z][i]+"   /   Online",TAPES[z][i],c.resume)
	c.radio.read(TAPES[z][i])
	c.host.sound.signal_tone(true)
	c.ui.copy("Recovered 1 alloy"+(" and 2 "+PARTS[z] if i==3 else ""),c.ui.MINT)
	if i<3:
		c.ui.choice("Line up rover for "+Land.TITLES[z][i+1],continue_trip.bind(c))
	else: c.ui.choice("Return to Haven",c.abandon)
	c.ui.choice("Stay here",c.resume)
	c.ui.choice("Review recordings",planner.bind(c))
static func continue_trip(c) -> void:
	c.driving = true
	c.recover()
	c.resume()
