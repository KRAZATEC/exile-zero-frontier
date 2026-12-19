extends RefCounted
const SOS = [3,5,7,8,10]
const SUBJECT = {3:"Sela",5:"Olan",7:"Roof family",8:"Jun",10:"Nima"}
const PREV = {3:2,5:4,7:4,8:7,10:9}
const RISK = {3:2,5:3,7:3,8:2,10:3}
const FIELD = {3:"Tram clinic",5:"Lift bypass",7:"Upper terrace",8:"Ferry clinic",10:"Snow fence"}
const NEED = {3:"Fuse and thermal wrap",5:"Survey head and clear passage",7:"Roof parcel and drainage",8:"Ferry motor and open crossing",10:"Transmitter and radio repair"}
const BAY = {3:"Signal desk   /   Survey head after Last Tram",5:"Clock bench   /   Relay after Paper Mountain",7:"Upper terrace   /   Ferry call",8:"Clinic   /   Winter liner",10:"Radio desk   /   Network clock run"}
const LOCATED = {3:"scan",5:"locate",7:"scan",8:"ferry",10:"radio"}
const SOURCE = {3:"Bracelet",5:"Air line",7:"Bracelet",8:"Clinic link",10:"Radio fix"}
const ROSTER = [3,5,8,10]
static func known(b,id:int) -> bool:
	return id in SOS and (b.done(PREV[id]) or b.d.id==id or b.done(id))
static func tick(b,dt:float) -> void:
	if not b.d.has("elapsed_calls"): b.d.elapsed_calls = {}
	for id in SOS:
		if known(b,id) and not b.done(id) and not b.has("%d.board"%id):
			var key := str(id)
			b.d.elapsed_calls[key] = b.d.elapsed_calls.get(key,0.)+dt
static func valid(d:Dictionary) -> bool:
	if d.has("play_time") and (typeof(d.play_time) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(float(d.play_time)) or d.play_time<0): return false
	if d.has("elapsed_calls"):
		if not d.elapsed_calls is Dictionary: return false
		for key in d.elapsed_calls:
			var age = d.elapsed_calls[key]
			if key not in ["3","5","7","8","10"] or typeof(age) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(age)) or age<0: return false
	if d.has("watch_call"):
		if typeof(d.watch_call) not in [TYPE_FLOAT,TYPE_INT] or d.watch_call!=int(d.watch_call): return false
		d.watch_call = int(d.watch_call)
		if d.watch_call not in SOS or not d.facts.has("done"+str(PREV[d.watch_call])) or d.facts.has("done"+str(d.watch_call)): return false
	for i in 4:
		var id := 20+i
		if (d.id==id or d.facts.has("done"+str(id))) and not d.facts.has("done"+str(ROSTER[i])): return false
		if d.id==id:
			if d.stage not in ["field","drive","return"] or d.facts.has("done"+str(id)): return false
			if d.stage=="drive" and d.step!=0: return false
			for j in d.step:
				if not d.facts.has("%d.%s"%[id,["listen","tune","light"][j]]): return false
	return true
static func age(b,id:int) -> float:
	return b.d.get("elapsed_calls",{}).get(str(id),0.)
static func risk(b,id:int) -> int:
	if b.done(id) or b.has("%d.board"%id) or (id==7 and b.has("7.drain")): return 0
	if b.has("%d.escort"%id) or b.has("%d.drop"%id): return 1
	return RISK[id]
static func order(b) -> Array:
	var ids := []
	for id in SOS:
		if known(b,id) and not b.done(id): ids.append(id)
	ids.sort_custom(func(a,bid):
		if risk(b,a)!=risk(b,bid): return risk(b,a)>risk(b,bid)
		if age(b,a)!=age(b,bid): return age(b,a)>age(b,bid)
		return a<bid)
	return ids
static func state(c,id:int) -> String:
	var b = c.book
	if b.done(id): return "Terrace safe" if id==7 else "Home"
	if b.has("%d.board"%id): return "Aboard"
	if id==7 and b.has("7.drain"): return "Terrace safe"
	if b.has("%d.escort"%id): return "Waiting" if c.waiting else "Following"
	if b.d.id==id and c.action()=="escort": return "Route clear"
	if b.has("%d.drop"%id): return "Supplied"
	if b.has("%d.%s"%[id,LOCATED[id]]): return "Located"
	return "Signal only"
static func evidence(c,id:int) -> String:
	var b = c.book
	var src:String = SOURCE[id]
	if b.has("%d.wired"%id): src = "Wired bracelet"
	elif b.has("%d.aerial"%id): src = "Drone bracelet"
	var text:String = FIELD[id]+"   /   "
	if b.done(id): return BAY[id]
	if b.has("%d.board"%id): return "Rover   /   Seat occupied, awaiting Haven intake"
	if b.d.id==id and c.following and c.follower:
		return "Escort   /   %d m away   •   Regroup within 3 m"%ceili(c.player.position.distance_to(c.follower.global_position))
	return text+(src+" confirmed" if b.has("%d.%s"%[id,LOCATED[id]]) else "Unconfirmed call")
static func summary(c) -> String:
	var ids := order(c.book)
	if ids.is_empty(): return "No outstanding rescue signals."
	var id:int = ids[0]
	return "First on watch   /   "+SUBJECT[id]+"   •   "+state(c,id)+"\n"+evidence(c,id)+"\n"+next(c,id)
static func next(c,id:int) -> String:
	if c.book.done(id): return BAY[id]
	if c.book.d.id==id: return c.goal()
	if id==5 and not c.book.available(5): return "Build the Survey head in Haven before departure."
	return NEED[id]
static func board(c) -> void:
	c.panel("Rescue operations","Highest exposure first. Older calls take priority within each group.\nTracking never changes your active assignment.",c.dispatch)
	var pending := order(c.book)
	if pending.is_empty(): c.ui.copy("No open calls. New signals appear as the network comes online.",c.ui.MINT)
	for id in pending:
		var stamp := int(age(c.book,id))
		var tag:String = ["Safe","Low","High","Critical"][risk(c.book,id)]
		var label:String = ("◆   " if c.book.d.get("watch_call")==id else "")+SUBJECT[id]
		c.ui.choice("%s    /    %s    •    %s    •    %02d:%02d"%[label,tag,state(c,id),stamp/60,stamp%60],detail.bind(c,id))
	c.ui.choice("Dispatch",c.dispatch)
	for id in SOS:
		if c.book.done(id): c.ui.choice(SUBJECT[id]+"   /   "+state(c,id)+"   •   "+FIELD[id],detail.bind(c,id))
static func detail(c,id:int) -> void:
	if not known(c.book,id): return
	var b = c.book
	c.panel(SUBJECT[id]+"   /   "+state(c,id),evidence(c,id)+"\n"+("Needs   /   "+NEED[id] if not b.done(id) else b.OUT[id]),board.bind(c))
	if not b.done(id):
		c.ui.copy(next(c,id),c.ui.MINT)
		if b.d.stage=="hub" and b.available(id): c.ui.choice("Review departure",c.brief.bind(id))
		if b.d.id==id: c.ui.choice("Resume",c.resume)
		if b.done(PREV[id]): c.ui.choice("Unpin" if b.d.get("watch_call")==id else "Pin on map",pin.bind(c,id))
	elif id in ROSTER:
		var follow := 20+ROSTER.find(id)
		if b.d.stage=="hub":
			c.ui.choice("Visit "+SUBJECT[id],c.resident.bind(id))
			if b.available(follow): c.ui.choice("Field request   /   "+b.NAMES[follow],c.brief.bind(follow))
		if b.done(follow): c.ui.copy("Rest station online   /   "+b.NAMES[follow],c.ui.MINT)
	c.ui.choice("Rescue operations",board.bind(c))
	for step in b.PLAN[id]:
		if b.has("%d.%s"%[id,step[0]]): c.ui.copy("✓   "+step[1],c.ui.MINT)
static func pin(c,id:int) -> void:
	if id not in SOS or not c.book.done(PREV[id]) or c.book.done(id): return
	var old = c.book.d.get("watch_call")
	if old==id: c.book.d.erase("watch_call")
	else: c.book.d.watch_call = id
	c.save_now()
	if c.save_error:
		if old==null: c.book.d.erase("watch_call")
		else: c.book.d.watch_call = old
	detail(c,id)
	if c.save_error: c.ui.copy("Pin could not be saved.",c.ui.GOLD)

