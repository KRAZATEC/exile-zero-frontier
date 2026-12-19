extends RefCounted

const ZONES = ["Haven Base","Iron Wasteland","Echo City","Deepcore Mines","Flooded District","Frost Peaks"]
const NAMES = ["Haven dispatch","The Lost Beacon","Towpath","Eleven Seconds","Last Tram","Shift Change","Paper Mountain","High Windows","The Ferry","Windward","A Long Pause","Unison","Home Signal","Place Settings","A Better Road","Ghost Fare","Aftershift","Letters Afloat","Clear Skies","Night Freight","The Third Bell","Breathing Room","The Night Landing","A Voice in Snow"]
const ZONE = [0,0,1,2,2,3,3,4,4,5,5,1,0,0,1,2,3,4,5,1,2,3,4,5]
const INTRO = [
	"Pick a route. Every signal we restore opens another way home.",
	"Bring the emergency module back to Haven.",
	"The east tower needs a charged capacitor. Follow the wheel tracks to the mast.",
	"The clinic signed off nine days ago. Something inside is still counting. Bring the small fuse. Leave the big pump alone.",
	"Sela needs a tram clock. The last car stopped between the platforms.",
	"Olan left a trail of silver chalk down the ore belt. Bring him to the lift.",
	"Three surviving oscillographs recorded the test. Align their traces to open the lab.",
	"There's a kite above the clinic. Someone on that roof knows our distress code.",
	"Jun can get the ferry moving. Find a motor and bring her through the lower ward.",
	"Check the relay and insulation. At the last shelter, take the red ladder.",
	"Nima's carrier signal cuts out at the wind farm. Find the missing transmitter.",
	"One independent clock in each network. Iron, Echo, then the flood clinic.",
	"One pump. Two futures. Compare the forecasts at Haven's physical selector.",
	"Three seats are still unmarked. Find the name plates at the bays.",
	"Fit a ramp plate to open the shorter haul back through Iron.",
	"The last driver left a card under the blind. Return it at the terminus.",
	"A punch roll under the side seam records who made it out of the mine.",
	"Deliver the dry bags to the two flood balconies.",
	"Register both leeward camps to reveal the lookout.",
	"Deliver freight to the east tower. Your best time is recorded. No late penalties.",
	"SELA   A child heard our tram bell in the fog and followed it to the wrong platform. Help me give the shelter a call of its own.",
	"OLAN   The east intake whistles when the lift runs. Read the old gauge and balance the two branches before the next shift.",
	"JUN   A nurse still comes down to the landing every night with a hand lamp. I want her to have both hands free.",
	"NIMA   My brother used to call in from the snow fence. He left a frequency scratched under the dial. Let’s put it back on air."]
const OUT = [
	"","The yard has power. Your rover is waiting.",
	"Echo answered. There's a rescue kit in the rack and a voice on the line.",
	"SELA   Good. Now listen to the space in between.\nATLAS   I classified the gaps as an error. Shall I play them back?",
	"SELA   Two different pulses. The tram clock proves it. The flood route is clear. Build the survey head to enter Deepcore.",
	"OLAN   The mine has a heartbeat of its own. I'll take you to the lab.",
	"IRI   That's my test number. I signed the run. I thought we'd stopped it.\nOLAN   We can isolate the clocks. Build a relay.",
	"The family is safe. The water has stepped down one terrace.",
	"JUN   The clinic is lit. Bring two seals to my bench for the climb.",
	"The clocks erased Olan’s deliberate delays. The synchronized pumps tore the mine apart.",
	"NIMA   The taps were local offsets. People were sending us the missing intervals.",
	"The clocks now agree. The pump is waiting at the fork.",
	"IRI   If you hear this, keep the light burning. We're coming home.",
	"Everyone has a place at the mess.","The shortcut saves 140 metres on the return.",
	"Patrol signals now appear on your tracker.","The ore cache is open at Haven.",
	"A new ferry stop is in service.","The ridge lookout is marked.","Freight received. Two alloy credited.",
	"SELA   Three notes. Even with my eyes shut I can find the shelter now. The Echo rest station is open.",
	"OLAN   Listen. That quiet is the sound of both pipes working. The mine rest station is open.",
	"JUN   I saw her carry two cups down to the ferry tonight. The ward rest station is open.",
	"NIMA   Someone answered. A whole line of tents along the fence. The ridge rest station is open."]
const PLAN = [
	[],[],
	[["capacitor","Secure capacitor",0,0],["east","Seat capacitor",0,16],["signal","Tune return signal",7,27]],
	[["fuse","Secure fuse and wrap",0,0],["scan","Scan Sela’s bracelet",0,16,1.6],["drop","Drop thermal wrap",0,16,1.6],["door","Open plant door past inspector",0,31],["cut1","Cut blue seam I",-1,37],["cut2","Cut blue seam II",0,37],["cut3","Cut blue seam III",1,37],["sample","Take exposed sample",0,41],["pump","Fit fuse and start pump",5,46],["escort","Open hatch for Sela",3,51],["board","Board Sela",0,0]],
	[["clock","Release tram brake",-6,19],["dial","Recover frozen clock",6,32],["junction","Patch in Sela’s analysis",0,48]],
	[["chalk","Read silver ore mark",-6,14],["locate","Trace Olan’s air line",5,27],["cut1","Cut seam I",-1,37],["cut2","Cut seam II",0,37],["cut3","Cut seam III",1,37],["lift","Light lift bypass",0,43],["escort","Help Olan out",0,51],["board","Board Olan",0,0]],
	[["a","Sample trace A   /   03 s",-6,14],["b","Sample trace B   /   14 s",6,24],["c","Sample trace C   /   25 s",-6,32],["align","Align traces",0,43],["strip","Recover phase strip",0,51]],
	[["scan","Scan family bracelet",0,16,1.6],["drop","Lower aid parcel",0,16,1.6],["drain","Drain upper terrace",4,28]],
	[["motor","Salvage ferry motor",-6,14],["ferry","Restore ferry power",5,27],["escort","Meet Jun at clinic",0,43],["board","Board Jun",0,0]],
	[["lock","Power ridge lock",-6,13],["climb","Climb the red ladder",0,24],["summit","Start summit beacon",0,32,4]],
	[["part","Recover transmitter",6,14],["radio","Repair the radio",-5,31],["escort","Signal Nima",2,43],["board","Board Nima",0,0]],
	[["iron","Install Iron clock",0,16],["echo","Install Echo clock",6,32],["quay","Install clinic clock",0,43]],
	[["selector","Compare settlements",0,12],["walk","Broadcast home signal",0,26]],
	[["one","Take first plate",-12,2],["two","Take second plate",11,6],["three","Take third plate",-6,15],["table","Set the table",9,0]],
	[["plate","Collect ramp plate",-7,12],["install","Attach ramp plate",5,27]],
	[["card","Find driver’s card",-6,19],["ticket","Return at terminus",0,48]],
	[["seam","Free the punch roll",-8,27],["roll","Read names at lift",0,43]],
	[["bag1","Deliver first bag",-6,14],["bag2","Deliver second bag",5,27]],
	[["camp1","Register south camp",-7,13],["camp2","Register north camp",6,42]],
	[["freight","Unload freight",0,16]],
	[["listen","Read the tram score",5,11],["tune","Play the shelter call",5,21],["light","Connect the shelter bell",5,29]],
	[["listen","Inspect the pressure plate",5,11],["tune","Balance the two pipes",5,21],["light","Start the air pump",5,29]],
	[["listen","Take the ferry light chart",5,11],["tune","Set the landing lights",5,21],["light","Raise the night lantern",5,29]],
	[["listen","Read the snow fence dial",5,11],["tune","Match the carrier wave",5,21],["light","Open the radio shelter",5,29]]]
const RESCUE = {3:"Sela",5:"Olan",8:"Jun",10:"Nima"}
const COST = {"Survey head":{"Sample":1,"Wire*":2},"Winter liner":{"Seal":2},"Clock relay":{"Strip":1,"Shard":2},"Tire sleeves":{"Alloy":3,"Polymer":1},"Field patch":{"Wire":1,"Alloy":1},"Filter":{"Alloy":2,"Ore":1},"Seal kit":{"Alloy":2,"Cloth":1},"Rack":{"Alloy":2,"Axle":1}}
const EFFECT = ["Open Deepcore","Reduce cold and unlock Frost","Isolate ridge clocks","Grip on snow","Repair 30 rover wear","Halve oxygen drain","Halve dust buildup","Extra cargo capacity"]
const DROP = ["","Axle","Wire","Ore","Cloth","Aerogel"]
var d = {"version":3,"revision":0,"name":"Iri","id":1,"step":0,"stage":"beacon","facts":{},"stock":{"Alloy":2,"Wire":1},"modules":[],"ending":"","difficulty":1,"day":660.0,"front":0.0,"seed":8061,"hp":100.0,"o2":120.0,"heat":0.0,"dust":0.0,"power":100.0,"wear":0.0,"charge":100.0,"tool":100.0,"timer":0.0,"best":0.0,"log":[]}
func has(key: String) -> bool:
	return d.facts.has(key)
func done(id:int) -> bool:
	return has("done"+str(id))
func fact(key:String) -> void:
	d.facts[key] = true
func give(key:String,n:int) -> void:
	d.stock[key] = int(d.stock.get(key,0))+n
func current() -> Array:
	if d.stage!="field" and d.stage!="load":
		return []
	return PLAN[d.id][d.step]
func zone() -> int:
	if d.id==11:
		return [1,2,4][mini(d.step,2)]
	return ZONE[d.id]
func available(id:int) -> bool:
	match id:
		19: return done(12)
		20,21,22,23: return done([3,5,8,10][id-20]) and not done(id)
		5: return done(4) and not done(5) and "Survey head" in d.modules
		7: return done(4) and not done(7)
		9: return not done(9) and "Winter liner" in d.modules and "Clock relay" in d.modules
	if id>=13 and id<=18:
		return done([1,2,3,5,7,9][id-13]) and not done(id)
	return id>1 and id<=12 and done(id-1) and not done(id)
func accept(id:int) -> bool:
	if d.id!=0 or not available(id):
		return false
	d.id = id
	d.step = 0
	d.timer = 0.
	d.stage = "load" if id in [2,3] else ("field" if zone()==0 else "drive")
	if id==9 and "Tire sleeves" not in d.modules:
		fact("loan")
	return true
func arrive() -> bool:
	if d.stage!="drive": return false
	fact("stop"+str(zone()))
	d.stage = "field"
	return true
func commit(key:String,rev:int) -> bool:
	if d.revision!=rev or current().is_empty() or current()[0]!=key:
		return false
	if key=="selector" and d.ending not in ["Ridge","Quay"]: return false
	fact("%d.%s"%[d.id,key])
	d.step += 1
	if d.step==PLAN[d.id].size():
		d.stage = "home" if zone()==0 else "return"
	elif key in ["capacitor","fuse"] or d.id==11:
		d.stage = "drive"
	return true
func intake() -> bool:
	if d.stage not in ["home","beacon","return"]: return false
	var id:int = d.id
	if id!=19 and done(id): return false
	if d.get("watch_call")==id: d.erase("watch_call")
	fact("done"+str(id))
	fact("receipt."+str(id))
	if RESCUE.has(id): fact(RESCUE[id]+".home")
	match id:
		2:
			give("Alloy",3)
			give("Polymer",1)
		3: give("Sample",1)
		4: give("Wire*",2)
		6:
			give("Strip",1)
			give("Shard",2)
		8: give("Seal",2)
		20,21,22,23:
			give(DROP[ZONE[id]],2)
			give("Alloy",2)
		16: give("Alloy",6)
		19:
			give("Alloy",2)
			if d.best<=0 or d.timer<d.best: d.best = d.timer
	d.id = 0
	d.step = 0
	d.stage = "hub"
	service()
	return true
func recover_cache(z:int) -> bool:
	if d.stage!="roam" or d.roam!=z or z<1 or z>5: return false
	var key := "cache"+str(z)
	if has(key) or not has("archive"+str(z)): return false
	fact(key)
	give(DROP[z],2)
	give("Alloy",2)
	d.tool = maxf(0.,d.tool-1.)
	return true

func service() -> void:
	d.hp = 100.
	d.o2 = 120.
	d.heat = 0.
	d.dust = 0.
	d.power = 100.
	d.charge = 100.
	d.tool = 100.
	d.wear = 0.
func quote(name:String) -> String:
	var lines := PackedStringArray()
	for key in COST[name]:
		var count:int = d.stock.get(key,0)
		lines.append("%s   %d  →  %d"%[key,count,count-COST[name][key]])
	return "     ".join(lines)
func craft(name:String,rev:int) -> bool:
	if d.id!=0 or d.revision!=rev or not COST.has(name) or name in d.modules: return false
	if name=="Field patch" and d.wear<=0: return false
	for key in COST[name]:
		if d.stock.get(key,0)<COST[name][key]: return false
	for key in COST[name]: give(key,-COST[name][key])
	if name=="Field patch": d.wear = maxf(0.,d.wear-30.)
	else: d.modules.append(name)
	d.revision += 1
	return true
func read_data(data:Dictionary) -> bool:
	# Migration only applies to the compact internal fixtures. The earlier public demos had no campaign saves.
	if data.get("version")==1 or data.get("version")==2:
		data = data.duplicate(true)
		if not data.get("facts") is Dictionary: return false
		if data.version==1:
			if data.get("rescued",false): data.facts["Sela.home"] = true
			data.erase("rescued")
			data.version = 2
		if data.version==2:
			if not data.get("cuts",[]) is Array: return false
			for cell in data.get("cuts",[]):
				if cell==1 or cell==2 or cell==3: data.facts["3.cut%d"%int(cell)] = true
			data.erase("cuts")
			for id in range(1,19):
				if data.facts.has("done"+str(id)): data.facts["receipt."+str(id)] = true
			data.version = 3
	if data.get("version")!=3: return false
	for required in ["id","step","revision","difficulty","seed","stage","stock","facts","modules","ending","log","hp","power","charge","o2","heat","dust","wear","tool","timer","best","day","front","name"]:
		if not data.has(required): return false
	if data.has("fronts"):
		if not data.fronts is Array or data.fronts.size()!=6: return false
		var weather = data.get("weather_zone")
		if not (weather is int or weather is float) or not is_finite(weather) or weather!=floor(weather) or weather<0 or weather>5: return false
		for phase in data.fronts:
			if not (phase is int or phase is float) or not is_finite(phase) or phase<0 or phase>=345.: return false
		data.weather_zone = int(data.weather_zone)
	for key in ["id","step","revision","difficulty","seed"]:
		if not (data[key] is float or data[key] is int): return false
		data[key] = int(data[key])
	if data.id<0 or data.id>=PLAN.size() or data.step<0 or data.step>PLAN[data.id].size(): return false
	if data.stage not in ["hub","load","drive","field","return","home","beacon","roam"]: return false
	if data.stage in ["field","load"] and data.step>=PLAN[data.id].size(): return false
	if not (data.stock is Dictionary and data.facts is Dictionary and data.modules is Array): return false
	if data.difficulty<0 or data.difficulty>2 or data.revision<0: return false
	if data.stage in ["hub","roam"] and data.id!=0: return false
	if data.stage=="beacon" and data.id!=1: return false
	if data.stage in ["field","drive","load","return","home"] and data.id<2: return false
	if data.stage in ["return","home"] and data.step!=PLAN[data.id].size(): return false
	if data.stage=="drive" and data.step>=PLAN[data.id].size(): return false
	if data.ending not in ["","Quay","Ridge"] or not data.log is Array: return false
	for field in ["hp","power","charge","o2","heat","dust","wear","tool","timer","best","day","front"]:
		if not (data[field] is int or data[field] is float) or not is_finite(float(data[field])) or data[field]<0: return false
	for amount in data.stock.values():
		if not (amount is int or amount is float) or amount<0 or amount>999999: return false
	var seen := {}
	for part in data.modules:
		if not part is String or seen.has(part): return false
		seen[part] = true
	if data.get("outfit") is Dictionary:
		var outfit:Dictionary = data.outfit
		if outfit.get("suit") not in ["haven","tide","ember","night"]: outfit.suit = "haven"
		for key in ["visor","kit","patch"]:
			outfit[key] = clampi(int(outfit.get(key,0)),0,3 if key=="visor" else 2)
		for key in ["face","hair","helmet"]:
			outfit[key] = clampi(int(outfit.get(key,0)),0,1 if key=="helmet" else 3)
		outfit["call"] = str(outfit.get("call","Iri")).left(14)
	else: data.erase("outfit")
	if data.stage=="roam":
		if int(data.get("roam",-1)) not in [1,2,3,4,5]: return false
		data.roam = int(data.roam)
	if data.has("lift_park"):
		var park = data.lift_park
		if not (data.has("interior") or data.has("mine")) or not park is Array or park.size()!=4: return false
		for v in park:
			if typeof(v) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(v) or absf(v)>2400.: return false
		if absf(park[1])>32. or absf(park[3])>PI+.01: return false
	if data.has("interior"):
		if not data.interior is bool or not data.interior or data.stage!="roam" or data.get("survey",false) or not data.facts.has("stop"+str(data.roam)): return false
	for z in range(1,6):
		for n in [1,2]:
			if data.facts.has("shaft.%d.%d"%[z,n]) and not data.facts.has("shaft.%d.%d"%[z,n-1]): return false
	if data.has("landing"):
		var pier = data.landing
		if not (pier is int or pier is float) or pier not in [0,1,2,0.,1.,2.]: return false
		data.landing = int(pier)
	for k in range(1,5):
		if data.facts.has("kite."+str(k)) and not data.facts.has("kite."+str(k-1)): return false
	if data.has("compact_rock") and not data.compact_rock is bool: return false
	if data.has("mine") and (not data.mine is bool or not data.mine or data.stage!="roam" or data.roam!=3 or data.has("interior") or data.get("survey",false) or not data.facts.has("stop3")): return false
	if data.has("seam") and not preload("res://breakline/seam.gd").new().restore(data.seam): return false
	if not preload("res://homeward/signals.gd").valid(data): return false
	d = data
	return true
