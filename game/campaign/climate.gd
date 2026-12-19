extends RefCounted
const FRONT = ["Rain","Glass dust","Rain","Fog","Fog","Snow"]
var stamina := 100.
var stress := 0.
var rest := 0.
var shelter := 0.
var warning := ""
var strength := 0.
var forecast := ""
# The active district keeps the legacy front clock. Inactive districts retain their own phase.
static func enter(d:Dictionary,zone:int) -> void:
	if not d.has("fronts"):
		d.fronts = [0.,49.,103.,87.,126.,61.]
		d.weather_zone = zone
	d.fronts[int(d.weather_zone)] = d.front
	d.weather_zone = zone
	d.front = d.fronts[zone]
func tick(d,zone:int,dt:float,protected_area:bool,thin:bool,run:bool) -> bool:
	d.day = fposmod(d.day+dt,2160.)
	d.front = fposmod(d.front+dt,345.)
	strength = smoothstep(210.,230.,d.front)*(1.-smoothstep(320.,345.,d.front))
	forecast = ""
	if d.front>=180.:
		forecast = FRONT[zone]+(" in %ds"%ceil(210.-d.front) if d.front<210. else " front")
	var k:float = dt*[.5,1.,1.2][d.difficulty]
	var cold := zone==5 and not protected_area
	var sand := zone==1 and not protected_area and strength>0.
	var warm := zone==3 and thin
	stamina = clampf(stamina,0.,100.)
	if run:
		rest = 0.
		stamina = maxf(0.,stamina-10.*dt)
	else:
		rest += dt
		if rest>1.: stamina = minf(100.,stamina+dt*(7.5 if d.heat>70. else 15.))
	if protected_area:
		shelter += dt
		d.power = minf(100.,d.power+dt*2.)
		d.dust = maxf(0.,d.dust-dt*10.)
		if shelter>=3.: d.hp = minf(100.,d.hp+dt*5.)
	else: shelter = 0.
	if thin: d.o2 = maxf(0.,d.o2-k*(.5 if "Filter" in d.modules else 1.))
	else: d.o2 = minf(120.,d.o2+dt*6.)
	if warm or cold:
		d.heat = minf(100.,d.heat+1.2*k*(.35 if cold and "Winter liner" in d.modules else 1.)*(.52+.48*strength if cold else 1.))
	else: d.heat = maxf(0.,d.heat-dt*(4. if protected_area else .5))
	if sand: d.dust = minf(100.,d.dust+strength*k*(1. if "Seal kit" in d.modules else 2.))
	if d.heat>=100. or d.dust>=100. or d.o2<=0.:
		stress += dt
		if stress>=8.: d.hp = maxf(0.,d.hp-dt*2.)
	else: stress = 0.
	warning = forecast
	if stamina<96.: warning = "Stamina   %d"%stamina
	if cold or warm: warning = ("Cold" if cold else "Heat")+"   %d%%"%d.heat
	if sand or d.dust>=50.: warning = "Dust   %d%%"%d.dust
	if thin: warning = ("Return to air   " if d.o2<=20 else ("Low oxygen   " if d.o2<=40 else "Oxygen   "))+"%d s"%d.o2
	if stress>0.: warning = "Seek shelter   /   Health %d"%d.hp
	return d.hp<=0.
