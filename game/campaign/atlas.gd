extends RefCounted
const INTENTS := ["Objective","Route","Equipment","Resources","Rescue","Hazards","Discovery"]
const PATTERNS := [["goal","next","mission","objective"],["where","direction","route","path","lost"],["drone","tool","rover","equipment","control"],["stock","wire","resource","alloy","craft","polymer","inventory","resources"],["rescue","sela","olan","jun","nima","priority","urgent","family","bracelet","survivor","passenger","residents"],["danger","air","hazard","weather","oxygen","cold","storm","dust"],["archive","discovery","signal"]]
var requests:Array[int] = []
var serial := 0
var live := {}
var failures := 0
var cooldown := 0
func classify(question:String) -> int:
	var words := question.left(240).to_lower()
	for ch in [".",",","?","!",":","-","/","’","'","\n","\t"]: words = words.replace(ch," ")
	var tokens := words.split(" ",false)
	for i in [4,5,3,2,6,1,0]:
		for word in PATTERNS[i]:
			if word in tokens: return i
	return 0
func cancel() -> void: live.clear()
func brief(question:String,rev:int,facts:Array,now:int) -> Dictionary:
	while not requests.is_empty() and now-requests[0]>=60000: requests.pop_front()
	if requests.size()>=6 or question.strip_edges().is_empty() or now<cooldown or not live.is_empty() or question.length()>240 or "@" in question or "://" in question: return {}
	for ch in question:
		if ch.unicode_at(0)<32: return {}
	requests.append(now)
	serial += 1
	live = {"v":1,"id":"q"+str(serial),"rev":rev,"allowed":INTENTS.duplicate(),"facts":facts.duplicate(),"ask":question,"locale":"en","deadline":now+3000}
	var request := live.duplicate(true)
	request.erase("deadline")
	return request
# A provider can only select an authored response. No free-form response is rendered.
func resolve(reply:Variant,revision:int,now:int) -> int:
	if live.is_empty(): return -1
	var job := live
	live = {}
	if reply is Dictionary and reply.size()==6 and reply.has_all(["v","id","rev","intent","refs","line"]):
		if reply.v==1 and reply.id==job.id and reply.rev==revision and revision==job.rev and now<=job.deadline and reply.intent in job.allowed and reply.line is String and reply.line.length()<=180 and reply.refs is Array and not reply.refs.is_empty():
			var valid:bool = reply.line==reply.intent
			for ref in reply.refs:
				if not ref in job.facts: valid = false
			if valid:
				failures = 0
				return INTENTS.find(reply.intent)
	failures += 1
	if failures>=2:
		cooldown = now+60000
		failures = 0
	return -1
