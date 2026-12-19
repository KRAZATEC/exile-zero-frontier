extends SceneTree
const Car = preload("res://campaign/rover.gd")
var car := Car.new()
var errors := 0
func _initialize() -> void:
	Engine.max_physics_steps_per_frame = 64
	Engine.time_scale = 8.
	Engine.physics_ticks_per_second = 480
	start.call_deferred()
func wait_steps(n: int) -> void:
	for i in n:
		await physics_frame
func check(ok: bool, label: String) -> void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:
		errors += 1
func start() -> void:
	var floor_body := StaticBody3D.new()
	var floor_shape := CollisionShape3D.new()
	floor_shape.shape = BoxShape3D.new()
	floor_shape.shape.size = Vector3(240,1,400)
	floor_body.add_child(floor_shape)
	root.add_child(floor_body)
	floor_body.position.y = -.5
	root.add_child(car)
	car.recover(Vector3.ZERO)
	await wait_steps(160)
	check(absf(car.position.y-.789)<.035 and car.contacts==4,"settled height %.4f and four contacts"%car.position.y)
	check(not car.configure([],260,0),"overload rejected")
	for weight in [0,225]:
		for surface in 6:
			var distances := []
			for attempt in 10:
				car.recover(Vector3.ZERO)
				car.configure([],weight,0)
				car.surface = surface
				await wait_steps(60)
				car.occupied = true
				car.parking = false
				car.throttle = 1.
				for i in 950:
					await physics_frame
					if car.speed()>=12.:
						break
				if car.speed()<11.95:
					print("Speed ",car.speed()," p ",car.position," traction ",car.grip)
					check(false,"failed acceleration")
					quit(1)
					return
				car.parking = true
				var from := car.position
				for i in 540:
					await physics_frame
					if absf(car.speed())<.18:
						break
				if absf(car.speed())>.2:
					check(false,"brake")
				distances.append(car.position.distance_to(from))
			check(distances.max()<distances.min()*1.1,"load %d surface %d stops %.2f to %.2f m"%[weight,surface,distances.min(),distances.max()])
	car.configure(["Rack"],264,1)
	for i in 10:
		car.rotation.z = PI
		await wait_steps(4)
		car.recover(Vector3.ZERO)
		await wait_steps(50)
		check(car.payload==264 and car.passengers==1 and car.contacts==4 and car.global_basis.y.y>.96,"roll recovery %d"%i)
	car.surface = 0
	floor_body.rotation.x = deg_to_rad(12.)
	car.recover(Vector3.ZERO)
	car.rotation.x = deg_to_rad(12.)
	await wait_steps(130)
	var at := car.position
	await wait_steps(300)
	check(at.distance_to(car.position)<.2,"park creep %.3f"%at.distance_to(car.position))
	print("ROVER DONE ",errors)
	quit(errors)
