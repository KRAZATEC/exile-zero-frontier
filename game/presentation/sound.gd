extends Node

# Original PCM synthesized once per session. No external samples or streams.
const RATE := 22050
var tap := AudioStreamPlayer.new()
var steps := AudioStreamPlayer.new()
var relay := AudioStreamPlayer.new()
var bed := AudioStreamPlayer.new()
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed = 177
	for channel in [steps,relay,bed,tap]:
		add_child(channel)
	tap.stream = _sample(.92,4)
	steps.stream = _sample(.18,0)
	bed.stream = _sample(8.,1)
	if DisplayServer.get_name() != "headless":
		bed.play()

func _sample(seconds: float, kind: int) -> AudioStreamWAV:
	var track := AudioStreamWAV.new()
	track.format = AudioStreamWAV.FORMAT_16_BITS
	track.mix_rate = RATE
	var count := int(seconds*RATE)
	var bytes := PackedByteArray()
	bytes.resize(count*2)
	var filtered := 0.
	var notes := [329.63,493.88,554.37,659.26]
	for i in count:
		var t := float(i)/RATE
		filtered = lerpf(filtered,rng.randf_range(-1.,1.),.036)
		var wave := 0.
		if kind==0:
			wave = (.12*sin(TAU*(99.-180.*t)*t)+.51*filtered)*exp(-31.*t)
		elif kind==1:
			wave = .087*filtered*(.7+.29*sin(TAU*t/8.))+.009*sin(TAU*t*110.)+.007*sin(TAU*t*165.25)
		elif kind == 4:
			wave = .29*sin(TAU*1321.*t)*exp(-12.*t) + .15*sin(TAU*1856.*t)*exp(-9.*t)
			wave += .18*sin(TAU*201.*t)*exp(-21.*t)
		else:
			for j in (4 if kind==3 else 3):
				var dt: float = t-[.0,.15,.3,.61][j]
				if dt>0.:
					wave += (.115*sin(TAU*notes[j]*dt)+.022*sin(TAU*2.01*notes[j]*dt))*minf(1.,dt*90.)*exp(-3.7*dt)
		bytes.encode_s16(i*2,int(wave*32767.))
	track.data = bytes
	if kind==1:
		track.loop_mode = AudioStreamWAV.LOOP_FORWARD
		track.loop_end = count
	return track

func _exit_tree() -> void:
	stop_all()

func stop_all() -> void:
	tap.stop()
	steps.stop()
	relay.stop()
	bed.stop()

func set_level(volume: float) -> void:
	for channel in [steps,relay,bed,tap]:
		channel.volume_db = linear_to_db(maxf(.00001,volume))

func mute(value: bool) -> void:
	for channel in [steps,relay,bed,tap]:
		channel.stream_paused = value

func knock() -> void:
	if DisplayServer.get_name()!="headless":
		tap.play()

func footfall() -> void:
	if DisplayServer.get_name()=="headless":
		return
	steps.pitch_scale = rng.randf_range(.87,1.08)
	steps.play()

func signal_tone(completed: bool) -> void:
	if DisplayServer.get_name()=="headless":
		return
	relay.stream = _sample(2.,3 if completed else 2)
	relay.play()
