extends SceneTree

func _initialize() -> void:
	var file := FileAccess.open("res://../licenses/Godot.txt",FileAccess.WRITE)
	if not file:
		quit(1)
		return
	file.store_line("Godot Engine 4.7.2 - https://godotengine.org/license")
	file.store_line(Engine.get_license_text())
	for component in Engine.get_copyright_info():
		file.store_line("\n"+component["name"])
		for part in component["parts"]:
			file.store_line("License: "+part["license"])
			for holder in part["copyright"]:
				file.store_line("Copyright "+holder)
	var terms := Engine.get_license_info()
	for code in terms:
		file.store_line("\n"+code+"\n"+terms[code])
	file.close()
	quit(0)
