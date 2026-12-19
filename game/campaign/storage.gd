extends RefCounted
const Book = preload("res://campaign/ledger.gd")
var folder := "user://slots"
var newer := false
var slot := 1
var warning := ""
func path(tag:String) -> String:
	return folder+"/profile%d_%s.sav"%[slot,tag]
func decode(file:String):
	if not FileAccess.file_exists(file): return null
	var data := FileAccess.get_file_as_string(file)
	var body := data.substr(65)
	if data.left(64)!=body.sha256_text(): return null
	var entry = JSON.parse_string(body)
	if entry is Dictionary and int(entry.get("version",0))>3:
		newer = true
		return null
	var candidate := Book.new()
	if entry is Dictionary and candidate.read_data(entry): return candidate
	return null
func newest(tag:="auto"):
	var best = null
	warning = ""
	newer = false
	for index in 3:
		var file := path(tag+str(index))
		if not FileAccess.file_exists(file): continue
		var entry = decode(file)
		if not entry: warning = "An unreadable checkpoint was skipped."
		elif not best or entry.d.revision>best.d.revision: best = entry
	if newer: warning = "A newer version owns this profile. Open it in that version."
	elif best and warning!="": warning = "Recovered the last intact checkpoint, revision %d."%best.d.revision
	return best
func write(book,tag:="auto") -> bool:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	var last = newest(tag)
	if newer: return false
	# Stage bookkeeping until the validated file has replaced its slot.
	var pending_data:Dictionary = book.d.duplicate()
	pending_data.revision = maxi(pending_data.revision,last.d.revision if last else 0)+1
	pending_data.generation = (int(last.d.get("generation",last.d.revision))+1) if last else 1
	pending_data.parent = last.d.revision if last else 0
	pending_data.timestamp = Time.get_datetime_string_from_system(true)
	pending_data.profile = slot
	pending_data.content = "campaign.22"
	var target := path(tag+str(int(pending_data.generation)%3))
	var pending := target+".tmp"
	var file := FileAccess.open(pending,FileAccess.WRITE)
	if file==null: return false
	var body := JSON.stringify(pending_data)
	file.store_string(body.sha256_text()+"\n"+body)
	file.flush()
	file.close()
	if not decode(pending): return false
	if DirAccess.rename_absolute(ProjectSettings.globalize_path(pending),ProjectSettings.globalize_path(target))!=OK: return false
	for key in ["revision","generation","parent","timestamp","profile","content"]:
		book.d[key] = pending_data[key]
	return true
