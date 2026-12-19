extends Node3D

const Route = preload("res://world/route.gd")
const Batch = preload("res://world/batch.gd")
const Landmarks = preload("res://world/landmarks.gd")
const SEED := 73019
const SANDSTONE := [Color("8c5041"), Color("a65b3d"), Color("703f37"), Color("b96b47"), Color("cd8554")]
var rng := RandomNumberGenerator.new()
var stations := Landmarks.new()

func _ready() -> void:
	rng.seed = SEED
	_light()
	_ground()
	_rim()
	_ribs()
	_debris()
	add_child(stations)

func _light() -> void:
	var sky_paint := ShaderMaterial.new()
	sky_paint.shader = preload("res://world/sky.gdshader")
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	env.sky.sky_material = sky_paint
	env.sky.process_mode = Sky.PROCESS_MODE_QUALITY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("92b4df")
	env.ambient_light_energy = 0.52
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.fog_enabled = true
	env.fog_light_color = Color("84a8b7")
	env.fog_sky_affect = 0.
	env.fog_density = 0.0058
	env.fog_sun_scatter = 0.12
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var key := DirectionalLight3D.new()
	add_child(key)
	key.look_at(Vector3(0.42,-0.54,0.76))
	key.light_color = Color("ffdbad")
	key.light_energy = 1.06
	key.shadow_enabled = true
	key.directional_shadow_max_distance = 72.
	key.shadow_bias = 0.035
	key.shadow_normal_bias = 1.1

func _ground() -> void:
	var floor_mesh := Batch.new(self,"Shelf")
	# Single connected plane, 24 m run for a 4 m rise.
	for span: Vector2 in [Vector2(-25,112),Vector2(112,136),Vector2(136,505)]:
		var a := Route.point(Vector2(span.x,-25))
		var b := Route.point(Vector2(span.y,-25))
		floor_mesh.quad(a,b,b+Vector3.FORWARD*410.,a+Vector3.FORWARD*410.,Color.WHITE,Vector3.UP)
	var paint := ShaderMaterial.new()
	paint.shader = preload("res://world/trail.gdshader")
	paint.set_shader_parameter("anchors",PackedVector2Array(Route.POINTS))
	var mesh := floor_mesh.finish(paint,false)
	var collision := CollisionShape3D.new()
	collision.shape = mesh.mesh.create_trimesh_shape()
	floor_mesh.body.add_child(collision)

func _mesa(batch: Batch, p: Vector2, radius: float, height: float, solid: bool, distant := false) -> void:
	var base := Route.point(p) - Vector3.UP * minf(3.,radius*.4)
	var sides := rng.randi_range(6,9)
	var spin := rng.randf()*TAU
	var outline := PackedVector3Array()
	for k in sides:
		outline.append(Vector3.RIGHT.rotated(Vector3.UP,spin+TAU*k/sides)*rng.randf_range(.87,1.08))
	var prev := PackedVector3Array()
	var lift := height + Route.point(p).y-base.y
	var offset := Vector3(rng.randf_range(-.2,.2),0,rng.randf_range(-.2,.2))*radius
	var tints := rng.randf_range(.8,1.1)
	var profile := [Vector2(0,1.14),Vector2(.22,.91),Vector2(.32,.76),Vector2(.54,.73),Vector2(.56,.78),Vector2(.69,.76),Vector2(.72,.62),Vector2(.95,.58),Vector2(1,.42)]
	if distant:
		profile = [Vector2(0,1.5),Vector2(.52,.72),Vector2(.74,.48),Vector2(1,.08)]
	for i in profile.size():
		var level: Vector2 = profile[i]
		var center := base + Vector3.UP*lift*level.x + level.x*offset
		var ring := PackedVector3Array()
		for u in outline:
			ring.append(center + u*radius*level.y + Vector3.UP*rng.randf_range(-.01,.01)*lift)
		if i > 0:
			var color: Color = SANDSTONE[[0,0,1,2,4,1,3,0,4][i]] * tints
			if distant:
				color = Color("544e61") if i<3 else Color("bcc4c7")
			for k in sides:
				var j := (k+1)%sides
				var tint := color*rng.randf_range(.91,1.03)
				tint.a = 1.
				batch.quad(prev[k],prev[j],ring[j],ring[k],tint,outline[k])
				if i == profile.size()-1:
					batch.triangle(center,ring[k],ring[j],tint,Vector3.UP)
		prev = ring
	if solid:
		batch.collider(base+Vector3.UP*lift*.49,Vector3(radius*1.55,lift,radius*1.55),Basis(Vector3.UP,spin))

func _rim() -> void:
	var rim := Batch.new(self,"OuterRim")
	var peaks := Batch.new(self,"DistantRange")
	for side in 4:
		var corner: Vector2 = [Vector2.ZERO,Vector2(480,0),Vector2(480,360),Vector2(0,360)][side]
		var along := Vector2.RIGHT.rotated(PI*.5*side)
		var distance := 480 if side%2==0 else 360
		for i in range(0,distance,15):
			var p := corner+along*i
			_mesa(rim,p,rng.randf_range(13.,22.),rng.randf_range(8.,25.),true)
			_mesa(peaks,p+along.orthogonal()*rng.randf_range(55.,125.),rng.randf_range(29.,65.),rng.randf_range(41.,91.),false,true)
		rim.collider(Route.point(corner+along*distance*.5), Vector3(distance+6,80,4),Basis(Vector3.UP,PI*.5*side))
	rim.finish()
	peaks.finish(null,false)

func _ribs() -> void:
	var ribs := Batch.new(self,"Ribs")
	for group: Vector3 in [Vector3(53,18,10),Vector3(87,93,16),Vector3(144,20,18),
			Vector3(145,138,32),Vector3(234,97,20),Vector3(240,255,30),
			Vector3(312,151,24),Vector3(336,247,30),Vector3(437,173,18),
			Vector3(396,289,14),Vector3(431,328,23),Vector3(60,222,50),Vector3(169,295,42)]:
		for i in range(-4,5):
			var p := Vector2(group.x,group.y)+Vector2(i*group.z*.41,sin(i*.73)*group.z*.36)
			var r := group.z*rng.randf_range(.45,.85)
			if Route.distance_to_path(p) > r*1.32+7.:
				_mesa(ribs,p,r,r*rng.randf_range(.78,1.82),true)
	for i in 115:
		var p := Vector2(rng.randf_range(15.,465.),rng.randf_range(18.,342.))
		var radius := rng.randf_range(1.3,8.8)
		var course := Geometry2D.get_closest_point_to_segment(p,Vector2(19.,62.),Vector2(55.,76.))
		if Route.distance_to_path(p) > radius*1.42+8. and p.distance_to(course)>radius*1.6+6.:
			_mesa(ribs,p,radius,radius*rng.randf_range(.64,1.85),true)
	ribs.finish()

func _debris() -> void:
	for leg in Route.LAST:
		var batch := Batch.new(self,"Talus%d"%leg)
		var start: Vector2 = Route.POINTS[leg]
		var end: Vector2 = Route.POINTS[leg+1]
		var across := start.direction_to(end).orthogonal()
		for i in 215:
			var shift: float = rng.randf_range(2.8,22.) if i % 4 != 0 else rng.randf_range(.0,5.)
			var p := start.lerp(end,rng.randf())+across*shift*(-1 if i%3==0 else 1)
			if p.distance_to(Route.POINTS[0]) < 6.3 or p.distance_to(Route.POINTS[4]) < 6.:
				continue
			var d := Route.distance_to_path(p)
			if p.distance_to(Route.GATE)<7.:
				continue
			var r := rng.randf_range(.035,.16) if d<3.6 else pow(rng.randf(),3.)*.94+.1
			var pos := Route.point(p)
			var tint: Color = SANDSTONE[rng.randi()%5]
			if i%4==1 and d>3.:
				for k in 7:
					var u := Vector3.RIGHT.rotated(Vector3.UP,k*2.4)
					var top := pos+u*(.23*r)+Vector3.UP*r*rng.randf_range(.34,.93)
					var side := u.cross(Vector3.UP)*.067*r
					batch.triangle(pos+side,pos-side,top,Color("d69944"),u)
			else:
				var tilt := Basis.from_euler(Vector3(rng.randf_range(-.4,.4),rng.randf()*TAU,rng.randf_range(-.3,.3)))
				batch.box(pos,Vector3(r*1.45,r*.73,r),tint,tilt,r>.67)
		batch.finish()
