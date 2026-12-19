extends "res://tests/dawn.gd"
# Exercise the gallery's complete sequence with rendering disabled.
func snap(file:String) -> void:
	for i in 11: await process_frame
	if file=="title":
		if c.active or c.road!=null or not session.front.visible or session.mode!=Session.Mode.MENU or not session.shot.current:
			push_error("Title state missing after circuit exit")
			quit(1)
			return
		print("RETURN DONE 0")
	else:
		print("PASS stage ",file)
