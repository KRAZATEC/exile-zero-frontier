extends SceneTree
const Radio = preload("res://production/radio.gd")
func _initialize() -> void:
	var out := FileAccess.open("res://../docs/signal-cues.csv",FileAccess.WRITE)
	if not out:
		quit(1)
		return
	out.store_csv_line(PackedStringArray(["cue","language","bus","script","asset","status"]))
	var radio := Radio.new()
	radio.configure_lines()
	var seen := {}
	var available := 0
	for line in radio.clips:
		var id:String = radio.clips[line]
		if seen.has(id): continue
		seen[id] = true
		for locale in ["en","es"]:
			var path := "res://signal/voice/%s/%s.ogg"%[locale,id]
			var script:String = line if locale=="en" else radio.translated[line]
			var bus := "Radio" if line.begins_with("ATLAS") else "Dialogue"
			var state := "Missing"
			if ResourceLoader.exists(path):
				var take = load(path)
				if take is AudioStreamOggVorbis and not take.loop and take.get_length()>0.:
					available += 1
					state = "Imported"
				else: state = "Invalid"
			out.store_csv_line(PackedStringArray([id,locale,bus,script.replace("\n"," / "),path,state]))
	out.close()
	radio.free()
	print("Recorded takes ",available," / ",seen.size()*2)
	quit(0 if seen.size()==41 else 1)
