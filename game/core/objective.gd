extends RefCounted

enum Phase { SEEK, RETURN, COMPLETE }

const MODULE_ID := &"beacon.emergency_module"
const REACH := 2.0
const HOME_RADIUS := 6.0

var phase := Phase.SEEK

func can_recover(distance: float, clear_focus: bool) -> bool:
	return phase == Phase.SEEK and clear_focus and distance >= 0.0 and distance <= REACH

func recover(distance: float, clear_focus: bool) -> bool:
	if not can_recover(distance, clear_focus):
		return false
	phase = Phase.RETURN
	return true

func arrive() -> bool:
	if phase != Phase.RETURN:
		return false
	phase = Phase.COMPLETE
	return true

func instruction() -> String:
	match phase:
		Phase.SEEK:
			return "Recover the outpost power module."
		Phase.RETURN:
			return "Take the open gate back to Haven."
		_:
			return "Haven’s beacon is online."
