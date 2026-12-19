extends SceneTree
const Strata = preload("res://production/strata.gd")
const SWATCHES := ["basalt","ceramic","alloy","regolith","frost"]
func _initialize() -> void:
	run.call_deferred()
func run() -> void:
	var scene := Node3D.new()
	root.add_child(scene)
	var world := WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("233043")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("c3d9ee")
	world.environment.ambient_light_energy = .35
	scene.add_child(world)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 6.4
	camera.position = Vector3(0,0,9)
	scene.add_child(camera)
	var lamp := DirectionalLight3D.new()
	scene.add_child(lamp)
	var title := Label.new()
	title.position = Vector2(63,32)
	title.add_theme_font_size_override("font_size",26)
	root.add_child(title)
	for i in SWATCHES.size():
		var key:String = SWATCHES[i]
		for suffix in ["base","n","orm"]:
			var path := "res://production/%s_%s.png"%[key,suffix]
			var cfg := ConfigFile.new()
			if cfg.load(path+".import")!=OK or not cfg.get_value("params","mipmaps/generate",false):
				push_error("Missing mipmaps "+path)
				quit(1)
				return
			var formats = cfg.get_value("remap","metadata").imported_formats
			if not ("s3tc_bptc" in formats and "etc2_astc" in formats):
				push_error("Missing texture variant "+path)
				quit(1)
				return
		for row in 2:
			var sample := MeshInstance3D.new()
			sample.mesh = SphereMesh.new()
			sample.mesh.radius = .91
			sample.mesh.height = 1.82
			sample.position = Vector3((i-2)*2.17,.96-2.26*row,0.)
			sample.material_override = Strata.material(key,1.85,1. if i==0 else 0.)
			sample.material_override.set_shader_parameter("wet",float(row))
			scene.add_child(sample)
		var label := Label.new()
		label.text = key.capitalize()
		label.position = Vector2(540.+(i-2)*244.,624.)
		label.size.x = 200.
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",21)
		root.add_child(label)
	var api := RenderingServer.get_current_rendering_method()
	for i in 3:
		var name:String = ["neutral","low","grazing"][i]
		title.text = "EXILE     /     "+api.to_upper()+"     /     "+name.to_upper()+"     /     DRY AND WET"
		lamp.rotation_degrees = [Vector3(-32,-28,0),Vector3(-18,32,0),Vector3(-5,-78,0)][i]
		lamp.light_energy = [1.,.27,1.45][i]
		for frame in 12: await process_frame
		await RenderingServer.frame_post_draw
		var capture := root.get_texture().get_image()
		var dest := "res://../evidence/resonance/"+api+"-"+name+".png"
		if capture.save_png(ProjectSettings.globalize_path(dest))!=OK:
			quit(1)
			return
		print("PASS ",dest)
	print("MATERIALS DONE ",api)
	quit()
