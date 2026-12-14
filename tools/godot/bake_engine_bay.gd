extends SceneTree
## Erzeugt das Motorraumfoto aus eigener Geometrie in Metern, ohne externe Modelle.
var builder = preload("res://workshop/engine_bay.gd").new()
var bay = builder.bay

func _initialize():
	call_deferred("bake")

func lamp(pos, tint, power, size_m):
	var light = OmniLight3D.new()
	light.position = pos
	light.light_color = Color(tint)
	light.light_energy = power
	light.omni_range = 4
	light.light_size = size_m
	light.shadow_enabled = true
	bay.add_child(light)

func bake():
	builder.palette()
	var surface = NoiseTexture2D.new()
	var grain = FastNoiseLite.new()
	grain.frequency = 0.30
	surface.noise = grain
	surface.as_normal_map = true
	surface.bump_strength = 0.6
	await surface.changed
	for key in ["red","rubber","aluminium","steel","reservoir"]:
		var m = builder.paint[key]
		m.normal_enabled = true
		m.normal_texture = surface
		m.normal_scale = 0.33 if key == "red" else 0.17
		m.uv1_triplanar = true
		m.uv1_scale = Vector3.ONE*5
	var view = SubViewport.new()
	view.size = Vector2i(1920,1080)
	view.own_world_3d = true
	view.msaa_3d = Viewport.MSAA_4X
	root.add_child(view)
	view.add_child(bay)
	var camera = Camera3D.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("192126")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("b1c2c7")
	env.ambient_light_energy = 0.52
	env.ssao_enabled = true
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	camera.environment = env
	camera.near = 0.02
	camera.fov = 39
	bay.add_child(camera)
	camera.position = Vector3(-0.75,1.24,0.94)
	camera.look_at(Vector3(-0.19,0.22,-0.01))
	builder.engine()
	lamp(Vector3(-0.3,1.18,0.7),"fff1d2",1.20,0.38)
	lamp(Vector3(0.75,0.90,-0.5),"a9cced",1.10,0.30)
	lamp(Vector3(-0.8,0.62,-0.4),"e7bfa1",0.33,0.15)
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	for i in 10: await RenderingServer.frame_post_draw
	var err = view.get_texture().get_image().save_jpg("res://settings/motorraum.jpg",0.94)
	quit(0 if err == OK else 1)
