extends RefCounted
const CATEGORIES = ["Supplies","Reserved","Equipped","Stored"]
const RESERVED = ["Sample","Wire*","Seal","Shard","Strip"]
const ORIGIN = {
	"Alloy":"Iron tower, district salvage and relay repairs.",
	"Wire":"Echo salvage. Ordinary wire can be used for repairs.",
	"Wire*":"Last Tram. Reserved for the survey head.",
	"Sample":"Sela’s rescue. Reserved for the survey head.",
	"Seal":"Jun’s ferry. Reserved for the winter liner.",
	"Shard":"Buried lab. Reserved for the clock relay.",
	"Strip":"Buried lab. Reserved for the clock relay.",
	"Axle":"Iron Wasteland archive and salvage crate.",
	"Polymer":"Iron tower and rooftop mail.",
	"Ore":"Deepcore salvage and Breakline deposits.",
	"Cloth":"Flooded District archive and salvage crate.",
	"Aerogel":"Frost Peaks archive and salvage crate.",
	"Rock":"Recovered from the blue seams."
}
const SLOT = ["Chassis","Suspension","Power","Recovery","Range","Charging","Utility","Utility"]
static func inventory(c,tab:int) -> Array:
	var rows := []
	if tab<=1:
		for key in c.book.d.stock:
			if (key in RESERVED)==(tab==1) and c.book.d.stock[key]>0: rows.append(key)
	elif tab==2:
		rows = c.book.d.modules.duplicate()
	else:
		for part in c.PARTS:
			if c.book.has("owned"+part) and part not in c.book.d.modules: rows.append(part)
	rows.sort()
	return rows
static func describe(c,item:String) -> String:
	if item in c.PARTS:
		var i:int = c.PARTS.find(item)
		return SLOT[i]+"   /   "+c.DETAILS[i]+"."
	if item in c.Book.COST: return c.Book.EFFECT[c.Book.COST.keys().find(item)]+"."
	var recipes := PackedStringArray()
	for recipe in c.Book.COST:
		if item in c.Book.COST[recipe]: recipes.append(recipe)
	var text:String = ORIGIN.get(item,"Field salvage.")
	if recipes.size(): text += "\nUsed for   /   "+", ".join(recipes)
	return text
static func section(c,tab:int,item:String="") -> void:
	if not c.playing() or tab<0 or tab>=CATEGORIES.size(): return
	var ui = c.ui
	var b = c.book
	var capacity:int = 140 if "Battery" in b.d.modules else 100
	c.panel("Field pack   /   "+str(b.d.get("outfit",{}).get("call","Iri")),"",c.resume)
	var compact:bool = ui.text_scale>1.25 or ui.size.x<900.
	if compact:
		ui.copy("Suit %d%%   •   Tool %d%%   •   Oxygen %d s\nRover %d/%d   •   Condition %d%%   •   Drone %d%%"%[b.d.power,b.d.tool,b.d.o2,c.car.charge,capacity,c.car.wear,c.drone.battery])
	else:
		var strip := GridContainer.new()
		strip.columns = 4
		strip.add_theme_constant_override("h_separation",12)
		ui.sheet.add_child(strip)
		meter(strip,"SUIT",b.d.power,100.,"%")
		meter(strip,"OXYGEN",b.d.o2,120.," s")
		meter(strip,"ROVER",c.car.charge,capacity," / "+str(capacity))
		meter(strip,"DRONE",c.drone.battery,100.,"%")
	var region := GridContainer.new()
	region.columns = 1 if compact else 3
	region.add_theme_constant_override("h_separation",12)
	ui.sheet.add_child(region)
	var filters := VBoxContainer.new()
	var grid := VBoxContainer.new()
	var detail := VBoxContainer.new()
	for part in [filters,grid,detail]:
		part.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		part.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		part.add_theme_constant_override("separation",8)
		part.add_theme_constant_override("v_separation",8)
		region.add_child(part)
	if not compact:
		filters.custom_minimum_size.x = 176
		grid.custom_minimum_size.x = 236
		detail.custom_minimum_size.x = 284
	var rows := inventory(c,tab)
	var explicit := item in rows
	if item not in rows: item = "" if rows.is_empty() else rows[0]
	var focus:Button
	for i in 4:
		var btn:Button = ui.choice(CATEGORIES[i],section.bind(c,i))
		btn.reparent(filters,false)
		if tab==i:
			btn.add_theme_stylebox_override("normal",ui.style(Color("216060")))
			focus = btn
	if rows.is_empty():
		ui.copy(["No loose supplies.","Story materials are kept here until fabrication.","Standard field kit.","Removed rover parts are stored here."][tab],ui.MINT)
		ui.sheet.get_child(-1).reparent(grid,false)
	for key in rows:
		var count:String = "  ×%d"%b.d.stock[key] if tab<2 else ""
		var btn:Button = ui.choice(key+count,section.bind(c,tab,key))
		btn.reparent(grid,false)
		if key==item:
			btn.add_theme_stylebox_override("normal",ui.style(Color("216060")))
			if not compact or explicit: focus = btn
	if item!="":
		ui.copy(item,ui.GOLD)
		ui.sheet.get_child(-1).reparent(detail,false)
		ui.copy(describe(c,item))
		ui.sheet.get_child(-1).reparent(detail,false)
		if item in c.PARTS and b.d.stage=="hub":
			var part:Button = ui.choice("Review socket",c.part_preview.bind(c.PARTS.find(item)))
			part.reparent(detail,false)
		if tab<2 and b.d.stage=="hub":
			for recipe in c.Book.COST:
				if item in c.Book.COST[recipe] and recipe not in b.d.modules:
					var btn:Button = ui.choice("Review "+recipe,c.quote.bind(recipe))
					btn.reparent(detail,false)
	ui.copy("Tool %d%%   •   Rover condition %d%%   •   Load %d / %d kg"%[b.d.tool,c.car.wear,c.car.payload,c.car.capacity()],ui.MINT)
	ui.choice("Resume",c.resume)
	if b.d.stage=="hub": ui.choice("Workshop",c.bench)
	if c.car.wear<100. and (c.driving or c.player.position.distance_to(c.car.position)<5.):
		ui.choice("Patch rover   /   1 wire and 1 alloy   /   +30 condition",c.field_patch.bind(b.d.revision))
	ui.choice("Dispatch",c.dispatch)
	if compact and explicit:
		detail.reparent(grid,false)
		grid.move_child(detail,focus.get_index()+1)
	if focus:
		focus.grab_focus()
		if compact:
			focus.get_tree().process_frame.connect(reveal.bind(focus,ui.sheet.get_parent(),explicit),CONNECT_ONE_SHOT)
static func reveal(focus:Button,scroll:ScrollContainer,explicit:bool) -> void:
	if not is_instance_valid(focus) or not focus.is_inside_tree() or not focus.has_focus(): return
	if explicit:
		scroll.scroll_vertical += roundi(focus.global_position.y-scroll.global_position.y)
	else: scroll.ensure_control_visible(focus)
static func meter(box,title:String,value:float,limit:float,unit:String) -> void:
	var group := VBoxContainer.new()
	group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(group)
	var word := Label.new()
	word.text = title+"   %d"%value+unit
	word.add_theme_font_size_override("font_size",18)
	group.add_child(word)
	var bar := ProgressBar.new()
	bar.max_value = limit
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size.y = 7
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("ffb34e") if value/limit<.25 else Color("67e8d3")
	var track := StyleBoxFlat.new()
	track.bg_color = Color("233f52")
	bar.add_theme_stylebox_override("fill",fill)
	bar.add_theme_stylebox_override("background",track)
	group.add_child(bar)
static func compare(c,i:int) -> String:
	var part:String = c.PARTS[i]
	var modules:Array = c.book.d.modules
	var signum := -1 if part in modules else 1
	var gain := signum if i==0 else 0
	var capacity := 140 if "Battery" in modules else 100
	var mass:int = roundi(c.car.mass)
	var load:int = c.car.capacity()
	var info := "%s socket   /   %s\n"%[SLOT[i],c.DETAILS[i]]
	info += "Mass   %d → %d kg     •     Payload limit   %d → %d kg\n"%[mass,mass+40*gain,load,load+80*gain]
	info += "Charge capacity   %d → %d"%[capacity,capacity+(40*signum if i==2 else 0)]
	var other:String = "Repair kit" if i==6 else "Cutter cradle"
	if i>=6 and other in modules and signum>0: info += "\nReplaces "+other+". The removed part stays in storage."
	return info
static func snapshot(c) -> Dictionary:
	return {"data":c.book.d.duplicate(true),"charge":c.car.charge,"wear":c.car.wear}
static func persist(c,old:Dictionary,back:Callable) -> bool:
	c.save_now()
	if not c.save_error: return true
	c.book.d = old.data
	c.manifest()
	c.car.charge = old.charge
	c.car.wear = old.wear
	c.panel("Changes reversed","The checkpoint could not be written. Materials, equipment and rover condition have been restored.",back)
	c.ui.choice("Back",back)
	return false

