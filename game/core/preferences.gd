extends RefCounted

const SUITS := ["haven","tide","ember","night"]
const SUIT_NAMES := ["Porcelain","Glacier","Solar flare","Midnight"]
const ACCENTS := [Color("f27623"),Color("39e6d9"),Color("ffd250"),Color("df86ff")]
const SHELLS := [Color("e4dfcf"),Color("457fa7"),Color("ca3c25"),Color("44405f")]
const GLASS := [Color("ae6228"),Color("147f98"),Color("512633"),Color("533588")]
const GAINS := [.65,1.,1.5]
const VOLUMES := [0.,.32,.67,1.]

var path := "user://first_light.cfg"
var suit_id := "haven"
var sensitivity := 1
var volume := 3
var large := false
var reduced := false
var intro := true
var bindings := {}
var shortcuts := {}
var invert_x := false
var invert_y := false
var toggle_run := false
var hold_low := false
var sound_text := false
var dead_zone := 1
const ZONES := [.08,.16,.25]
var best_splits: Array[int] = []

func read() -> void:
	var config := ConfigFile.new()
	if path.is_empty() or config.load(path) != OK:
		return
	var commands:Variant = config.get_value("controls","shortcuts",{})
	if commands is Dictionary: shortcuts = commands
	for field in ["invert_x","invert_y","toggle_run","hold_low","sound_text"]:
		set(field,config.get_value("settings",field,false)==true)
	dead_zone = _index(config,"dead_zone",ZONES.size(),1)
	best_splits.clear()
	var times: Variant = config.get_value("ascent","splits_ms",[])
	if times is Array and times.size()==5:
		var prev := 0
		for entry in times:
			if not entry is int or entry<=prev:
				best_splits.clear()
				break
			best_splits.append(entry)
			prev = entry
	var mapping: Variant = config.get_value("controls","bindings",{})
	if mapping is Dictionary:
		bindings = mapping
	var saved: Variant = config.get_value("appearance","suit","haven")
	suit_id = saved if saved is String and saved in SUITS else "haven"
	sensitivity = _index(config,"look",GAINS.size(),1)
	volume = _index(config,"volume",VOLUMES.size(),3)
	large = config.get_value("settings","large",false) == true
	reduced = config.get_value("settings","reduced",false) == true
	intro = config.get_value("settings","intro",true) == true

func _index(config: ConfigFile, key: String, count: int, fallback: int) -> int:
	var value: Variant = config.get_value("settings",key,fallback)
	return value if value is int and value >= 0 and value < count else fallback

func commit() -> void:
	if path.is_empty():
		return
	var config := ConfigFile.new()
	config.set_value("controls","bindings",bindings)
	config.set_value("controls","shortcuts",shortcuts)
	for field in ["invert_x","invert_y","toggle_run","hold_low","sound_text","dead_zone"]:
		config.set_value("settings",field,get(field))
	config.set_value("appearance","version",3)
	config.set_value("ascent","splits_ms",best_splits)
	config.set_value("appearance","suit",suit_id)
	config.set_value("settings","look",sensitivity)
	config.set_value("settings","volume",volume)
	config.set_value("settings","large",large)
	config.set_value("settings","reduced",reduced)
	config.set_value("settings","intro",intro)
	if config.save(path) != OK:
		push_warning("Could not save First Light preferences.")
