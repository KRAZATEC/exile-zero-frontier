extends SceneTree

const Explorer = preload("res://actors/player/explorer.gd")
const Rig = preload("res://actors/player/rig.gd")
const DT := 1./60.
var actor := Explorer.new()
var world := Node3D.new()
var errors := 0
var deck := AnimatableBody3D.new()
var camera := Rig.new()

func _initialize() -> void:
	run.call_deferred()

func expect(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
	print("PASS  " if ok else "FAIL  ",label)

func shape(parent: PhysicsBody3D, dims: Vector3) -> void:
	var collider := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = dims
	collider.shape = box
	parent.add_child(collider)

func solid(at: Vector3, dims: Vector3, angle := 0.) -> StaticBody3D:
	var body := StaticBody3D.new()
	world.add_child(body)
	shape(body,dims)
	body.position = at
	body.rotation.x = deg_to_rad(angle)
	return body

func advance(count: int, direction := Vector3.ZERO, low := false) -> void:
	for i in count:
		await physics_frame
		actor.tick(direction,DT,false,low,false)

func reset(at: Vector3) -> void:
	actor.reset_at(at,0.)
	await advance(24)

func run() -> void:
	root.add_child(world)
	world.add_child(actor)
	world.add_child(camera)
	solid(Vector3(0,-.5,0),Vector3(12,1,55))
	for i in 3:
		solid(Vector3(14+i*9,0,0),Vector3(7,.3,16),[20.,40.,46.][i])
	solid(Vector3(42,-.5,0),Vector3(7,1,19))
	solid(Vector3(42,.1,-.15),Vector3(4,.2,.3))
	solid(Vector3(42,.17,-3.2),Vector3(4,.34,.42))
	solid(Vector3(52,-.5,0),Vector3(7,1,19))
	solid(Vector3(52,1.52,0),Vector3(5,.18,3.))
	world.add_child(deck)
	deck.position = Vector3(70,-.5,0)
	shape(deck,Vector3(7,1,9))
	await reset(Vector3(0,.04,16))
	await advance(30,Vector3.FORWARD)
	var initial := actor.position
	await advance(180,Vector3.FORWARD)
	var distance := actor.position.distance_to(initial)
	expect(absf(distance-13.2)<.396,"3 s run %.5f m expected 13.2"%distance)
	var angle := actor.suit.rotation.y
	await advance(6,Vector3.BACK)
	expect(absf(angle_difference(actor.suit.rotation.y,angle))<.1,"turn waits for deceleration")
	var peak := 0.
	for i in 42:
		var before := actor.suit.rotation.y
		await advance(1,Vector3.BACK)
		peak = maxf(peak,absf(angle_difference(before,actor.suit.rotation.y)))
	expect(absf(angle_difference(actor.suit.rotation.y,PI))<.01 and peak<=deg_to_rad(9.01),"pivot %.2f degrees / s"%rad_to_deg(peak/DT))
	await advance(18)
	actor.tick(Vector3.ZERO,DT,false,false,true)
	var highest := actor.position.y
	for i in 38:
		await advance(1)
		highest = maxf(highest,actor.position.y)
	expect(highest>.74 and highest<.94 and actor.is_on_floor(),"jump height %.3f m and grounded"%highest)
	await reset(Vector3(0,3.5,0))
	await advance(18)
	expect(actor.heavy and actor.is_on_floor(),"heavy landing")
	var anchor := actor.anchor
	actor.position.y = -14.
	await advance(5)
	expect(actor.position.distance_to(anchor)<.04 and actor.is_on_floor(),"fall recovery")
	for i in 3:
		await reset(Vector3(14+i*9,.38,0))
		var from := actor.position
		await advance(44,Vector3.FORWARD)
		var gain := actor.position.y-from.y
		var passable := gain>.48 and actor.is_on_floor()
		expect(passable==(i<2),"grade %d degrees gain %.3f m"%[[20,40,46][i],gain])
	await reset(Vector3(42,.06,1.55))
	var top := 0.
	for i in 90:
		await advance(1,Vector3.FORWARD)
		top = maxf(top,actor.position.y)
	expect(top>.17 and actor.position.z< -2. and actor.position.z> -3.,"thin tread and tall riser %.3f m at %.3f"%[top,actor.position.z])
	await reset(Vector3(52,.06,3.))
	await advance(110,Vector3.FORWARD,true)
	await advance(4)
	expect(actor.crouched,"blocked standing")
	await advance(96,Vector3.FORWARD)
	expect(not actor.crouched,"stand after clearance")
	await reset(Vector3(70,.04,0))
	var origin := deck.position
	var foot := deck.to_local(actor.suit.boots[0].global_position)
	var drift := 0.
	for i in 90:
		deck.position = origin+Vector3.RIGHT*i*.012
		await advance(1)
		drift = maxf(drift,foot.distance_to(deck.to_local(actor.suit.boots[0].global_position)))
	expect(actor.position.x>70.9 and drift<.03,"moving deck boot drift %.4f m (actor %.3f)"%[drift,actor.position.x])
	await reset(Vector3(0,.04,0))
	camera.yaw = 0.
	camera.pitch = 0.
	var block := solid(Vector3(0,1.5,1.25),Vector3(5,3,.3))
	await advance(2)
	camera.follow(actor.position,DT)
	expect(camera.extension<1.1,"camera obstruction retracts")
	block.queue_free()
	await process_frame
	await advance(2)
	camera.follow(actor.position,DT)
	expect(camera.extension<1.45,"no instant camera pop")
	for i in 13:
		camera.follow(actor.position,DT)
	expect(is_equal_approx(camera.extension,3.6),"camera extension returns")
	print("MOTOR DONE failures ",errors)
	quit(errors)
