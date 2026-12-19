extends RefCounted
const COLORS = ["ffffff","db9a57","9db7a7","74bbc7","8fce9e","d1e7ec"]
var clump:ArrayMesh
var paint:ShaderMaterial
func make(z:int) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 415+z
	var s := SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var mineral := z==3 or z==5
	for i in (6 if mineral else 13):
		var h := rng.randf_range(.44,1.18)
		var right := Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var base := right*rng.randf_range(.025,.34)-Vector3.UP*.055
		var apex := base+right*h*.27+Vector3.UP*h
		var side := right.cross(Vector3.UP)*(.095 if mineral else .042)
		var tint := Color(COLORS[z]).lightened(rng.randf_range(.0,.24))
		var knee := base.lerp(apex,.62)+Vector3.UP*.08
		for v in [base-side,base+side,knee+side,knee+side,knee-side,base-side,knee-side,knee+side,apex+right*.13]:
			s.set_color(tint)
			s.set_normal((right+Vector3.UP).normalized())
			s.add_vertex(v)
	clump = s.commit()
	paint = ShaderMaterial.new()
	paint.shader = preload("res://crosswind/cover.gdshader")
	paint.set_shader_parameter("wind",0. if mineral else .13)
func plant(field,bucket:Node3D,id:Vector2i) -> void:
	var z:int = field.zone
	if not clump: make(z)
	var rng := RandomNumberGenerator.new()
	rng.seed = ("nacre.%d/%d/%d/%d/groundcover/1"%[z,field.road.seed_id,id.x,id.y]).sha256_text().left(8).hex_to_int()>>1
	var poses:Array[Transform3D] = []
	var space := bucket.get_world_3d().direct_space_state
	for i in (20 if field.radius==1 else 36):
		var x := 64.*id.x+rng.randf_range(2.,62.)
		var d := -64.*id.y-rng.randf_range(2.,62.)
		var lateral:float = minf(absf(x),absf(x-field.road.ridge(d)))
		if lateral<10. or field.margin(x,d)<10. or field.outside(x,d)<12.: continue
		if absf(x)<45. and (d<45. or d>field.road.length-65.): continue
		var ray := PhysicsRayQueryParameters3D.create(Vector3(x,38,-d),Vector3(x,-8,-d),1)
		var hit := space.intersect_ray(ray)
		if hit.is_empty() or hit.normal.y<.848 or hit.collider.get_parent()!=field: continue
		var scale:float = rng.randf_range(.34,1.14)*[1.,.87,.75,.77,1.42,.62][z]
		var orient := Basis(Vector3.UP,rng.randf_range(-PI,PI))
		poses.append(Transform3D(orient.scaled(Vector3.ONE*scale),hit.position))
	if poses.is_empty(): return
	var pool := MultiMesh.new()
	pool.transform_format = MultiMesh.TRANSFORM_3D
	pool.mesh = clump
	pool.instance_count = poses.size()
	for i in poses.size(): pool.set_instance_transform(i,poses[i])
	var visual := MultiMeshInstance3D.new()
	visual.name = "GroundCover"
	visual.multimesh = pool
	visual.material_override = paint
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visual.visibility_range_end = 93. if field.radius==1 else 155.
	visual.visibility_range_end_margin = 14.
	bucket.add_child(visual)

