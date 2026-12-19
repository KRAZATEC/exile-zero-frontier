extends Node3D
const RATE := 16000
const COL := [Color("ff9752"),Color("83eff1"),Color("ffc258"),Color("ded5cb")]
var effects:Array[CPUParticles3D] = []
var tracks:Array[AudioStreamPlayer] = []
var volume := 1.
var active := 0
var reduced := false
var last := 0
func _ready() -> void:
	for i in (6 if OS.has_feature("mobile") else 10):
		var puff := CPUParticles3D.new()
		puff.emitting = false
		puff.one_shot = i!=0
		puff.explosiveness = .8 if i!=0 else .06
		puff.amount = 22 if i!=0 else 48
		puff.lifetime = .57
		puff.direction = Vector3.UP
		puff.spread = 70.
		puff.initial_velocity_min = 1.
		puff.initial_velocity_max = 4.5
		puff.gravity = Vector3(0,-10,0)
		puff.mesh = BoxMesh.new()
		puff.mesh.size = Vector3(.057,.065,.087)
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.vertex_color_use_as_albedo = true
		puff.mesh.material = mat
		add_child(puff)
		effects.append(puff)
	if DisplayServer.get_name()=="headless": return
	for i in 4:
		var player := AudioStreamPlayer.new()
		add_child(player)
		player.volume_db = -80.
		player.stream = synth(i)
		tracks.append(player)
func synth(kind:int) -> AudioStreamWAV:
	var sample := AudioStreamWAV.new()
	sample.mix_rate = RATE
	sample.format = AudioStreamWAV.FORMAT_16_BITS
	var n := RATE
	var data := PackedByteArray()
	data.resize(n*2)
	var rng := RandomNumberGenerator.new()
	rng.seed = 923+kind
	var lp := 0.
	for i in n:
		var t := float(i)/RATE
		var p := TAU*t
		var v := 0.
		match kind:
			0: v = .28*sin(56.*p+.18*sin(5.*p))+.12*sin(112.*p)+.042*sin(222.*p)
			1: v = .14*sin(186.*p)+.1*sin(188.*p)+.09*sin(372.*p+.38*sin(12.*p))
			2:
				lp = lerpf(lp,rng.randf_range(-1.,1.),.085)
				v = lp*.87+.03*sin(p*55.)
			3: v = .14*sin(103.*p)+.25*rng.randf_range(-1.,1.)
		data.encode_s16(i*2,int(32767.*v))
	sample.data = data
	sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
	sample.loop_end = n
	return sample
func cancel() -> void:
	for item in effects: item.emitting = false
	for player in tracks:
		player.stop()
		player.volume_db = -80.
func burst(at:Vector3,kind:int) -> void:
	active = (active%(effects.size()-1))+1
	var item := effects[active]
	item.global_position = at
	item.color = COL[kind]
	item.amount = 5 if reduced else 22
	item.restart()
	item.emitting = true
func mix(dt:float,rover,air:bool,storm:float,alert:float) -> void:
	var speed:float = absf(rover.speed())
	var dust:bool = rover.occupied and speed>3. and rover.contacts>0 and (rover.slip>.22 or rover.surface in [2,3,4])
	effects[0].global_position = rover.position+rover.basis.z*1.6-Vector3.UP*.52
	effects[0].color = COL[3]
	effects[0].emitting = dust and not reduced
	if tracks.is_empty(): return
	tracks[0].pitch_scale = .72+speed*.065
	tracks[1].pitch_scale = 1.+.026*sin(Time.get_ticks_msec()*.008)
	var target := [.23 if rover.occupied else 0.,.18 if air else 0.,storm*.26,.1 if dust else 0.]
	for i in tracks.size():
		if target[i]>0. and not tracks[i].playing: tracks[i].play()
		var level := db_to_linear(tracks[i].volume_db)
		var next := lerpf(level,target[i]*volume,minf(1.,dt*7.))
		if target[i]==0. and next<=.0002: tracks[i].stop()
		tracks[i].volume_db = linear_to_db(maxf(.0001,next))
