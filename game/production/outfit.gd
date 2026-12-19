extends RefCounted
const Batch = preload("res://world/batch.gd")
const INK := Color("142638")
const GOLD := Color("ed9542")
const LIGHT := Color("73fff2")
const PEARL := Color("e4ded3")
const SLATE := Color("3d4b5d")
const COPPER := Color("c88451")
const CRIMSON := Color("d74f39")
const SKIN := [Color("c08264"),Color("825448"),Color("e4ae87"),Color("a9694c")]
const HAIR := [Color("332a2c"),Color("43302a"),Color("213345"),Color("6b4436")]
static func details(actor) -> void:
	var shell := Batch.new(actor.hips,"Harness")
	for s in [-1.,1.]:
		for i in 7:
			var q := Vector3(s*(.121+.009*i),.237+i*.043,-.194)
			shell.box(q,Vector3(.05,.008,.016),INK,Basis(Vector3.BACK,-.18*s))
		var hip := Vector3(.197*s,.045,-.055)
		shell.box(hip,Vector3(.091,.169,.17),SLATE)
		shell.box(hip+Vector3(0,.03,-.076),Vector3(.102,.054,.06),INK)
		shell.box(hip+Vector3(0,.023,-.108),Vector3(.034,.032,.016),COPPER)
		for i in 4:
			var p := Vector3(.182*s,.275+.046*i,.35)
			shell.box(p,Vector3(.046,.024,.093),SLATE)
		shell.beam(Vector3(.18*s,.1,.26),Vector3(.18*s,.1,.41),.026,COPPER)
		shell.beam(Vector3(.18*s,.1,.41),Vector3(.18*s,.54,.41),.023,INK)
		shell.beam(Vector3(.18*s,.54,.41),Vector3(.18*s,.54,.23),.028,COPPER)
		for y in [.165,.24,.42,.49]:
			shell.box(Vector3(.18*s,y,.412),Vector3(.036,.026,.041),PEARL)
		shell.box(Vector3(.128*s,.28,.406),Vector3(.023,.112,.024),LIGHT)
		shell.box(Vector3(.11*s,.56,.26),Vector3(.037,.065,.12),SLATE)
	shell.beam(Vector3(-.16,.58,.29),Vector3(.16,.58,.29),.024,INK)
	shell.box(Vector3(0,.215,.387),Vector3(.182,.065,.029),INK)
	for j in 5:
		shell.box(Vector3((j-2)*.031,.215,.404),Vector3(.018,.032,.008),LIGHT if j<4 else GOLD)
	# Emergency locator clipped to the pack rail.
	var tag := Vector3(-.096,.404,.413)
	shell.box(tag,Vector3(.115,.17,.045),INK)
	shell.box(tag+Vector3(0,.036,.025),Vector3(.092,.061,.014),GOLD)
	for j in 3:
		shell.box(tag+Vector3(0,-.018-j*.019,.026),Vector3(.072,.008,.01),PEARL)
	shell.beam(tag+Vector3(-.036,.08,0),tag+Vector3(-.062,.286,0),.014,SLATE)
	shell.box(tag+Vector3(-.062,.286,0),Vector3(.022,.031,.022),LIGHT)
	shell.finish()
	var trim := Batch.new(actor.head,"HelmetTrim")
	for s in [-1.,1.]:
		for i in 8:
			var pos := Vector3(s*.218,.043*cos(i*PI*.25)-.01,.043*sin(i*PI*.25))
			trim.box(pos,Vector3(.012,.011,.011),INK)
		for i in 5:
			trim.box(Vector3(.045*s,.157-i*.001,-.115+i*.012),Vector3(.018,.011,.005),SLATE)
		trim.box(Vector3(.118*s,-.101,-.134),Vector3(.04,.04,.063),SLATE)
		trim.beam(Vector3(.197*s,-.045,-.006),Vector3(.122*s,-.13,-.18),.015,INK)
		trim.box(Vector3(.066*s,-.118,-.189),Vector3(.028,.025,.024),GOLD)
	trim.finish()

static func specialist(actor,role:String) -> void:
	var suit := Batch.new(actor.hips,"Profession")
	var gear := Batch.new(actor.head,"HeadGear")
	match role:
		"Sela":
			for s in [-1.,1.]:
				suit.beam(Vector3(.195*s,.48,-.142),Vector3(.094*s,.15,-.227),.041,Color("39b4a9"))
				gear.box(Vector3(s*.219,.008,.0),Vector3(.05,.116,.107),LIGHT)
			for i in 7:
				suit.box(Vector3(-.132+.045*i,.156,-.217),Vector3(.034,.066,.035),COPPER)
			var cup := Batch.new(actor.hands[1],"Resonator")
			for j in 14:
				var p := Vector3.RIGHT.rotated(Vector3.UP,j*TAU/14.)*.063
				cup.box(p+Vector3.DOWN*.063,Vector3(.033,.13,.031),COPPER)
			cup.beam(Vector3(.067,0,0),Vector3(.122,-.062,0),.022,PEARL)
			cup.beam(Vector3(.122,-.062,0),Vector3(.067,-.107,0),.022,PEARL)
			cup.finish()
		"Olan":
			for s in [-1.,1.]:
				suit.box(Vector3(.222*s,.26,.051),Vector3(.108,.38,.32),Color("bc772b"))
				suit.box(Vector3(.231*s,.31,-.117),Vector3(.097,.064,.048),PEARL)
				gear.beam(Vector3(.225*s,.04,0),Vector3(.142*s,.231,0),.028,COPPER)
				gear.beam(Vector3(.14*s,.231,0),Vector3(0,.245,0),.023,COPPER)
				gear.beam(Vector3(.18*s,.135,.085),Vector3(.12*s,.135,-.199),.018,INK)
			gear.box(Vector3(0,.196,-.166),Vector3(.214,.103,.13),INK)
			gear.box(Vector3(0,.196,-.232),Vector3(.154,.072,.025),Color("ffde85"))
		"Jun":
			for j in 16:
				var p := Vector3.RIGHT.rotated(Vector3.UP,TAU*j/16.)
				var coat := Color("0a7176")
				suit.box(p*Vector3(.241,0,.181)+Vector3.DOWN*.047,Vector3(.09,.32,.096),coat,Basis(Vector3.UP,j*TAU/16.))
				suit.box(p*Vector3(.248,0,.191)+Vector3.DOWN*.173,Vector3(.09,.031,.095),GOLD,Basis(Vector3.UP,j*TAU/16.))
			for s in [-1.,1.]:
				suit.box(Vector3(.192*s,.358,-.174),Vector3(.093,.29,.1),GOLD)
				gear.box(Vector3(.195*s,.015,0),Vector3(.058,.166,.082),Color("127d80"))
		"Nima":
			for s in [-1.,1.]:
				suit.beam(Vector3(.17*s,.49,-.217),Vector3(.065*s,.04,-.19),.065,CRIMSON)
				gear.beam(Vector3(.214*s,.018,0),Vector3(.248*s,.254+s*.14,0),.017,SLATE)
				gear.box(Vector3(.248*s,.26+s*.14,0),Vector3(.026,.046,.026),LIGHT)
			for j in 8: suit.box(Vector3(-.142+j*.04,.08,-.191),Vector3(.031,.09,.055),SLATE)
		_:
			gear.box(Vector3(0,.186,0),Vector3(.15,.04,.22),GOLD)
			suit.box(Vector3(0,.23,-.186),Vector3(.19,.074,.04),GOLD)
	suit.finish()
	gear.finish()
	actor.set_meta("role",role)

static func face(actor,face_id:int,hair_id:int) -> void:
	if not actor.has_meta("helmet"):
		actor.set_meta("helmet",actor.head.get_children())
	var old = actor.head.get_node_or_null("Portrait")
	if old:
		for part in old.get_children(): actor.parts.erase(part)
		actor.head.remove_child(old)
		old.queue_free()
	for piece in actor.get_meta("helmet"): piece.visible = face_id<0
	if face_id<0: return
	var root := Node3D.new()
	root.name = "Portrait"
	actor.head.add_child(root)
	var skin:Color = SKIN[face_id%4]
	var hair:Color = HAIR[hair_id%4]
	var eyes := []
	var pupils := []
	var iris:Color = [Color("416251"),Color("70412e"),Color("365875"),Color("855332")][face_id%4]
	var y := .005
	actor._part(root,Vector3(0,-.122,0),Vector3(.167,.145,.155),skin,2)
	actor._part(root,Vector3(0,y,0),Vector3(.279,.34,.286),skin,1)
	actor._part(root,Vector3(0,-.046,-.04),Vector3(.233,.225,.217),skin,1)
	actor._part(root,Vector3(0,-.035,-.144),Vector3(.039,.059,.037),skin.lightened(.05),1)
	actor._part(root,Vector3(0,-.084,-.137),Vector3(.069,.011,.009),skin.darkened(.45),1)
	for side in [-1.,1.]:
		actor._part(root,Vector3(.131*side,-.025,0),Vector3(.043,.076,.046),skin,1)
		actor._part(root,Vector3(.131*side,-.025,-.019),Vector3(.022,.047,.012),skin.darkened(.22),1)
		actor._part(root,Vector3(.072*side,-.047,-.115),Vector3(.062,.028,.013),skin.lerp(CRIMSON,.12),1)
		var white = actor._part(root,Vector3(.054*side,.002,-.134),Vector3(.048,.022,.014),PEARL,1)
		var ring = actor._part(root,Vector3(.054*side,.002,-.141),Vector3(.023,.022,.011),iris,1)
		var pupil = actor._part(root,Vector3(.054*side,.002,-.146),Vector3(.012,.014,.007),INK,1)
		var glint = actor._part(root,Vector3(.051*side,.007,-.15),Vector3(.005,.005,.004),PEARL,1)
		for part in [white,ring,pupil,glint]:
			eyes.append([part,part.scale.y])
			if part!=white: pupils.append([part,part.position.x])
		actor._part(root,Vector3(.054*side,.013,-.136),Vector3(.051,.005,.011),hair,1).rotation.z = .06*side
		actor._part(root,Vector3(.056*side,.028,-.132),Vector3(.064,.013,.014),hair,1).rotation.z = -.14*side
	actor._part(root,Vector3(0,.077,.028),Vector3(.304,.233,.297),hair,1)
	actor._part(root,Vector3(0,.022,.086),Vector3(.27,.276,.143),hair,1)
	if hair_id==1:
		actor._part(root,Vector3(0,.127,.156),Vector3(.196,.194,.196),hair,1)
	elif hair_id==2:
		for j in 11:
			var a := j*TAU/11.
			actor._part(root,Vector3(.118*cos(a),.116,.104*sin(a)),Vector3(.113,.118,.11),hair,1)
	elif hair_id==3:
		for side in [-1.,1.]:
			actor._part(root,Vector3(.131*side,-.009,.04),Vector3(.074,.269,.197),hair,1)
	else:
		actor._part(root,Vector3(-.032,.11,-.073),Vector3(.21,.113,.151),hair,1).rotation.z = .22
	root.set_meta("eyes",eyes)
	root.set_meta("pupils",pupils)
	actor.head.set_meta("open",true)
