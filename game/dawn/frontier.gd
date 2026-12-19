extends Node3D
# Static ground remains authoritative. Only optional scenery rotates through the 64 m ring.
const Terrain = preload("res://crosswind/terrain.gd")
var source := "cache"
const Batch = preload("res://world/batch.gd")
const Strata = preload("res://production/strata.gd")
const WIDTH := [320,1800,750,520,800,1500]
const DEPTH := [240,1200,1080,520,650,1000]
const EAST := [96.,672.,288.,160.,304.,576.]
const CROSS := [48.,264.,56.,140.,180.,200.]
const TITLES := [
	["","","",""],
	["Kiln Six","The broken axle","Leeward cistern","Whistle stop"],
	["East platform","Bell exchange","Parliament Arcade","The night tram"],
	["Copper mouth","The blind shaft","Survey vault","Pressure gallery"],
	["Kite landing","The old nursery","Net yard","Low tide depot"],
	["Knotted flag","Wind recorder","The warm bench","Last weather post"]]
const ACCENT = ["ffab62","ff8136","ffcb78","a8cffe","60efc1","ff543e"]
const DARK := Color("172634")
const PALE := Color("dcdcca")
const MINT := Color("52e6cc")
var road
var zone := 0
var half_x := 0.
var mid := 0.
var first := 0.
var last := 0.
var outbound := 0.
var inbound := 0.
var index := Vector2i(888,888)
var cells := {}
var pending:Array[Vector2i] = []
var beacons:Array[Node3D] = []
var tint:Color
var clock := 0.
var radius := 2
var generation := 0
var retired := 0
var active := false
static var cache := {}
static var recent := []
func configure(parent) -> void:
	road = parent
	zone = road.zone
	tint = Color(ACCENT[zone])
	half_x = WIDTH[zone]*.5
	mid = road.length*.5
	first = mid-DEPTH[zone]*.5
	last = mid+DEPTH[zone]*.5
	outbound = road.length-64. if zone else 48.
	inbound = -CROSS[zone]
	radius = 1 if OS.has_feature("mobile") else 2
func margin(x:float,d:float) -> float:
	return minf(absf(absf(x)-EAST[zone]),minf(absf(d-outbound),absf(d-inbound)))
func outside(x:float,d:float) -> float:
	return minf(half_x-absf(x),minf(d-first,last-d))
func point(i:int) -> Vector3:
	return Vector3(EAST[zone]*(1. if i<2 else -1.),0.,-(outbound if i==0 or i==3 else inbound))
func ground() -> void:
	var key := Vector2i(zone,road.seed_id)
	if not cache.has(key):
		var baked = Terrain.take(zone,road.seed_id)
		if baked:
			cache[key] = [baked,baked.create_trimesh_shape()]
			source = "baked"
		else:
			cache[key] = bake()
			source = "generated"
		recent.append(key)
		if recent.size()>(2 if OS.has_feature("mobile") else 6): cache.erase(recent.pop_front())
	var body := StaticBody3D.new()
	add_child(body)
	body.set_meta("imprints",true)
	var terrain := MeshInstance3D.new()
	body.add_child(terrain)
	terrain.mesh = cache[key][0]
	terrain.material_override = road.land
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shape := CollisionShape3D.new()
	shape.shape = cache[key][1]
	body.add_child(shape)
	# Continuous subgrade across triangle boundaries. The mesh above it owns the surface.
	if zone:
		for d in [outbound,inbound]:
			wall(body,Vector3(0,-.154,-d),Vector3(EAST[zone]*2.+32.,.3,14.))
		for side in [1.,-1.]:
			wall(body,Vector3(EAST[zone]*side,-.154,-(outbound+inbound)*.5),Vector3(14.,.3,outbound-inbound+22.))
	for axis in [1.,-1.]:
		wall(body,Vector3(axis*half_x,0,-mid),Vector3(1,110,DEPTH[zone]))
		wall(body,Vector3(0,0,-mid+axis*DEPTH[zone]*.5),Vector3(WIDTH[zone],110,1))
func wall(body:StaticBody3D,at:Vector3,extent:Vector3) -> void:
	var block := CollisionShape3D.new()
	block.shape = BoxShape3D.new()
	block.shape.size = extent
	block.position = at
	body.add_child(block)
func bake() -> Array:
	var mesh := ArrayMesh.new()
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	var points := PackedVector3Array()
	var normals := PackedVector3Array()
	var colors := PackedColorArray()
	var tris := PackedInt32Array()
	var xs := [-half_x]
	var ds := [first]
	var k := -half_x
	while k<half_x:
		k = minf(half_x,k+(6. if absf(k)<96. else 12.))
		if xs.back()<0. and k>0.: k = 0.
		xs.append(k)
	k = first
	while k<last:
		k = minf(last,k+(4. if k> -80. and k<road.length+80. else 10.))
		ds.append(k)
	var width := xs.size()
	for j in ds.size():
		for i in width:
			var x:float = xs[i]
			var d:float = ds[j]
			var h:float = road.height(x,-d)
			points.append(Vector3(x,h,-d))
			var col := Color(road.palette[1 if zone==3 else 0]).lightened(.04+clampf(h*.006,-.04,.14))
			if zone and margin(x,d)<6.5 and absf(x)>32.: col = col.lerp(Color(road.palette[1]),.58)
			colors.append(col)
			normals.append(Vector3.UP)
			if i>0 and j>0:
				var n := points.size()-1
				tris.append_array(PackedInt32Array([n-width-1,n,n-width,n-width-1,n-1,n]))
	for j in range(1,ds.size()-1):
		for i in range(1,width-1):
			var n := j*width+i
			normals[n] = (points[n+1]-points[n-1]).cross(points[n+width]-points[n-width]).normalized()
	arrays[Mesh.ARRAY_VERTEX] = points
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = tris
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return [mesh,mesh.create_trimesh_shape()]

# Near cells, preview cells and retired-but-warm cells have disjoint ownership.
var reserve := {}
var expires := {}
var pinned := {}
var corridor:Array[Vector2i] = []
var epoch := 0
var events := []
var reused := 0
var released := 0
var wind := preload("res://crosswind/cover.gd").new()
static func cell(at:Vector3) -> Vector2i:
	return Vector2i(floori(at.x/64.),floori(at.z/64.))
func near(id:Vector2i) -> bool:
	var delta := (id-index).abs()
	return maxi(delta.x,delta.y)<=radius
func available(id:Vector2i) -> bool:
	return outside(id.x*64.+32.,-id.y*64.-32.)>= -32.
func track(id:Vector2i,state:String,reason:String) -> void:
	events.append([epoch,id,state,reason,Time.get_ticks_usec()])
	if events.size()>128: events.pop_front()
func schedule(id:Vector2i) -> void:
	if available(id) and not (cells.has(id) or reserve.has(id) or id in pending):
		pending.append(id)
		track(id,"requested","movement")
func update(at:Vector3,dt:=.01667,velocity:=Vector3.ZERO,anchors:Array=[],grip:=1.) -> void:
	clock += dt
	var next := cell(at)
	var speed := Vector2(velocity.x,velocity.z).length()
	var lead := minf(320.,speed*4.+speed*speed/(maxf(grip,.25)*13.))
	var forward:Array[Vector2i] = []
	if lead>1.:
		var axis := Vector3(velocity.x,0,velocity.z).normalized()
		for k in range(1,ceili(lead/30.)+1):
			var point := cell(at+axis*minf(lead,k*30.))
			if point!=next and not point in forward and available(point): forward.append(point)
	var pins := {}
	for pos in anchors:
		for dx in [-4.,4.]:
			for dz in [-4.,4.]:
				var id := cell(pos+Vector3(dx,0,dz))
				if available(id): pins[id] = true
	if next!=index or pins!=pinned or forward!=corridor:
		epoch += 1
		index = next
		pinned = pins
		corridor = forward
		for id in pending: track(id,"cancelled","new plan")
		pending.clear()
		for id in cells.keys():
			if near(id): continue
			reserve[id] = cells[id]
			cells.erase(id)
			retired += 1
		for id in reserve.keys():
			if near(id):
				cells[id] = reserve[id]
				reserve.erase(id)
				expires.erase(id)
				reused += 1
				track(id,"active","reuse")
			elif pinned.has(id) or id in corridor:
				expires.erase(id)
			elif not expires.has(id):
				expires[id] = clock+3.
				track(id,"draining","left ring")
		schedule(index)
		for id in pinned: schedule(id)
		for id in corridor: schedule(id)
		for r in range(1,radius+1):
			for x in range(-r,r+1):
				for z in range(-r,r+1):
					if maxi(absi(x),absi(z))==r: schedule(index+Vector2i(x,z))
	if not expires.is_empty():
		for id in expires.keys():
			var delta:Vector2i = (id-index).abs()
			var pressure := expires.size()>(16 if radius==1 else 32)
			if not pressure and (clock<expires[id] or maxi(delta.x,delta.y)<=radius+1): continue
			reserve[id].queue_free()
			reserve.erase(id)
			expires.erase(id)
			released += 1
			track(id,"absent","capacity" if pressure else "elapsed")
	if not pending.is_empty():
		var id:Vector2i = pending.pop_front()
		populate(id)
		if not near(id):
			reserve[id] = cells[id]
			cells.erase(id)
		track(id,"active","built")

func populate(id:Vector2i) -> void:
	var bucket := Node3D.new()
	add_child(bucket)
	cells[id] = bucket
	generation += 1
	var b := Batch.new(bucket,"Scenery")
	var rng := RandomNumberGenerator.new()
	rng.seed = road.stream_seed(zone,id.x*7919+id.y,"dressing",road.seed_id)
	var count := 0
	for i in 16:
		var x := float(id.x)*64.+rng.randf_range(2.,62.)
		var z := float(id.y)*64.+rng.randf_range(2.,62.)
		if absf(x)<60. or outside(x,-z)<0. or margin(x,-z)<18.: continue
		var p := Vector3(x,road.height(x,z)-.7,z)
		var height := rng.randf_range(.9,3.6)
		if i<3 and zone in [0,2,4]:
			var h := rng.randf_range(9.,43.)
			b.box(p+Vector3.UP*h*.5,Vector3(9,h,10),Color(road.palette[1]),Basis.IDENTITY,true)
			for side in [-1.,1.]:
				b.box(p+Vector3(4.56*side,h*.5,4.95),Vector3(.52,h,.55),DARK)
			b.box(p+Vector3.UP*h,Vector3(10,.58,11),tint)
			b.box(p+Vector3.UP*(h+1.6),Vector3(4,3,6),DARK)
			for j in int(h/4.):
				var q:Vector3 = p+Vector3.UP*(j*4.+2.)
				b.box(q,Vector3(9.45,.3,10.35),PALE)
				b.box(q+Vector3.UP*.75,Vector3(9.1,.9,10.1),tint if j%4==1 else DARK)
		elif i<4:
			b.collider(p+Vector3.UP*height*.55,Vector3(height*2.,height*1.45,height*1.8))
			Strata.outcrop(b,p,height*1.7,height*2.,rng.randi(),Color(road.palette[2]),zone==5,false)
		else:
			b.box(p+Vector3.UP*.36,Vector3(height*.55,height*.72,height*.46),Color(road.palette[3]),Basis.from_euler(Vector3(.2,rng.randf()*PI,.43)),height>1.85)
		count += 1
	if count: b.finish(road.cliff,false)
	if zone: wind.plant(self,bucket,id)

func network(book) -> void:
	if not zone: return
	var path := Batch.new(self,"Portal")
	for side in [-1.,1.]:
		for dx in range(16,int(EAST[zone]),12):
			for d in [outbound,inbound]:
				marker(path,Vector3(side*dx,0,-d),Vector3.RIGHT)
		for d in range(int(inbound)+12,int(outbound),12):
			marker(path,Vector3(EAST[zone]*side,0,-d),Vector3.FORWARD)
	path.finish(null,false)
	for i in 4: post(i,book)
func marker(b,p:Vector3,dir:Vector3) -> void:
	var axis := Basis(Vector3.UP,PI*.5 if dir.x else 0.)
	var a := p+Vector3.UP*.055
	b.box(a,Vector3(.16,.046,3.2),tint,axis)
	for s in [-1.,1.]:
		var q:Vector3 = p+axis.x*s*5.
		b.box(q+Vector3.UP*.38,Vector3(.15,.76,.15),DARK)
		b.box(q+Vector3.UP*.79,Vector3(.18,.21,.18),MINT)
func post(i:int,book) -> void:
	var anchor := Node3D.new()
	add_child(anchor)
	anchor.position = point(i)
	var b := Batch.new(anchor,"Station")
	var p := Vector3(0,0,-10.)
	anchor.rotation.y = -PI*.5 if i<2 else PI*.5
	b.ring(Vector3.UP*.06,3.3,3.6,tint,48)
	for s in [-1.,1.]:
		var q:Vector3 = p+Vector3(s*4.4,0,0)
		b.beam(q,q+Vector3(s*1.9,7,0),.55,DARK)
		b.box(q+Vector3(s*2.,7.6,0),Vector3(.54,1.55,.6),PALE)
		b.box(q+Vector3(s*2.,8.5,0),Vector3(.6,.4,.65),tint)
	b.box(p+Vector3.UP*5.8,Vector3(12.2,.8,4.),tint)
	b.box(p+Vector3.UP*5.32,Vector3(11.,.16,4.1),DARK)
	b.box(p+Vector3.UP*.62,Vector3(1.8,1.24,1.2),DARK,Basis.IDENTITY,true)
	b.box(p+Vector3.UP*1.32,Vector3(1.85,.21,1.23),PALE)
	for j in 7: b.box(p+Vector3(.22*j-.66,1.02,.63),Vector3(.135,.23,.07),MINT if j%2 else tint)
	var base := p+Vector3(7 if i%2 else -7,0,-7)
	match zone:
		1:
			for j in 3:
				var q:Vector3 = base+Vector3(0,0,-4*j)
				b.box(q+Vector3.UP*2.,Vector3(5,4,3.9),tint,Basis(Vector3.BACK,.18),true)
				for side in [-1.,1.]: b.box(q+Vector3(2.6*side,1,0),Vector3(1,2.1,2.1),DARK)
		2:
			for j in 3:
				var q:Vector3 = base+Vector3(0,4.*j,-4)
				b.box(q,Vector3(5,.4,13),DARK)
				b.collider(q+Vector3.UP*1.6,Vector3(4.8,3.3,12.6))
				for k in 6: b.box(q+Vector3(0,1.7,k*2.-5.),Vector3(4.8,3.,1.7),PALE if k%2 else tint)
		3:
			for j in 5:
				var q:Vector3 = base-Vector3(0,0,j*3.)
				b.box(q+Vector3.UP*6,Vector3(9,.65,1.1),PALE)
				for side in [-1,1]: b.box(q+Vector3(side*4,3,0),Vector3(.5,6,.5),DARK,Basis.IDENTITY,true)
		4:
			for j in 6:
				var q:Vector3 = base+Vector3(0,j*3.,-5.)
				b.box(q,Vector3(9,.46,12),PALE)
				b.box(q+Vector3.UP*1.5,Vector3(7,2.7,10),Color("27766e"),Basis.IDENTITY,true)
				b.box(q+Vector3.UP*2.,Vector3(7.15,.91,10.1),Color("ffd591"))
		5:
			b.beam(base,base+Vector3.UP*31.,.77,DARK)
			b.collider(base+Vector3.UP*15.,Vector3(.78,30.,.78))
			for j in 6:
				var q:Vector3 = base+Vector3.UP*(j*4.+6.)
				b.ring(q,1.,2.6,tint,20)
				b.box(q+Vector3.UP*.44,Vector3(.9,.72,.9),PALE)
	b.finish()
	var sign_text := Label3D.new()
	sign_text.text = "%02d   /   %s"%[i+1,TITLES[zone][i].to_upper()]
	sign_text.position = p+Vector3(0,4.34,1.34)
	sign_text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sign_text.font_size = 55
	sign_text.pixel_size = .009
	sign_text.visibility_range_end = 85.
	anchor.add_child(sign_text)
	if zone==3:
		var light := OmniLight3D.new()
		light.light_color = Color("ffca75")
		light.light_energy = 4.
		light.omni_range = 12.
		light.position = p+Vector3(0,3.,2.)
		light.distance_fade_enabled = true
		light.distance_fade_begin = 24.
		light.distance_fade_length = 16.
		anchor.add_child(light)
	var signal_lamp := Node3D.new()
	anchor.add_child(signal_lamp)
	var glow := Batch.new(signal_lamp,"RunningLight")
	for j in 4: glow.box(p+Vector3.UP*(6.9+j*.7),Vector3(1.8-j*.32,.24,.75),MINT)
	glow.finish(null,false)
	signal_lamp.visible = book.has("relay.%d.%d"%[zone,i])
	beacons.append(signal_lamp)
