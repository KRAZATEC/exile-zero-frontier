extends RefCounted
# Only snapshots owned by the selected expedition can be restored.
static func list(store,latest) -> Array:
	var rows := []
	var run = latest.d.get("run","")
	if run=="": return rows
	for i in 3:
		var record = store.decode(store.path("auto"+str(i)))
		if record and record.d.revision<latest.d.revision and record.d.get("run","")==run:
			rows.append(record)
	rows.sort_custom(func(a,b):return a.d.revision>b.d.revision)
	return rows
static func describe(entry) -> String:
	var d:Dictionary = entry.d
	var place:String = entry.ZONES[d.roam] if d.stage=="roam" else entry.NAMES[d.id]
	if d.get("mine",false): place = "Breakline"
	elif d.has("interior"): place += " station"
	var seconds := int(d.get("play_time",0))
	return "%s   /   %s   •   %02dh %02dm recorded"%[place,d.stage.capitalize(),seconds/3600,(seconds/60)%60]
static func browse(c,slot:int) -> void:
	if c.store.slot!=slot: return
	var latest = c.store.newest()
	if c.store.newer or not latest:
		c.profile(slot)
		return
	var rows := list(c.store,latest)
	c.panel("Checkpoint history","Profile 0%d   /   Current revision %d\n"%[slot,latest.d.revision]+describe(latest),c.profile.bind(slot))
	c.ui.choice("Keep current checkpoint",c.profile.bind(slot))
	if rows.is_empty(): c.ui.copy("No earlier verified autosaves for this expedition.")
	for row in rows:
		c.ui.choice("Revision %d   /   "%row.d.revision+describe(row),preview.bind(c,slot,latest.d.revision,row))
		c.ui.copy(str(row.d.get("timestamp","")).replace("T","  ")+" UTC",c.ui.MINT)
static func preview(c,slot:int,current:int,row) -> void:
	c.panel("Restore revision %d?"%row.d.revision,describe(row)+"\nMake this the latest checkpoint. Later progress stays in the rotating history until newer saves replace it. Manual saves are separate.",browse.bind(c,slot))
	c.ui.choice("Cancel",browse.bind(c,slot))
	c.ui.choice("Restore and continue",restore.bind(c,slot,current,row))
static func apply(store,slot:int,current:int,row) -> bool:
	if store.slot!=slot: return false
	var latest = store.newest()
	if not latest or store.newer or latest.d.revision!=current: return false
	for candidate in list(store,latest):
		if candidate.d.revision==row.d.revision and candidate.d==row.d:
			return store.write(candidate)
	return false
static func restore(c,slot:int,current:int,row) -> void:
	if apply(c.store,slot,current,row):
		var fresh = c.store.newest()
		if fresh:
			c.load_slot(fresh)
			return
	c.panel("Checkpoint unavailable","The save changed or could not be verified. Reopen the profile to check the latest copy.",c.open_menu)
	c.ui.choice("Profiles",c.open_menu)

