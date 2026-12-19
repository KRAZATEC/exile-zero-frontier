extends Node3D

const Strata = preload("res://production/strata.gd")
var pads := preload("res://crosswind/pads.gd").new()
var frontier := preload("res://dawn/frontier.gd").new()
var land:ShaderMaterial
var cliff:ShaderMaterial
const Batch = preload("res://world/batch.gd")
const PALETTES := [
	["b38361","886047","ce9469","805c49"],
	["ab6542","80442d","cb8956","713828"],
	["585977","3e4055","aaa4b0","57566b"],
	["353446","252837","665875","40384c"],
	["526d70","38545b","72a193","436165"],
	["c7e0e6","869db8","dcecf6","7788ac"]]
const LENGTH := [0.,310.,850.,144.,226.,440.]
const SURFACE := [0,3,1,2,1,4]
var seed_id := 8061
var zone := 0
var length := 0.
var noise := FastNoiseLite.new()
var lamps: Array[MeshInstance3D] = []
var palette: Array
var props: Array[Node3D] = []
var return_wave := -1.
var rig: Node3D
var home: bool
var travel_z := 0.
var restored := false
var enabled := true

static func stream_seed(z: int,tile: int,channel: String,seed_code: int) -> int:
	return ("nacre.%d/%d/0/%d/%s/1"%[z,seed_code,tile,channel]).sha256_text().left(8).hex_to_int() & 0x7fffffff

func ridge(d: float) -> float:
	if zone!=2 or d<80. or d>length-80.:
		return 0.
	var f := (d-80.)/(length-160.)
	return -34.*pow(sin(PI*f),2.)

func _init() -> void:
	add_child(frontier)

func height(x: float,z: float) -> float:
	if frontier.road==null or frontier.zone!=zone: frontier.configure(self)
	var d := -z
	var clearance := absf(x)-30.
	if d>length-44. or d<44.:
		clearance = absf(x)-54.
	if zone==2:
		clearance = minf(clearance,absf(x-ridge(d))-14.)
	var blend := smoothstep(0.,30.,clearance)
	var value := 7.+noise.get_noise_2d(x,z)*18.+noise.get_noise_2d(x*5.,z*5.)*2.
	var road := 0.
	if zone==2:
		road = 5.*smoothstep(0.,20.,-ridge(d))*(1.-smoothstep(5.,19.,absf(x-ridge(d))))*smoothstep(6.,19.,-x)
	var ground := blend*clampf(value,-3.,19.)+road
	if zone and absf(x)>22.:
		ground *= smoothstep(29.,52.,frontier.margin(x,d))
	if zone and absf(x)<28. and d<0.: ground = 0.
	var edge := 1.-smoothstep(2.,25.,frontier.outside(x,d))
	return ground+edge*19.

func configure_terrain(region:int,seed_code:int) -> void:
	zone = region
	seed_id = seed_code
	length = LENGTH[zone]
	home = zone==0
	palette = PALETTES[zone]
	noise.seed = stream_seed(zone,0,"height",seed_id)
	noise.frequency = .008
	frontier.configure(self)

var scatter_cursor := -128
var composed := false
func build(region:int,seed_code:=8061) -> void:
	begin_road(region,seed_code)
	finish_road()

func begin_road(region:int,seed_code:int) -> void:
	configure_terrain(region,seed_code)
	land = Strata.material(["regolith","regolith","basalt","basalt","basalt","frost"][zone],6.,.15,true)
	cliff = Strata.material("basalt",9.,1.)
	frontier.ground()
	land.set_shader_parameter("route",Vector4(frontier.EAST[zone],frontier.outbound,frontier.inbound,length))
	land.set_shader_parameter("metal",1. if zone in [2,4] else .3)

func scatter(start:int,counter:int) -> void:
	var props_batch := Batch.new(self,"Cell"+str(counter))
	var placed := false
	var rng := RandomNumberGenerator.new()
	rng.seed = stream_seed(zone,start,"scatter",seed_id)
	for i in 52:
		var d := rng.randf_range(start,start+64)
		var side := -1. if i%2==0 else 1.
		var size_m := rng.randf_range(.08,.55) if i<38 else rng.randf_range(1.4,5.8)
		var x := side*rng.randf_range(13.,76.)
		if frontier.outside(x,d)<3. or (zone and frontier.margin(x,d)<15.) or absf(x)<18. or absf(x-ridge(d))<11. or (absf(x)<36. and (d<42. or d>length-42.)):
			continue
		var p := Vector3(x,height(x,-d),-d)
		var axes := Basis.from_euler(Vector3(.14,rng.randf()*PI,.12))
		placed = true
		Strata.outcrop(props_batch,p,size_m,size_m*1.13,seed_id+start*71+i,Color(palette[2+i%2]),zone==5,size_m>2.)
		if size_m>1.5: props_batch.collider(p+Vector3.UP*size_m*.33,Vector3(1.5,1.2,1.3)*size_m,axes)
	if not placed:
		props_batch.body.free()
		return
	props_batch.finish(cliff)
	props_batch.body.set_meta("center",start+32.)
	props.append(props_batch.body)

func stage_cell() -> void:
	if composed: return
	if scatter_cursor<=int(length)+128:
		scatter(scatter_cursor,props.size())
		scatter_cursor += 64
		return
	compose()
	composed = true

func finish_road() -> void:
	while not composed: stage_cell()

func compose() -> void:
	var sky := Batch.new(self,"Horizon")
	var rng := RandomNumberGenerator.new()
	rng.seed = stream_seed(zone,0,"ridges",seed_id)
	for i in 104:
		var a := i*TAU/104.
		var p := Vector3(cos(a)*(frontier.half_x+45.)*1.38,-7.,sin(a)*(frontier.DEPTH[zone]*.5+45.)*1.38-length*.5)
		var h := rng.randf_range(29.,86.)
		var rad := rng.randf_range(14.,42.)
		Strata.outcrop(sky,p,rad,h,seed_id+i,Color(palette[3]).lightened(.04*(i%4)),zone==5)
	sky.finish(cliff,false)
	if not home:
		_tracks()
		pads.build(self)

func _tracks() -> void:
	var road := Batch.new(self,"TireTracks")
	Strata.road_dress(road,zone,length)
	for n in range(0,int(length)-1,3):
		var lines := [0.]
		if zone==2 and absf(ridge(n))>.6:
			lines.append(ridge(n))
		for center in lines:
			for side in [-1,1]:
				var x: float = center+side*.91
				var x2 := x+(ridge(n+3.)-ridge(n) if center!=0. else 0.)
				var a := Vector3(x,height(x,-n)+.032,-n)
				var b := Vector3(x2,height(x2,-n-3)+.032,-n-3)
				var half := Vector3.RIGHT*.144
				road.quad(a-half,a+half,b+half,b-half,Color(palette[1]),Vector3.UP)
			if n%12==0:
				road.box(Vector3(center,height(center,-n)+.044,-n),Vector3(.14,.026,3.),Color("f9bd66"))
		if n%24==0 and n>8 and n<length-14.:
			if absf(n-frontier.outbound)<11. or (zone==2 and absf(ridge(n)+6.5)<5.): continue
			var x := 6.5 if n%48==0 else -6.5
			if zone==2 and ridge(n)< -10. and n%48==0:
				var x3 := ridge(n)-4.2
				var flag := Vector3(x3,height(x3,-n),-n)
				road.box(flag+Vector3.UP*1.2,Vector3(.13,2.4,.12),Color("1e3345"))
				road.box(flag+Vector3.UP*2.15,Vector3(.63,.48,.12),Color("f99036"))
			var p := Vector3(x,height(x,-n),-n)
			road.box(p+Vector3.UP*.83,Vector3(.28,1.66,.3),Color("273344"),Basis.IDENTITY,true)
			road.box(p+Vector3.UP*.94,Vector3(.3,.26,.32),Color("ff6328"))
			var lamp := Batch.new(self,"RunningLight")
			lamp.box(p+Vector3.UP*1.62,Vector3(.34,.42,.34),Color.WHITE)
			var light := StandardMaterial3D.new()
			light.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			light.albedo_color = Color("ffbc66")
			lamps.append(lamp.finish(light,false))
	road.finish(null,false)

func update_cells(at:Vector3,returning:bool,dt:=.01667,velocity:=Vector3.ZERO,anchors:Array=[],grip:=1.) -> void:
	frontier.update(at,dt,velocity,anchors,grip)
	for cell in props:
		cell.visible = absf(cell.get_meta("center")+at.z)<(120. if OS.has_feature("mobile") else 206.)
	for lamp in lamps:
		if returning and not lamp.has_meta("lit"):
			var center: Vector3 = lamp.mesh.get_aabb().get_center()
			if center.z<at.z+42.:
				lamp.material_override.albedo_color = Color("5affea")
				lamp.set_meta("lit",true)
