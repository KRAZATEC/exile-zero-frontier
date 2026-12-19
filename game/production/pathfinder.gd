extends RefCounted
# Per-floor clearance cells. The excavated strip stays closed until the physics probes succeed.
var map := AStarGrid2D.new()
var path := PackedVector3Array()
var destination := Vector3.INF
var next_query := 0.
var retries := 0
var anchor := Vector3.ZERO
var distance_since_anchor := 0.
var blocked := false
var cut_mask := -1
func build(site) -> void:
	map.clear()
	retries = 0
	blocked = false
	map.region = Rect2i(-17,-112,35,123)
	map.cell_size = Vector2(.5,.5)
	map.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	map.update()
	for body in site.get_children():
		if not body is StaticBody3D: continue
		for shape in body.get_children():
			if not shape is CollisionShape3D or not shape.shape is BoxShape3D: continue
			var extent:Vector3 = shape.shape.size*.5
			var at:Vector3 = shape.position
			if at.y-extent.y>=1.93 or at.y+extent.y<.22: continue
			fill(at,extent)
	if site.zone in [2,3]:
		for slab in site.cuts:
			fill(Vector3(int(slab.right(1))-2,1,-37.8),Vector3(.5,1.55,.73))
	cut_mask = site.cuts.size()
	destination = Vector3.INF
	path.clear()
	next_query = 0.
func fill(center:Vector3,extent:Vector3) -> void:
	var low := Vector2i(ceili(2.*(center.x-extent.x-.445)),ceili(2.*(center.z-extent.z-.445)))
	var high := Vector2i(floori(2.*(center.x+extent.x+.445)),floori(2.*(center.z+extent.z+.445)))
	var tile := map.region.intersection(Rect2i(low,high-low+Vector2i.ONE))
	if tile.has_area(): map.fill_solid_region(tile)
func nearest(p:Vector3) -> Vector2i:
	var center := Vector2i(roundi(p.x*2.),roundi(p.z*2.))
	var best := Vector2i(-999,-999)
	var loss := INF
	for y in range(-3,4):
		for x in range(-3,4):
			var at := center+Vector2i(x,y)
			if not map.is_in_boundsv(at) or map.is_point_solid(at): continue
			var score := Vector2(at).distance_squared_to(Vector2(p.x,p.z)*2.)
			if score<loss:
				loss = score
				best = at
	return best
func route(a:Vector3,b:Vector3) -> PackedVector3Array:
	var start := nearest(a)
	var end := nearest(b)
	var result := PackedVector3Array()
	if not map.is_in_boundsv(start) or not map.is_in_boundsv(end): return result
	for pos in map.get_point_path(start,end): result.append(Vector3(pos.x,0,pos.y))
	return result
func next_point(dt:float,a:Vector3,goal:Vector3,site) -> Vector3:
	if cut_mask!=site.cuts.size(): build(site)
	next_query = maxf(0.,next_query-dt)
	if next_query<=0. and (destination.distance_to(goal)>1.5 or path.is_empty()):
		next_query = .5
		destination = goal
		path = route(a,goal)
		if path.is_empty(): retries += 1
		else: retries = 0
	while not path.is_empty() and a.distance_to(path[0])<.25: path.remove_at(0)
	blocked = retries>=2
	if path.is_empty(): return a
	return path[0]

static func flight(body:CharacterBody3D,home:Vector3,via:Array[Vector3],pad:Vector3) -> Array[Vector3]:
	var graph := AStar3D.new()
	var nodes:Array[Vector3] = [body.position,home]
	for z in [-1.,-10.,-16.,-23.,-32.]:
		for x in [-5.5,0.,5.5]:
			nodes.append(pad+Vector3(x,2.32,z))
			nodes.append(pad+Vector3(x,6.,z))
	if via.size()>2:
		for j in range(1,via.size()-1,maxi(1,ceili(via.size()/18.))): nodes.append(via[j])
	for i in nodes.size(): graph.add_point(i,nodes[i])
	for i in nodes.size():
		for j in range(i+1,nodes.size()):
			var delta:Vector3 = nodes[j]-nodes[i]
			if delta.length_squared()>225. and i>1: continue
			if not body.test_move(Transform3D(Basis.IDENTITY,nodes[i]),delta):
				graph.connect_points(i,j)
	var course:Array[Vector3] = []
	var solution := graph.get_point_path(0,1)
	for i in range(solution.size()-1,0,-1): course.append(solution[i])
	return course
