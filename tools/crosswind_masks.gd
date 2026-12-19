extends SceneTree
const Road = preload("res://campaign/road.gd")
const Pads = preload("res://crosswind/pads.gd")
var worst := 0.
var errors := 0
var samples := 0
func probe(road,x:float,d:float) -> void:
	var h:float = road.height(x,-d)
	worst = maxf(worst,absf(h))
	if not is_finite(h) or absf(h)>.02:
		errors += 1
		if errors<5: print("FAIL ",road.zone," ",x," ",d," ",h)
	samples += 1
func _initialize() -> void:
	for seed_id in [8061,0,1,2,97,10001,80731,123456,7654321,2147483647]:
		for zone in range(1,6):
			var road := Road.new()
			road.configure_terrain(zone,seed_id)
			var map = road.frontier
			for d in range(0,int(road.length)+1):
				for x in [-2.,0.,2.]: probe(road,x,d)
			for d in Pads.STOPS[zone]:
				for dx in range(-3,4):
					for dz in range(-4,5): probe(road,11+dx,d+dz)
			for side in [-1.,1.]:
				for d in range(int(map.inbound),int(map.outbound)+1):
					for dx in [-2.,0.,2.]: probe(road,side*map.EAST[zone]+dx,d)
				for x in range(-int(map.EAST[zone]),int(map.EAST[zone])+1):
					for dz in [-2.,0.,2.]: probe(road,x,(map.inbound if side<0 else map.outbound)+dz)
			road.free()
		print("SEED ",seed_id," worst vertical departure m ",worst)
	print("Samples ",samples)
	print("MASKS DONE ",errors)
	quit(1 if errors else 0)

