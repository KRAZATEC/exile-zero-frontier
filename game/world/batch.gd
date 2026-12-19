extends RefCounted

# A batch has one draw surface. Author in metres with optional box proxies.
var surface := SurfaceTool.new()
var body:Node3D

func _init(parent: Node3D, label: String) -> void:
	# Decorative assemblies have no contact shapes. Keep moving details outside the physics broad phase.
	if label in ["Harness","HelmetTrim","Profession","HeadGear","Resonator","FarSuit","Tide","RunningLight","Horizon","Beacon","Awake","Inspector","Iris","Drone","Ferry","WindRotor","Patroller","Body","Cargo","FoldedKit","Rotor","Airframe","Portal","Facade","Outpost","ObjectiveProp","AirRibbon"]:
		body = Node3D.new()
	else:
		body = StaticBody3D.new()
	body.name = label
	parent.add_child(body)
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)

func triangle(a: Vector3, b: Vector3, c: Vector3, tint: Color, outward: Vector3) -> void:
	var normal := (c - a).cross(b - a).normalized()
	var flip := normal.dot(outward) < 0.0
	surface.set_color(tint)
	surface.set_normal(-normal if flip else normal)
	surface.add_vertex(a)
	surface.add_vertex(c if flip else b)
	surface.add_vertex(b if flip else c)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, outward: Vector3) -> void:
	triangle(a, b, c, tint, outward)
	triangle(a, c, d, tint, outward)

func collider(center: Vector3, size: Vector3, axes := Basis.IDENTITY) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var proxy := CollisionShape3D.new()
	proxy.shape = shape
	proxy.transform = Transform3D(axes, center)
	body.add_child(proxy)

func box(center: Vector3, size: Vector3, tint: Color, axes := Basis.IDENTITY, solid := false) -> void:
	var x := axes.x * size.x * 0.5
	var y := axes.y * size.y * 0.5
	var z := axes.z * size.z * 0.5
	var a := center - x - y - z
	var b := center + x - y - z
	var c := center + x - y + z
	var d := center - x - y + z
	var h := y * 2.0
	quad(a,b,c,d,tint,-y)
	quad(a+h,b+h,c+h,d+h,tint,y)
	quad(a,b,b+h,a+h,tint,-z)
	quad(b,c,c+h,b+h,tint,x)
	quad(c,d,d+h,c+h,tint,z)
	quad(d,a,a+h,d+h,tint,-x)
	if solid:
		collider(center, size, axes)

func beam(a: Vector3, b: Vector3, width: float, tint: Color) -> void:
	var dir := (b-a).normalized()
	var up := Vector3.RIGHT if absf(dir.y) > 0.99 else Vector3.UP
	box((a+b)*0.5, Vector3(width,width,a.distance_to(b)), tint, Basis.looking_at(dir,up))

func ring(center: Vector3, inner: float, outer: float, tint: Color, count := 72, skip := 0) -> void:
	for i in count:
		if skip > 0 and i % skip == 0:
			continue
		var a := Vector3.RIGHT.rotated(Vector3.UP, TAU * i / count)
		var b := Vector3.RIGHT.rotated(Vector3.UP, TAU * (i+1) / count)
		quad(center+a*inner,center+a*outer,center+b*outer,center+b*inner,tint,Vector3.UP)

func finish(material: Material = null, shadows := true) -> MeshInstance3D:
	if not material:
		var paint := StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo = true
		paint.vertex_color_is_srgb = true
		paint.roughness = 0.87
		material = paint
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	mesh.material_override = material
	if not shadows:
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body.add_child(mesh)
	return mesh
