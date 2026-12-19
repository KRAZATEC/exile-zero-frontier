extends SceneTree
const Road = preload("res://campaign/road.gd")
const Terrain = preload("res://crosswind/terrain.gd")
func _initialize() -> void:
	for z in 6:
		var road := Road.new()
		road.configure_terrain(z,Terrain.SEED)
		var mesh:ArrayMesh = road.frontier.bake()[0]
		mesh.set_meta("district",z)
		mesh.set_meta("seed",Terrain.SEED)
		mesh.set_meta("generator",Terrain.VERSION)
		mesh.set_meta("digest",Terrain.digest(mesh))
		var status := ResourceSaver.save(mesh,Terrain.path(z),ResourceSaver.FLAG_COMPRESS)
		road.free()
		if status!=OK or not Terrain.valid(ResourceLoader.load(Terrain.path(z)),z,Terrain.SEED):
			printerr("FAIL terrain ",z," ",status)
			quit(1)
			return
		print("GROUND ",z," ",mesh.surface_get_array_len(0)," vertices ",mesh.get_meta("digest"))
	print("BAKE DONE 0")
	quit()

