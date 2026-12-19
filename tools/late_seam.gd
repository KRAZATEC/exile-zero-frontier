extends "res://tests/strata.gd"

class SlowField extends "res://breakline/seam.gd":
	func generate(all:=false) -> void:
		OS.delay_msec(5000)
		super.generate(all)

class TestGallery extends "res://breakline/gallery.gd":
	var stall := true
	func preview(row:int) -> Dictionary:
		var offer := super.preview(row)
		if offer.is_empty() or not stall: return offer
		var draft = offer.field
		var slow := SlowField.new()
		slow.voids = draft.voids.duplicate()
		slow.dirty = draft.dirty.duplicate()
		slow.epoch = draft.epoch
		slow.revision = draft.revision
		slow.compact_geometry = draft.compact_geometry
		offer.field = slow
		return offer

func run() -> void:
	session.input.manage_pointer = false
	root.add_child(session)
	c = session.campaign
	c.store.folder = "user://late_seam_test"
	c.open_menu()
	session.preferences.intro = false
	c.start(1)
	c.beacon_done()
	c.book.fact("stop3")
	c.Gallery.enter(c)
	await ticks()
	c.yard.guide.reparent(c.yard)
	c.vault.free()
	var g := TestGallery.new()
	c.vault = g
	c.road.add_child(g)
	g.setup(c)
	c.recover()
	await ticks(16)
	var offer := g.preview(1)
	if offer.is_empty():
		quit(1)
		return
	var energy:float = c.book.d.power
	var begin := Time.get_ticks_msec()
	g.start(c,1,0,offer.point)
	await ticks(3)
	g.start(c,1,0,offer.point)
	check(c.busy and g.seam.revision==0 and not g.preview(1).is_empty(),"solid during pending work and duplicate submission")
	while c.busy and Time.get_ticks_msec()-begin<10000: await physics_frame
	print("ELAPSED ms ",Time.get_ticks_msec()-begin)
	check(not c.busy and Time.get_ticks_msec()-begin>=5000 and g.seam.revision==0 and not c.book.d.has("seam") and c.book.d.power==energy,"5 s delayed mesh and collision discarded")
	g.stall = false
	await cut(g,1)
	check(c.book.d.stock.Ore==1 and c.store.newest().d.seam.rev==1,"one payment after retry")
	c.title()
	await ticks()
	print("LATE DONE ",errors)
	quit(errors)

