extends Node
# The music stems are rendered from the same sample clock at 80 BPM.
const CHANNELS = ["Ambience","Foley","Motors","Machines","Dialogue","Radio","UI","Music"]
const STEMS = ["drift","interval","answer","wheel","haven"]
const LEVELS := [0.,.25,.5,.75,1.]
const VOICES := {"ATLAS":[0,.86,.95],"IRI":[1,1.04,1.02],"SELA":[1,.92,.94],"OLAN":[0,.77,.91],"JUN":[1,1.13,.97],"NIMA":[1,.97,.88]}
const LINES := {
	"2.east":"IRI   Still warm. Who changed this capacitor before us?",
	"2.signal":"ATLAS   Echo is returning your call. The reply is eleven seconds late.",
	"3.fuse":"SELA   If you hear this, bring the little fuse. Leave the big pump alone.",
	"3.scan":"ATLAS   One bracelet above the waterline. Signal confirmed.",
	"3.drop":"SELA   You heard me?\nIRI   Every eleven seconds.",
	"3.door":"SELA   Look for the blue fractures. The silver rails hold the roof.",
	"3.sample":"IRI   The ore rings when I touch it. Can you hear that?",
	"3.pump":"SELA   Pressure falling. I can get to the ramp.",
	"3.escort":"SELA   Don't hurry. I haven't stood up in nine days.",
	"3.board":"SELA   I thought I'd forgotten what a motor sounded like.",
	"4.clock":"SELA   Read the clock on the tram. Ignore the hands. Listen for the brake.",
	"4.dial":"IRI   Both hands are still. The brake keeps counting.",
	"4.junction":"SELA   Two pulses. One in the iron, one in the water.",
	"5.chalk":"OLAN   White marks mean good air. Follow the silver rail.",
	"5.locate":"OLAN   I can hear your boots. Three thin seams between us.",
	"5.lift":"OLAN   There goes the lift. Leave it running for the late shift.",
	"5.escort":"OLAN   Mind the collar. Stay where I can see you.",
	"6.a":"OLAN   The first line is the test you sent from orbit.",
	"6.b":"OLAN   The second is the mine replying through the piers.",
	"6.c":"IRI   And that last one is the clinic. Same gap, twice.",
	"6.align":"IRI   That's my signature on the strip. I approved the common clock.",
	"7.scan":"JUN   The kite is theirs. Watch the little one wave.",
	"7.drop":"JUN   Parcel in the basket. They're out of the wind.",
	"8.motor":"JUN   It ran the first ferry. It'll run the last one too.",
	"8.ferry":"JUN   Look down. The old tide marks are showing again.",
	"8.escort":"JUN   Save me a seat. I can fit that winter liner at Haven.",
	"9.lock":"OLAN   Separate clocks are holding. You're clear to climb.",
	"9.summit":"IRI   I signed that test. I assumed every district could share one clock.",
	"10.part":"NIMA   Try the other side of the transmitter. My name is on it.",
	"10.radio":"NIMA   I heard your confession, Iri. Now listen to their answer.",
	"10.escort":"NIMA   They're calling the roll. Nobody left behind.",
	"11.iron":"IRI   Iron is keeping its own time.",
	"11.echo":"SELA   Echo has its interval back. One clock left.",
	"11.quay":"JUN   The clinic is steady. You can move the final pump now.",
	"12.selector":"ATLAS   The last pump has accepted your assignment.",
	"12.walk":"IRI   If you hear this, keep the light burning. We're coming home."
}
const Spanish = preload("res://signal/spanish.gd")
const Arrivals = preload("res://link/network.gd")
var spanish := false
var translated := {}
var clips := {}
func register_take(line:String,token:String) -> void:
	clips[line] = token
	clips[line.replace("\n","      ")] = token
func play_take(line:String) -> bool:
	if not clips.has(line): return false
	var locale := "es" if spanish else "en"
	var path := "res://signal/voice/%s/%s.ogg"%[locale,clips[line]]
	if not ResourceLoader.exists(path): return false
	var audio = load(path)
	if not audio is AudioStreamOggVorbis or audio.loop: return false
	var player := accents[4]
	player.bus = "Radio" if line.begins_with("ATLAS") else "Dialogue"
	player.volume_db = linear_to_db(scene_level)
	player.stream = audio
	player.play()
	return true
var es_voices := PackedStringArray()
var rooms:Array[AudioEffectReverb] = []
var cfg := ConfigFile.new()
func localized(line:String) -> String:
	return translated.get(line,line) if spanish else line
func configure_lines() -> void:
	for key in LINES:
		register_take(LINES[key],key)
		if Spanish.RADIO.has(key):
			translated[LINES[key]] = Spanish.RADIO[key]
			translated[LINES[key].replace("\n","      ")] = Spanish.RADIO[key].replace("\n","      ")
	for z in range(1,6):
		register_take(Arrivals.LINES[z],"arrival."+str(z))
		translated[Arrivals.LINES[z]] = Spanish.ARRIVALS[z]
func acoustics(dt:float,zone:int,inside:bool) -> void:
	var room:float = .74 if inside else [.34,.13,.65,.91,.56,.21][zone]
	var wet:float = .21 if inside else [.09,.035,.14,.24,.11,.05][zone]
	for effect in rooms:
		effect.room_size = move_toward(effect.room_size,room,dt*.85)
		effect.wet = move_toward(effect.wet,wet,dt*.36)

var levels := {}
var sources: Array[AudioStreamPlayer] = []
var accents: Array[AudioStreamPlayer] = []
var last_sample := {}
var bank := {}
var voices := PackedStringArray()
var enabled := false
var night := false
var ready_audio := false
var active := false
var clock := 0.
var duck := 0.
var bar := -1
var previous := -10
var live := [false,false,false,false,false]
var speech_id := 0
var spoken := false
var mirror := false
var style := 0
var scene_level := 1.
const PATH := "user://quiet-mix.cfg"
func init(host,tracks:Array) -> void:
	if DisplayServer.get_name()!="headless":
		cfg.load(PATH)
		if DisplayServer.has_feature(DisplayServer.FEATURE_TEXT_TO_SPEECH):
			voices = DisplayServer.tts_get_voices_for_language("en")
			es_voices = DisplayServer.tts_get_voices_for_language("es")
	configure_lines()
	spanish = cfg.get_value("player","spanish",false)==true
	enabled = cfg.get_value("player","speech",false)==true
	night = cfg.get_value("player","night",false)==true
	mirror = cfg.get_value("player","mirror",false)==true
	style = clampi(int(cfg.get_value("player","style",0)),0,2)
	for name in CHANNELS:
		if AudioServer.get_bus_index(name)==-1:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,name)
			AudioServer.set_bus_send(AudioServer.bus_count-1,"Master")
		levels[name] = clampi(int(cfg.get_value("mix",name,4)),0,4)
	if AudioServer.get_bus_effect_count(0)==0:
		var limiter := AudioEffectLimiter.new()
		limiter.ceiling_db = -1.
		AudioServer.add_bus_effect(0,limiter)
		var compressor := AudioEffectCompressor.new()
		compressor.ratio = 2.
		AudioServer.add_bus_effect(AudioServer.get_bus_index("Dialogue"),compressor)
	for name in ["Foley","Machines"]:
		var bus := AudioServer.get_bus_index(name)
		var room:AudioEffectReverb
		for index in AudioServer.get_bus_effect_count(bus):
			var effect = AudioServer.get_bus_effect(bus,index)
			if effect is AudioEffectReverb: room = effect
		if not room:
			room = AudioEffectReverb.new()
			room.wet = .06
			room.dry = 1.
			room.damping = .64
			AudioServer.add_bus_effect(bus,room)
		rooms.append(room)
	host.sound.steps.bus = "Foley"
	host.sound.relay.bus = "UI"
	host.sound.bed.bus = "Ambience"
	host.sound.tap.bus = "Radio"
	for i in tracks.size(): tracks[i].bus = ["Motors","Motors","Ambience","Motors","Music"][i]
	apply()
	if DisplayServer.get_name()=="headless": return
	for name in STEMS:
		var player := AudioStreamPlayer.new()
		player.bus = "Music"
		player.stream = load("res://production/"+name+".wav")
		player.volume_db = -80.
		add_child(player)
		sources.append(player)
	for kind in ["step","servo","tools","water"]:
		bank[kind] = []
		for i in 4:
			bank[kind].append(load("res://production/%s%d.wav"%[kind,i]))
	for i in 5:
		var player := AudioStreamPlayer.new()
		player.bus = ["Foley","Machines","Machines","Ambience","Dialogue"][i]
		add_child(player)
		accents.append(player)
	ready_audio = true
func apply() -> void:
	for name in CHANNELS:
		var index := AudioServer.get_bus_index(name)
		var value:float = LEVELS[levels[name]]
		var trim := -5. if night and name in ["Motors","Machines","Music","Ambience"] else 0.
		if name=="Music": trim -= duck*5.
		if name=="Motors": trim -= duck*3.
		AudioServer.set_bus_volume_db(index,linear_to_db(maxf(.0001,value))+trim)
		AudioServer.set_bus_mute(index,value==0.)
func adjust(key:String) -> void:
	if key=="spanish":
		halt()
		spanish = not spanish
		cfg.set_value("player","spanish",spanish)
	elif key=="speech":
		enabled = not enabled
		if not enabled: halt()
	elif key=="night": night = not night
	elif key=="mirror": mirror = not mirror
	elif key=="style": style = (style+1)%3
	else:
		levels[key] = (levels[key]+1)%LEVELS.size()
		cfg.set_value("mix",key,levels[key])
	cfg.set_value("player","speech",enabled)
	cfg.set_value("player","night",night)
	cfg.set_value("player","mirror",mirror)
	cfg.set_value("player","style",style)
	if ready_audio: cfg.save(PATH)
	apply()
func halt() -> void:
	if ready_audio and accents.size()>4 and is_instance_valid(accents[4]):
		accents[4].stop()
		accents[4].stream = null
	if spoken and ready_audio: DisplayServer.tts_stop()
	spoken = false
func read(line:String) -> void:
	if not ready_audio or not enabled or scene_level<=0.: return
	halt()
	if play_take(line): return
	var pool := voices
	if spanish and translated.has(line) and not es_voices.is_empty():
		line = localized(line)
		pool = es_voices
	if pool.is_empty(): return
	for row in line.split("\n"):
		var parts := row.split("   ",false,1)
		if parts.is_empty(): continue
		var speaker := parts[0].to_upper() if parts.size()==2 else "ATLAS"
		var options:Array = VOICES.get(speaker,VOICES.ATLAS)
		var level:float = LEVELS[levels.Radio if speaker=="ATLAS" else levels.Dialogue]*scene_level
		if level<=.001: continue
		speech_id += 1
		DisplayServer.tts_speak(parts[-1].trim_prefix("/   "),pool[options[0]%pool.size()],int(level*86.),options[1],options[2],speech_id)
		spoken = true
func play_event(kind:String,zone:int) -> void:
	if not ready_audio or scene_level<=0.: return
	var channel:int = ["step","servo","tools","water"].find(kind)
	var player := accents[channel]
	var n:int = (int(last_sample.get(kind,0))+randi_range(1,3))%4
	last_sample[kind] = n
	player.stream = bank[kind][n]
	player.pitch_scale = [1.13,.89,1.09,.82,.93,.73][zone]+n*.022
	player.volume_db = linear_to_db(scene_level*.54)
	player.play()
func landing(zone:int,downward:float) -> void:
	if not ready_audio or scene_level<=0.: return
	play_event("step",zone)
	var weight := smoothstep(3.,10.,downward)
	accents[0].pitch_scale *= lerpf(.96,.69,weight)
	accents[0].volume_db = linear_to_db(scene_level*lerpf(.61,.88,weight))
func silence() -> void:
	halt()
	for p in sources: p.stop()
	for p in accents: p.stop()
	active = false
	duck = 0.
	apply()
func _exit_tree() -> void:
	halt()
func tick(dt:float,c) -> void:
	if not ready_audio: return
	if c.playing() and c.yard: acoustics(dt,c.yard.zone,c.vault!=null)
	var speaking := accents[4].playing or (spoken and DisplayServer.tts_is_speaking())
	var fade := move_toward(duck,1. if speaking else 0.,dt*(16. if speaking else 3.33))
	if duck!=fade:
		duck = fade
		apply()
	if not c.playing() or c.ui.modal.visible:
		for p in sources: p.stream_paused = true
		return
	if not active:
		active = true
		clock = 0.
		bar = -1
		previous = -10
		for p in sources:
			p.stream_paused = false
			p.play()
	clock += dt
	var now := floori(clock/3.)
	if now!=bar:
		bar = now
		var state := [true,true,c.book.done(3) or c.book.d.stage=="return",c.driving or c.alarm>.05 or c.drone.visible,c.following or c.book.done(8) or c.yard.zone==0 and c.book.done(5)]
		if now-previous>=2 and state!=live:
			previous = now
			live = state
	for i in sources.size():
		var p := sources[i]
		p.stream_paused = false
		var goal := (.54 if i!=3 else .38)*scene_level if live[i] else .0001
		var next := move_toward(db_to_linear(p.volume_db),goal,dt*.8)
		p.volume_db = linear_to_db(maxf(.0001,next))
