extends RefCounted
const VERSION = 1
const SEED = 8061
static var pending := {}
static var ready := {}
static var current := -1
static func path(z:int) -> String:
	return "res://crosswind/ground/district_%d.res"%z
static func digest(mesh:ArrayMesh) -> String:
	var arrays := mesh.surface_get_arrays(0)
	var hash_ctx := HashingContext.new()
	hash_ctx.start(HashingContext.HASH_SHA256)
	hash_ctx.update(arrays[Mesh.ARRAY_VERTEX].to_byte_array())
	hash_ctx.update(arrays[Mesh.ARRAY_INDEX].to_byte_array())
	return hash_ctx.finish().hex_encode()
static func valid(mesh,z:int,seed:int) -> bool:
	if not mesh is ArrayMesh or mesh.get_surface_count()!=1: return false
	if mesh.get_meta("generator",-1)!=VERSION or mesh.get_meta("district",-1)!=z or mesh.get_meta("seed",-1)!=seed: return false
	if mesh.surface_get_array_len(0)<4 or mesh.surface_get_array_index_len(0)<6: return false
	return mesh.get_meta("digest","")==digest(mesh)
static func request(z:int,seed:int) -> void:
	if seed!=SEED or z<0 or z>5: return
	current = z
	if ready.has(z) or pending.has(z) or not ResourceLoader.exists(path(z)): return
	if ResourceLoader.load_threaded_request(path(z),"ArrayMesh")==OK: pending[z] = true
static func poll() -> void:
	if pending.is_empty(): return
	for z in pending.keys():
		var status := ResourceLoader.load_threaded_get_status(path(z))
		if status==ResourceLoader.THREAD_LOAD_IN_PROGRESS: continue
		pending.erase(z)
		if status==ResourceLoader.THREAD_LOAD_LOADED:
			var mesh = ResourceLoader.load_threaded_get(path(z))
			if z==current and valid(mesh,z,SEED):
				ready.clear()
				ready[z] = mesh
static func take(z:int,seed:int):
	if seed!=SEED: return null
	poll()
	if ready.has(z):
		var mesh = ready[z]
		ready.erase(z)
		return mesh
	# A drive may start before the briefing preload finishes. Never block on a job.
	if pending.has(z) or not ResourceLoader.exists(path(z)): return null
	var baked = ResourceLoader.load(path(z),"ArrayMesh")
	return baked if valid(baked,z,seed) else null

