extends RefCounted
# The slab is the only editable subset of the 48 x 32 x 48 lattice.
# Local cell 0 starts at world sample (12,16,30). Bits denote void.
const ORIGIN = Vector3(-6,0,3)
const SIZE = Vector3i(24,8,4)
const VEINS = [Vector3i(12,1,3),Vector3i(12,3,0),Vector3i(4,3,3),Vector3i(20,1,3),Vector3i(7,1,1),Vector3i(16,3,2)]
var compact_geometry := false
var voids := PackedByteArray()
var revision := 0
var epoch := 0
var surfaces := {}
var dirty := {}
func _init() -> void:
	voids.resize(96)
static func inside(p:Vector3i) -> bool:
	return p==p.clamp(Vector3i.ZERO,SIZE-Vector3i.ONE)
static func index(p:Vector3i) -> int:
	return p.x+24*(p.y+8*p.z)
static func block(p:Vector3i) -> Vector3i:
	return (p+Vector3i(12,16,30))/16
func solid(p:Vector3i) -> bool:
	if not inside(p): return false
	var i := index(p)
	return not (voids[i>>3] & (1<<(i&7)))
func harvested() -> int:
	var bits := 0
	for i in VEINS.size():
		if not solid(VEINS[i]): bits |= 1<<i
	return bits
func pack() -> Dictionary:
	var compressed := voids.compress(FileAccess.COMPRESSION_DEFLATE)
	var compact := compressed.size()<96
	return {"generator":1,"rev":revision,"ore":harvested(),"deflate":compact,"bits":Marshalls.raw_to_base64(compressed if compact else voids)}
func restore(data) -> bool:
	if not data is Dictionary or data.get("generator")!=1 or not data.get("bits") is String or data.bits.length()>128 or not data.get("deflate") is bool: return false
	if typeof(data.get("rev")) not in [TYPE_FLOAT,TYPE_INT] or data.rev!=int(data.rev) or data.rev<1 or data.rev>768: return false
	var b := Marshalls.base64_to_raw(data.bits)
	if b.is_empty(): return false
	if data.deflate: b = b.decompress(96,FileAccess.COMPRESSION_DEFLATE)
	if b.size()!=96: return false
	# Validate the decoded mask before changing the live field.
	var count := 0
	for i in 768:
		if b[i>>3] & (1<<(i&7)):
			var col := i%24
			if col==0 or col==23 or (i/24)%8==7: return false
			count += 1
	if count<int(data.rev) or count>27*int(data.rev): return false
	var extracted := 0
	for n in VEINS.size():
		var slot := index(VEINS[n])
		if b[slot>>3] & (1<<(slot&7)): extracted |= 1<<n
	if data.get("ore")!=extracted: return false
	voids = b
	revision = int(data.rev)
	return true
func face(at:Vector3,row:int) -> Vector3i:
	var x := clampi(floori((at.x+6.)*2),0,23)
	for z in [3,2,1,0] if at.z>=4 else [0,1,2,3]:
		var p := Vector3i(x,row,z)
		if solid(p): return p
	return -Vector3i.ONE
static func center(p:Vector3i) -> Vector3:
	return ORIGIN+Vector3(p)*.5+Vector3.ONE*.25
func dig(p:Vector3i) -> int:
	if not solid(p) or p.x<2 or p.x>21 or p.y not in [1,3,5]: return 0
	var n := 0
	for x in range(-1,2):
		for y in range(-1,2):
			for z in range(-1,2):
				var delta := Vector3i(x,y,z)
				var q := p+delta
				# Conservative rasterization. Include cells whose interior intersects the brush.
				var nearest := (Vector3(delta).abs()*.5-Vector3.ONE*.25).max(Vector3.ZERO)
				if nearest.length_squared()>=.75*.75 or not solid(q): continue
				var i := index(q)
				voids[i>>3] |= 1<<(i&7)
				n += 1
				for dir in [Vector3i.ZERO,Vector3i.RIGHT,Vector3i.LEFT,Vector3i.FORWARD,Vector3i.BACK]:
					if inside(q+dir): dirty[block(q+dir)] = true
	if n: revision += 1
	return n
func opening() -> int:
	for x in range(1,23):
		var clear := true
		for a in range(x-1,x+2):
			for y in 4:
				for z in 4:
					if solid(Vector3i(a,y,z)): clear = false
		if clear: return x
	return -1
static func corner(v:Vector3) -> Vector3:
	# Shared lattice corners keep triangles welded across block boundaries.
	return v+Vector3(sin(v.y*19+v.z*47),sin(v.x*63+v.z*39)*.48 if v.y>0. else 0.,cos(v.x*37+v.y*23))*.097
# Maximal boxes inside each dirty block keep portable physics on the same lattice.
func boxes(key:Vector3i) -> Array:
	var covered := {}
	var spans := []
	for z in SIZE.z:
		for y in SIZE.y:
			for x in SIZE.x:
				var first := Vector3i(x,y,z)
				if block(first)!=key or covered.has(first) or not solid(first): continue
				var span := Vector3i.ONE
				for axis in 3:
					while true:
						var start := first
						start[axis] += span[axis]
						var layer := span
						layer[axis] = 1
						if not available(start,layer,key,covered): break
						span[axis] += 1
				for dx in span.x:
					for dy in span.y:
						for dz in span.z: covered[first+Vector3i(dx,dy,dz)] = true
				spans.append(AABB(ORIGIN+Vector3(first)*.5,Vector3(span)*.5))
	return spans
func available(start:Vector3i,size:Vector3i,key:Vector3i,covered:Dictionary) -> bool:
	for x in size.x:
		for y in size.y:
			for z in size.z:
				var p := start+Vector3i(x,y,z)
				if block(p)!=key or covered.has(p) or not solid(p): return false
	return true
func generate(all:=false) -> void:
	surfaces.clear()
	for x in 24:
		for z in 4:
			var key := block(Vector3i(x,0,z))
			if not all and not dirty.has(key): continue
			if not surfaces.has(key): surfaces[key] = [PackedVector3Array(),PackedColorArray(),PackedVector3Array()]
			var arrays:Array = surfaces[key]
			for y in 8:
				var p := Vector3i(x,y,z)
				if not solid(p): continue
				var c := center(p)
				var tone := Color("34405a").lerp(Color("82737c"),.47+.26*sin(y*2.4+x*.43)+.21*cos(z*51+x*9+y))
				if p in VEINS: tone = Color("ffac44")
				for d in [Vector3i.RIGHT,Vector3i.UP,Vector3i.BACK,Vector3i.LEFT,Vector3i.DOWN,Vector3i.FORWARD]:
					if solid(p+d): continue
					var a := Vector3(d)
					var u := (Vector3.RIGHT if d.y else Vector3.UP)*.25
					var v := u.cross(a)
					var m := c+a*.25
					var points := [m-u-v,m+u-v,m+u+v,m-u+v]
					if not compact_geometry:
						for i in 4: points[i] = corner(points[i])
					for tri in [[0,1,2],[2,3,0]]:
						var normal:Vector3 = (points[tri[2]]-points[tri[0]]).cross(points[tri[1]]-points[tri[0]]).normalized()
						for i in tri:
							arrays[0].append(points[i])
							arrays[1].append(tone)
							arrays[2].append(normal)
	if compact_geometry:
		for key in surfaces: surfaces[key].append(boxes(key))

