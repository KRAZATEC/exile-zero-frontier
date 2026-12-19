extends RefCounted
enum Stage { PATROL, INVESTIGATE, PURSUE, SEARCH, RETURN }
var stage := Stage.PATROL
var target := Vector3.ZERO
var suspicion := 0.
var memory := 0.
var last_event := 0.
var sample := 0.
var iris := 0.
var face := Vector3.BACK
func reset() -> void:
	stage = Stage.PATROL
	suspicion = 0.
	memory = 0.
	face = Vector3.BACK
	sample = 0.
func sense(pos:Vector3,seen:bool,heard:bool,quiet:bool) -> void:
	if seen or heard:
		suspicion = minf(1.,suspicion+.2*(.36 if quiet else 1./1.4))
		target = Vector3(clampf(pos.x,-7.,7.),1.47,clampf(pos.z,-30.,-20.))
		memory = 2. if seen else 1.
		stage = Stage.PURSUE if seen and suspicion>=.68 else Stage.INVESTIGATE
	else:
		suspicion = maxf(0.,suspicion-.2/3.)
		memory = maxf(0.,memory-.2)
		if stage in [Stage.PURSUE,Stage.INVESTIGATE] and memory<=.001:
			stage = Stage.SEARCH
			memory = 2.4
		elif stage==Stage.SEARCH and memory<=.001:
			stage = Stage.RETURN
func update(dt:float,c) -> void:
	var robot = c.yard.bot
	var patrol := Vector3(5.*sin(c.clock*.72),1.47,-25)
	var pos:Vector3 = c.player.position-c.yard.position
	var active:bool = c.action()=="door" and not c.book.has("service")
	var covered:bool = pos.z> -20.5 and pos.x< -4. or pos.x< -7.35 and pos.y>1.2
	if not active:
		reset()
		patrol.x = 7.8
	if c.zone_time<.15: robot.position = patrol
	var offset:Vector3 = pos+Vector3.UP-robot.position
	sample -= dt
	if active and sample<=0.:
		sample += .2
		var cone := face.dot(offset.normalized())>cos(deg_to_rad(42.5))
		var exposed:bool = not covered and c.mode=="foot" and offset.length()<=16. and cone
		var seen:bool = exposed and (c.clear_line(robot.global_position,c.player.position+Vector3.UP*1.55) or c.clear_line(robot.global_position,c.player.position+Vector3.UP*.93))
		var hearing:bool = c.mode=="foot" and not covered and offset.length()<6. and c.player.velocity.length()>5.3
		sense(pos,seen,hearing,c.input.low or c.book.d.difficulty==0)
	if stage in [Stage.INVESTIGATE,Stage.PURSUE,Stage.SEARCH]: patrol = target
	if stage==Stage.RETURN and patrol.distance_to(robot.position)<.5: stage = Stage.PATROL
	var angle := sin(c.clock*1.7)*.33
	if stage==Stage.SEARCH: angle = sin(c.clock*3.1)*1.31
	if stage==Stage.PURSUE or stage==Stage.INVESTIGATE:
		var d:Vector3 = target-robot.position
		angle = atan2(d.x,d.z) if d.length()>.21 else robot.rotation.y
	robot.rotation.y = lerp_angle(robot.rotation.y,angle,minf(1.,dt*3.))
	face = robot.basis.z
	robot.position = robot.position.move_toward(patrol,dt*(4. if stage==Stage.PURSUE else 3.))
	robot.position.y = 1.47+sin(c.clock*5.)*.06
	c.alarm = suspicion
	c.yard.eye.material_override.albedo_color = c.yard.LIT.lerp(c.yard.RED,suspicion)
	c.yard.eye.scale.x = 1.-suspicion*.52
	last_event -= dt
	if last_event<0. and active and suspicion>.03:
		last_event = lerpf(1.2,.27,suspicion)
		c.radio.play_event("servo",2)
		c.ui.caption("[Inspector motor accelerating]" if suspicion>.5 else "[Inspector motor nearby]")
	if suspicion>.99 and offset.length()<3. and active and not covered and stage==Stage.PURSUE:
		c.recover()
		c.ui.note("Inspection failed. The wrap is safe. Try the service light.")
