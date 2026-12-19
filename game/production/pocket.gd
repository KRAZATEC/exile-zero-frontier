extends Node3D
# The envelope is immutable. Only the three keyed plugs can be removed.
const Batch = preload("res://world/batch.gd")
const Root := Vector3(-12,-4,-50)
const Step := .5
const Size := Vector3i(48,32,48)
const PLUG := Vector3i(2,6,3)
const ORE := Color("b77442")
const CHALK := Color("7cf3ea")
var job := -1
var surface := SurfaceTool.new()
var epoch := 0
var built := -1

func start(code:int,revision:int) -> void:
	epoch = revision
	job = WorkerThreadPool.add_task(sample.bind(code,revision),false,"Deepcore walls")
func sample(code:int,revision:int) -> void:
	# No scene tree access on the worker. Locate the two sign changes along each row.
	var noise := FastNoiseLite.new()
	noise.seed = code
	noise.frequency = .19
	noise.fractal_octaves = 3
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sign_x in [-1.,1.]:
		var previous := PackedVector3Array()
		for iz in range(Size.z+1):
			var z := Root.z+Step*iz
			var row := PackedVector3Array()
			for iy in range(Size.y+1):
				var y := Root.y+Step*iy
				var radius := 10.9+.25*sin(z*.44)+noise.get_noise_2d(z+sign_x*345.,y)*1.3-.055*pow(maxf(0.,y-3.),2.)
				radius = clampf(radius,9.65,11.96)
				var inner := floorf(radius/Step)*Step
				var a := inner-radius
				var b := inner+Step-radius
				row.append(Vector3(sign_x*lerpf(inner,inner+Step,-a/(b-a)),y,z))
				if iz==0 or iy==0: continue
				var points := [previous[iy-1],previous[iy],row[iy],row[iy-1]]
				var order := [0,1,2,0,2,3] if sign_x>0. else [0,2,1,0,3,2]
				var tint := Color("536580").lerp(Color("8997a0"),.5+.45*sin(y*3.+z*.32))
				for i in order:
					surface.set_color(tint)
					surface.add_vertex(points[i])
			previous = row
	surface.generate_normals()
	built = revision
func drain() -> void:
	if job>=0:
		WorkerThreadPool.wait_for_task_completion(job)
		job = -1
func _process(_dt:float) -> void:
	if job<0 or not WorkerThreadPool.is_task_completed(job): return
	drain()
	set_process(false)
	if built!=epoch: return
	var walls := MeshInstance3D.new()
	walls.mesh = surface.commit()
	walls.material_override = preload("res://production/strata.gd").material("basalt",3.,1.)
	walls.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(walls)
func _exit_tree() -> void:
	drain()

static func plug(site:Node3D,index:int,code:int) -> Node3D:
	var cell := Node3D.new()
	site.add_child(cell)
	var rock := Batch.new(cell,"Seam")
	var center := Vector3(index-1,1.5,-37.8)
	rock.collider(center,Vector3(.998,3,1.48))
	var rng := RandomNumberGenerator.new()
	rng.seed = code+index
	for y in PLUG.y:
		for x in PLUG.x:
			for z in PLUG.z:
				var p := center+Vector3(x*.5-.25,y*.5-1.25,z*.5-.5)
				var tint := Color("253a54").lerp(Color("647383"),rng.randf_range(.08,.82))
				var width := rng.randf_range(.46,.50)
				rock.box(p,Vector3(width,.48,.49),tint)
				if z!=2: continue
				var axis := Basis(Vector3.BACK,rng.randf_range(-.37,.37))
				rock.box(p+Vector3(0,0,.25),Vector3(.35,.27,rng.randf_range(.06,.16)),tint.lightened(.16),axis)
				if y==index+1 or y==4: rock.box(p+Vector3(0,.05,.34),Vector3(.25,.12,.06),ORE,axis)
		rock.box(center+Vector3(0,.5*y-1.26,.893),Vector3(.6,.056,.055),CHALK,Basis(Vector3.BACK,.49 if y%2 else -.49))
	rock.finish()
	return cell

