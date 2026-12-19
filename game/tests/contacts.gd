extends SceneTree

const Session = preload("res://boot/session.gd")
var game := Session.new()
var failures := 0

func _initialize() -> void:
	start.call_deferred()

func start() -> void:
	game.preferences.path = ""
	game.input.manage_pointer = false
	root.add_child(game)
	game.begin_trial()
	await physics_frame
	await physics_frame
	# Sample the authored motion without locomotion or physics interpolation.
	game.set_physics_process(false)
	var player := game.player
	var rig := player.suit
	var paths: Array[Node3D] = game.course.targets.duplicate()
	paths.append_array(game.world.stations.gate.catwalk.tags)
	for tag in paths:
		var ladder: bool = tag.get_meta("traversal")=="ladder"
		var rise: float = tag.get_meta("rise")
		var probes := [0.] if ladder else [-1.35,0.,1.35]
		var hand_max := 0.
		var foot_max := 0.
		var hands := 0
		var feet := 0
		for x in probes:
			var travel := game.traverse
			travel.tag = tag
			travel.rise = rise
			travel.ladder = ladder
			travel.mount = tag.to_global(Vector3(0,.006,.545))
			travel.start = tag.to_global(Vector3(x,.005,.88))
			travel.finish = tag.to_global(Vector3(x,rise+.009,-.74) if ladder else Vector3(x,.01,-1.04))
			for n in 301:
				var t := n/300.
				player.global_position = travel._point(t)
				rig.global_rotation.y = tag.global_rotation.y
				rig.traverse(tag,t,rise,ladder)
				for i in 2:
					if rig.gripping[i]:
						var world_target := rig.grip_goals[i]
						var goal := tag.to_local(world_target)
						var expected := Vector3(float(x)+(i*2.-1.)*.294,rise+.047,.14)
						if ladder:
							var h := rig.rung_ids[i]*.3
							expected = Vector3((i*2.-1.)*.25,h,.18) if h<rise+.001 else Vector3((i*2.-1.)*.49,minf(rise+.70,h),.16)
						var diff := tag.to_local(rig.hands[i].global_position).distance_to(expected)
						if diff>hand_max+.006:
							print("peak palm ",diff," at ",t," expected ",expected," goal ",goal)
						hand_max = maxf(hand_max,diff)
						hands += 1
					if rig.rung_foot[i]>=1:
						var sole := tag.to_local(rig.boots[i].to_global(Vector3(0,-.1275,-.13)))
						var delta := sole.distance_to(Vector3((i*2.-1.)*.155,.30*rig.rung_foot[i]+.033,.18))
						if delta>foot_max+.009:
							print("peak boot ",delta," at ",t," rung ",rig.rung_foot[i])
						foot_max = maxf(foot_max,delta)
						feet += 1
		var ok := hands>=80 and hand_max<.02 and (not ladder or (feet>80 and foot_max<.03))
		print("PASS  " if ok else "FAIL  ",tag.get_meta("traversal")," rise ",rise," m   palm ",hands," samples, peak ",hand_max," m   rung feet ",feet," samples, peak ",foot_max," m")
		if not ok:
			failures += 1
	print("CONTACTS DONE failures ",failures)
	quit(failures)
