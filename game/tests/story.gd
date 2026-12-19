extends SceneTree
const Book = preload("res://campaign/ledger.gd")
const Storage = preload("res://campaign/storage.gd")
const Climate = preload("res://campaign/climate.gd")
const District = preload("res://campaign/district.gd")
const Road = preload("res://campaign/road.gd")
const Drone = preload("res://campaign/drone.gd")
var errors := 0
func check(ok:bool,label:String) -> void:
	if not ok:
		print("FAIL ",label)
		errors += 1
func _initialize() -> void:
	go.call_deferred()
func go() -> void:
	var legacy = Book.new().d.duplicate(true)
	legacy.version = 1
	legacy.rescued = true
	legacy.cuts = [1,2]
	var converted := Book.new()
	check(converted.read_data(legacy) and converted.has("Sela.home") and converted.has("3.cut2"),"fixture migration")
	check(legacy.version==1 and legacy.has("cuts"),"legacy source unchanged")
	check(converted.read_data(converted.d.duplicate(true)) and converted.d.stock==legacy.stock,"idempotent conversion")
	var unsupported := Storage.new()
	unsupported.folder = "user://test_future"
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(unsupported.folder))
	var payload := JSON.stringify({"version":99})
	var future := FileAccess.open(unsupported.path("auto0"),FileAccess.WRITE)
	future.store_string(payload.sha256_text()+"\n"+payload)
	future.close()
	check(not unsupported.write(converted) and unsupported.newer,"refuse future format")
	print("Checked internal conversion, replay and future format")
	for ending in ["Quay","Ridge"]:
		var book := Book.new()
		var storage := Storage.new()
		storage.folder = "user://test_campaign"
		var order := [2,3,4,5,6,7,8,9,10,11,12] if ending=="Quay" else [2,3,4,7,8,5,6,9,10,11,12]
		check(book.intake(),"beacon")
		check(not book.accept(5),"locked")
		for id in order+[13,14,15,16,17,18,19,19]:
			check(book.accept(id),"accept "+str(id))
			for step in Book.PLAN[id]:
				if book.d.stage=="drive": check(book.arrive(),"arrival")
				if step[0]=="selector": book.d.ending = ending
				check(book.commit(step[0],book.d.revision),step[0])
				check(not book.commit(step[0],book.d.revision),"duplicate")
				check(storage.write(book),"save")
				var restored = storage.newest()
				if not restored:
					quit(1)
					return
				book = restored
			check(book.intake() and not book.intake(),"receipt")
			var module = {4:"Survey head",6:"Clock relay",8:"Winter liner"}.get(id)
			if module:
				var rev:int = book.d.revision
				check(book.craft(module,rev) and not book.craft(module,rev),module)
			print("M",id,"  ",book.NAMES[id],"  revision ",book.d.revision)
		check(book.d.ending==ending,"ending retained")
		var bad := FileAccess.open(storage.path("auto"+str(int(book.d.generation)%3)),FileAccess.WRITE)
		bad.store_string("interrupted")
		bad.close()
		check(storage.newest()!=null and not storage.warning.is_empty(),"fallback")
		var weather := Climate.new()
		for i in 301: weather.tick(book.d,3,1.,false,true,true)
		check(book.d.hp==0 and weather.stamina==0 and book.d.o2==0 and book.d.heat==100,"survival")
		for i in 54: weather.tick(book.d,0,1.,true,false,false)
		check(book.d.hp==100 and book.d.o2==120 and book.d.heat==0,"recovery")
		for z in 6:
			var road := Road.new()
			root.add_child(road)
			road.build(z)
			var yard := District.new()
			road.add_child(yard)
			yard.build(z,book)
			road.update_cells(Vector3.ZERO,true)
			await physics_frame
			road.free()
	print("STORY DONE ",errors)
	quit(errors)
