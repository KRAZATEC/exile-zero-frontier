extends Node3D
# Ephemeral impressions only. The collision surface supplies the contact frame.
var pools:Array[MultiMesh] = []
var cursor := [0,0]
var strikes := [-1,-1]
var wheel_at := [Vector3.INF,Vector3.INF]
var capacity := 0
var terrain:Node3D
var last_step := [Vector3.INF,Vector3.INF]
func setup(c) -> void:
	terrain = c.road.frontier
	capacity = 72 if OS.has_feature("mobile") else 180
	var paint := StandardMaterial3D.new()
	paint.albedo_color = Color("7787a2") if c.yard.zone==5 else Color("74462d")
	paint.roughness = 1.
	for index in 2:
		var mesh := ArrayMesh.new()
		var vertices := PackedVector3Array()
		var normals := PackedVector3Array()
		var size := .086 if index==0 else .145
		for j in (6 if index==0 else 8):
			for s in [-1.,1.]:
				if index==0 and j==3: continue
				var half := size*(.42 if index==0 and j>3 else .48)
				var center := Vector3(s*half,0,(j-2.5)*.053 if index==0 else (j-3.5)*.064)
				var a := Vector3(half*.91,0,s*.019)
				var b := Vector3.BACK*.017
				for v in [center-a-b,center+a-b,center+a+b,center-a-b,center+a+b,center-a+b]:
					vertices.append(v)
					normals.append(Vector3.UP)
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		var pool := MultiMesh.new()
		pool.transform_format = MultiMesh.TRANSFORM_3D
		pool.mesh = mesh
		pool.instance_count = capacity
		pool.visible_instance_count = 0
		pools.append(pool)
		var view := MultiMeshInstance3D.new()
		view.multimesh = pool
		view.material_override = paint
		view.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(view)
func stamp(kind:int,frame:Transform3D) -> void:
	if not frame.is_finite() or frame.basis.y.y<.86: return
	frame.origin += frame.basis.y*.021
	var pool := pools[kind]
	pool.set_instance_transform(cursor[kind],frame)
	cursor[kind] = (cursor[kind]+1)%capacity
	if pool.visible_instance_count<capacity: pool.visible_instance_count += 1
func steps(suit) -> void:
	for i in 2:
		if strikes[i]==suit.strike_id[i]: continue
		strikes[i] = suit.strike_id[i]
		if not suit.plant[i] or not is_instance_valid(suit.support[i]) or suit.support[i].get_parent()!=terrain: continue
		var contact:Transform3D = suit.support[i].global_transform*suit.contact[i]
		if contact.origin.distance_squared_to(last_step[i])<.04: continue
		stamp(0,contact)
		last_step[i] = contact.origin
func tires(car) -> void:
	for i in 2:
		var n := i+2
		if car.load_n[n]<100. or absf(car.speed())<.3:
			wheel_at[i] = Vector3.INF
			continue
		var point:Vector3 = car.contact_at[n]
		if not car.on_terrain[n] or point.distance_squared_to(wheel_at[i])<.225: continue
		var y:Vector3 = car.contact_normal[n]
		var x:Vector3 = car.global_basis.x.slide(y).normalized()
		if x.length_squared()<.9: continue
		stamp(1,Transform3D(Basis(x,y,x.cross(y)),point))
		wheel_at[i] = point

