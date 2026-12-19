extends SceneTree
# Operates only inside a new test namespace. No fixtures or real slots are overwritten.
const Store = preload("res://campaign/storage.gd")
const Book = preload("res://campaign/ledger.gd")
var failures := 0
func verify(ok:bool,label:String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok: failures += 1
func write_text(path:String,body:String) -> void:
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(body)
	file.close()
func checksum_record(data:Dictionary) -> String:
	var body := JSON.stringify(data)
	return body.sha256_text()+"\n"+body
func _initialize() -> void:
	var store := Store.new()
	store.folder = "user://exile_faults_"+str(Time.get_ticks_usec())+"_"+str(Time.get_unix_time_from_system()).replace(".","_")
	var book := Book.new()
	book.d.stage = "roam"
	book.d.roam = 3
	book.d.id = 0
	book.d.interior = true
	book.fact("stop3")
	for n in 3:
		book.fact("shaft.3."+str(n))
		if n==2: book.give("Ore",1)
		verify(store.write(book),"committed deck %d"%(n+1))
	var latest := store.path("auto0")
	var valid := FileAccess.get_file_as_string(latest)
	var rev:int = book.d.revision
	var changed := valid.to_utf8_buffer()
	changed[changed.size()-5] ^= 1
	write_text(latest,changed.get_string_from_utf8())
	var fallback = store.newest()
	verify(fallback and fallback.d.revision==rev-1 and fallback.has("shaft.3.1") and not fallback.has("shaft.3.2") and fallback.d.stock.get("Ore",0)==0,"bit flip loses only unverified grant")
	var cuts := [0,2,61,64,65,66,97,valid.length()/2,valid.length()-1]
	for size in cuts:
		write_text(latest,valid.left(size))
		write_text(latest+".tmp",valid)
		fallback = store.newest()
		verify(fallback and fallback.d.revision==rev-1,"ignore staged write and truncated generation at "+str(size))
	var partial:Dictionary = book.d.duplicate(true)
	partial.facts.erase("shaft.3.1")
	write_text(latest,checksum_record(partial))
	verify(store.newest().d.revision==rev-1,"reject disordered deck ledger with valid checksum")
	var foreign:Dictionary = book.d.duplicate(true)
	foreign.survey = true
	write_text(latest,checksum_record(foreign))
	verify(store.newest().d.revision==rev-1,"reject simultaneous relay and station owners")
	var future:Dictionary = book.d.duplicate(true)
	future.version += 1
	write_text(latest,checksum_record(future))
	var before := FileAccess.get_sha256(latest)
	verify(not store.write(book) and store.newer and FileAccess.get_sha256(latest)==before,"refuse overwrite of newer schema")
	write_text(latest,valid)
	fallback = store.newest()
	verify(fallback and fallback.d.revision==rev and fallback.d.stock.Ore==1 and not store.newer,"intact final grant restored once")
	print("FAULTS DONE ",failures)
	quit(failures)

