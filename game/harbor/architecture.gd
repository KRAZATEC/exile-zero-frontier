extends RefCounted
const Batch = preload("res://world/batch.gd")
const INK := Color("1b3143")
const IVORY := Color("dccfb2")
const RUST := Color("ab4b2b")
const TRIM := ["ffbe67","f69537","db9571","f0bd4f","6ee6bf","e95737"]
var paint := ShaderMaterial.new()
var close
var middle
var zone:int
var accent:Color
var mobile := OS.has_feature("mobile")
func begin(site) -> void:
	zone = site.zone
	accent = Color(TRIM[zone])
	paint.shader = preload("res://harbor/panels.gdshader")
	paint.set_shader_parameter("trim",accent)
	middle = Batch.new(site,"Facade")
	close = Batch.new(site,"Facade")
func update(day:float,front:float,live:bool) -> void:
	paint.set_shader_parameter("night",1.-smoothstep(.18,.86,day) if zone!=3 else .72)
	paint.set_shader_parameter("rain",front if zone in [0,2,4] else 0.)
	paint.set_shader_parameter("restored",1. if live else 0.)
func finish() -> void:
	middle.finish(paint,false)
	if zone!=0:
		var fine = close.finish(null,false)
		fine.visibility_range_end = 65. if mobile else 105.
		fine.visibility_range_end_margin = 5.
	else: close.body.free()
func tower(b,p:Vector3,h:float,k:int,coat:Color,quay:bool) -> void:
	b.collider(p+Vector3.UP*h*.5,Vector3(8,h,8))
	middle.box(p+Vector3.UP*h*.5,Vector3(8,h,8),coat)
	var roof := p+Vector3.UP*h
	var cap := Color("dce8e8") if zone==5 else IVORY
	b.box(roof,Vector3(8.52,.39,8.52),cap)
	var side := -signf(p.x)
	for x in [-1.,1.]:
		b.box(p+Vector3(3.83*x,h*.5,3.98),Vector3(.38,h,.44),INK)
		b.box(p+Vector3(3.98*side,h*.5,x*3.78),Vector3(.42,h,.42),INK)
	for j in range(1,int(h/3.)):
		if j%3==0 or (quay and j<4):
			b.box(p+Vector3.UP*(3.*j),Vector3(8.42,.25,8.42),accent if quay else INK)
	if k%3==1:
		var base := roof+Vector3(1.94,.22,-1.76)
		match zone:
			0,2:
				# Paired repeater aerials and their insulated crossbars.
				for s in [-1.,1.]:
					var mast := base+Vector3(.75*s,0,0)
					b.beam(mast,mast+Vector3.UP*4.7,.12,INK)
					for j in 3:
						b.box(mast+Vector3(0,3.35+j*.54,0),Vector3(.15,.13,2.6-.55*j),accent)
				b.beam(base+Vector3(-.75,1,0),base+Vector3(.75,2.9,0),.1,IVORY)
			1,3:
				for j in 2:
					var vent := base+Vector3(0,0,1.48*j)
					b.box(vent+Vector3.UP*1.5,Vector3(1.24,3.,1.24),RUST)
					for rim in [2.4,2.8,3.2]:
						b.box(vent+Vector3.UP*rim,Vector3(1.54,.17,1.54),INK)
			4:
				for s in [-1.,1.]:
					b.box(base+Vector3(.84*s,1.2,0),Vector3(.22,2.4,1.7),INK)
				b.box(base+Vector3.UP*3.,Vector3(2.36,2.46,2.36),accent)
				for rim in [1.84,3.,4.21]:
					b.box(base+Vector3.UP*rim,Vector3(2.51,.15,2.51),INK)
			5:
				for j in 4:
					b.box(base+Vector3(0,.62+j*.91,0),Vector3(3.2,.68,.16),IVORY,Basis(Vector3.RIGHT,.38))
				for s in [-1.,1.]:
					b.box(base+Vector3(s,1.9,-.22),Vector3(.15,3.8,.15),RUST)
	if zone==3: return
	var height := 1.5+float(k%4)
	b.box(roof+Vector3(-1,height*.5,-.8),Vector3(3.8,height,3.4),INK)
	for i in 3:
		b.box(roof+Vector3(-1,.4+i*.35,.95),Vector3(3.4,.1,.22),cap)
	if k%3==0 or zone==5:
		var foot := roof+Vector3(2.1,0,2.)
		var fork := foot+Vector3.UP*(5. if zone!=5 else 11.)
		b.beam(foot,fork,.29,INK)
		for s in [-1.,1.]:
			var end := fork+Vector3(s*1.56,2.2,0)
			if k==0 and s<0.: end.y -= 2.8
			b.beam(fork,end,.24,cap)
			b.box(end,Vector3(.37,.61,.37),accent)
		if k==6: b.box(fork,Vector3(1.1,.59,.55),RUST)
func frontage(b,p:Vector3,i:int,side:int,coat:Color) -> void:
	var face := Vector3(-side,0,0)
	var edge := p+face*3.
	b.collider(p+Vector3.UP*3.,Vector3(6,6,7))
	middle.box(p+Vector3.UP*3.,Vector3(6,6,7),coat)
	for z in [-3.28,3.28]:
		b.box(edge+Vector3(0,3.,z),Vector3(.38,6.1,.38),INK)
		b.box(edge+Vector3(0,1.25,z),Vector3(.42,.39,.44),accent)
		b.beam(edge+Vector3(0,2.25,z),edge+face*.8+Vector3(0,3.,z),.13,IVORY)
	for h in [3.,6.]:
		b.box(p+Vector3.UP*h,Vector3(7.65,.17,7.68),IVORY)
		b.box(edge+face*.78+Vector3.UP*(h-.14),Vector3(.11,.15,7.65),INK)
	for j in 2:
		var base := edge+Vector3.UP*(3.*j)
		match zone:
			1:
				for k in 6:
					var q := base+Vector3(0,1.55,k-2.5)
					close.box(q+face*.21,Vector3(.48,2.34,.12),RUST,Basis(Vector3.UP,.43))
			2:
				for k in 7:
					if (k+i+j)%3==1: continue
					var q := base+Vector3(0,2.3,k-3)
					for n in (3 if mobile else 6):
						close.box(q+face*.19-Vector3.UP*(n*.18),Vector3(.35,.054,.94),IVORY if k%2 else accent,Basis(Vector3.BACK,side*.39))
			3:
				for z in [-2.8,2.8]:
					b.beam(base+Vector3(0,.13,z),base+Vector3(0,2.88,-z),.17,accent)
				for k in 3:
					close.box(base+Vector3(0,.53+k*.24,0),Vector3(.47,.17,6.5),RUST)
			4:
				for k in range(-5,6):
					var q := base+face*.38+Vector3(0,2.9,k*.54)
					var end := q+face*.18-Vector3.UP*(2.31-.046*k*k)
					close.beam(q,end,.037,IVORY)
					close.box(end,Vector3(.1,.17,.11),accent if k%2 else RUST)
					if k<5:
						var change := Vector3(0,.046*(2*k+1),.54)
						for row in (3 if mobile else 6):
							var t := float(row+1)/(3. if mobile else 6.)
							close.beam(q.lerp(end,t),q.lerp(end,t)+Vector3(0,0,.54).lerp(change,t),.029,IVORY)
			5:
				for k in 5:
					var q := base+Vector3(0,2.52,k*1.31-2.62)
					close.box(q+face*.41,Vector3(.99,.11,1.27),Color("e3eff7"),Basis(Vector3.BACK,side*.29))
					close.box(q+face*.69-Vector3.UP*.34,Vector3(.1,.41,.1),accent)
	var roof := p+Vector3.UP*6.12
	if zone==5:
		b.beam(roof,roof+Vector3.UP*3.,.1,INK)
		b.box(roof+Vector3(-.71,2.74,0),Vector3(1.42,.61,.09),accent)
	elif zone!=3:
		for j in 3:
			b.box(roof+Vector3(0,.51,j*1.84-1.84),Vector3(3.96,.13,1.68),INK,Basis(Vector3.BACK,.22*side))
			b.box(roof+Vector3(0,.24,j*1.84-1.84),Vector3(.24,.54,1.33),IVORY)

