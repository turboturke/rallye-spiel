extends Node3D
## Abmessungen von Front, Heck, Haube und Dach aus den Fahrzeugnetzen (m).
const HULL = {"groupB":Vector4(2.05,2.14,.86,1.43),"wrc":Vector4(2.08,2.28,1.,1.57),
	"wrc27":Vector4(1.92,2.26,1.,1.61),"compact":Vector4(1.65,2.07,.86,1.49),
	"futuro":Vector4(2.015,2.25,.84,1.305)}
const Aero = preload("res://workshop/aerodynamics.gd")
const FLOW = preload("res://workshop/streamlines.gdshader")
const Car = preload("res://scripts/car.gd")
const GOLD = Color("#ffca30")
var streams = []
var markers = []
var forces = Vector3.ZERO
var aero
var speed = 160
var distance = 0.
var previous_orbit
var previous_pitch
var gauge
var forces_label
var slider
var mode = 0

class Gauge extends Control:
	var loads = Vector2.ZERO
	func _ready():
		mouse_filter = MOUSE_FILTER_IGNORE
		custom_minimum_size = Vector2(392,103)

	func _draw():
		var ink = Color("#101923")
		var cyan = Color("#69e5f7")
		var amber = Color("#ffca30")
		draw_rect(Rect2(0,0,size.x,size.y),ink)
		draw_string(ThemeDB.fallback_font,Vector2(12,18),"AEROKRAFT PRO RAD    /    + ABTRIEB",0,-1,13,Color.WHITE)
		for i in 4:
			var p = Vector2(12+int(i/2)*size.x*.49,29+(i%2)*37)
			var force = loads[int(i/2)]
			var color = cyan if force>=0 else amber
			var text = "%s     %+.0f N" % [["VL","VR","HL","HR"][i],force]
			draw_string(ThemeDB.fallback_font,p+Vector2(0,14),text,0,-1,16,color)
			draw_rect(Rect2(p+Vector2(0,21),Vector2(162,4)),Color("394451"))
			draw_rect(Rect2(p+Vector2(0,21),Vector2(162.*absf(force)/maxf(1000.,maxf(absf(loads.x),absf(loads.y))),4)),color)
			if absf(force)>1.:
				var tip = p+Vector2(146,16 if force>0 else 0)
				var d = Vector2(0,signf(force))
				draw_line(tip-d*14,tip,color,2)
				for k in [-1,1]: draw_line(tip,tip-d*5+Vector2(5*k,0),color,2)

func start(game,s):
	previous_orbit = game.orbit
	previous_pitch = game.orbit_pitch
	game.orbit = 1.15
	game.orbit_pitch = .195
	game.workshop.hide()
	position = game.model.position
	scale = Vector3.ONE*Car.SCALE
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("7d858b")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("f5f7ff")
	env.ambient_light_energy = .27
	env.ambient_light_sky_contribution = 0.
	env.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	env.tonemap_white = 4.
	env.tonemap_exposure = .88
	if RenderingServer.get_current_rendering_method()=="forward_plus":
		env.ssao_enabled = true
		env.ssao_radius = 3.2
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.fog_enabled = true
	env.fog_light_color = Color("7d858b")
	env.fog_density = .00086
	game.camera.environment = env
	var sun = DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees = Vector3(-48,33,0)
	sun.light_energy = 1.12
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 185
	var floor_mesh = PlaneMesh.new()
	floor_mesh.size = Vector2(190,190)
	var grid = ShaderMaterial.new()
	grid.shader = preload("res://workshop/tunnel_floor.gdshader")
	floor_mesh.material = grid
	place(floor_mesh)
	terrain()
	contact_markers(s)
	for smoke in [false,true]:
		var mat = ShaderMaterial.new()
		mat.shader = FLOW
		mat.set_shader_parameter("smoke",smoke)
		mat.set_shader_parameter("half_width",s.width/(2.*Car.SCALE))
		mat.render_priority = 2 if smoke else 1
		var m = place(ribbons(smoke))
		m.material_override = mat
		m.custom_aabb = AABB(Vector3(-10,-1,-4),Vector3(20,7,8))
		streams.append(m)
	configure(s)

func finish(game):
	game.orbit = previous_orbit
	game.orbit_pitch = previous_pitch
	game.camera.environment = game.workshop.environment
	game.workshop.show()
	hide()
	queue_free()

func place(mesh):
	var item = MeshInstance3D.new()
	item.mesh = mesh
	item.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(item)
	return item

func contact_markers(s):
	# Aufstandspunkte und Pfeile neben den vier Rädern bleiben beim Drehen am Modell.
	var disc = CylinderMesh.new()
	disc.top_radius = .31
	disc.bottom_radius = .31
	disc.height = .006
	var tip = CylinderMesh.new()
	tip.top_radius = .075
	tip.bottom_radius = 0.
	tip.height = .13
	var shaft = CylinderMesh.new()
	shaft.top_radius = .023
	shaft.bottom_radius = .023
	shaft.height = 1.
	for i in 4:
		var side = -1 if i%2==0 else 1
		var point = Vector3(s.cgToFront if i<2 else -s.cgToRear,.009,side*(s.trackFront if i<2 else s.trackRear)*.5)
		var ink = StandardMaterial3D.new()
		ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var pad = place(disc)
		pad.position = point
		var arrow = place(tip)
		var stem = place(shaft)
		arrow.position = point+Vector3(0.,.16,side*.37)
		stem.position = arrow.position
		for part in [pad,arrow,stem]: part.material_override = ink
		markers.append([pad,arrow,stem,ink])

func show_loads():
	for i in 4:
		var f = forces[i>>1]*.5
		var mark = markers[i]
		var height = .09+.68*absf(f)/(1000.+absf(f))
		mark[3].albedo_color = Color("38e7ff") if f>=0. else GOLD
		for j in 3: mark[j].visible = absf(f)>.05
		mark[1].rotation.z = 0. if f>=0. else PI
		mark[1].position.y = .12 if f>=0. else .12+height
		mark[2].position.y = .185+height*.5 if f>=0. else .055+height*.5
		mark[2].scale.y = height
		mark[0].scale = Vector3.ONE*(.53+height)

func terrain():
	# Graue, facettierte Höhenzüge rund um die Messplatte.
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var noise = FastNoiseLite.new()
	noise.seed = 380
	noise.frequency = .054
	var prev = []
	for ring in 17:
		var row = []
		for i in 97:
			var a = TAU*i/96.
			var p = Vector3(cos(a),0,sin(a))*(12.+ring*4.)
			p.y = -.22+smoothstep(0.,6.,ring)*(4.5+9.*noise.get_noise_2d(p.x,p.z)+ring*.11)
			row.append(p)
			if ring>0 and i>0:
				for v in [prev[i-1],row[i-1],p,p,prev[i],prev[i-1]]: st.add_vertex(v)
		prev = row
	st.generate_normals()
	var terrain_mesh = place(st.commit())
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color("616467")
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	terrain_mesh.material_override = mat

func ribbons(smoke):
	# Ein gemeinsamer Drawcall pro Darstellung. Der Shader verformt nur die Stützpunkte.
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seeds = []
	for z in ([-.35,.27] if smoke else [-.58,0.,.58]):
		for y in ([.16,.83] if smoke else [.12,.42,.78,1.23,1.78,2.42]):
			seeds.append(Vector3(0.,y,z))
	for sign_z in [-1,1]:
		for y in ([.31] if smoke else [.18,.47,.77]):
			for z in ([.61] if smoke else [.56,.97,1.42]):
				seeds.append(Vector3(1.,y,sign_z*z))
		seeds.append(Vector3(2.,.06,sign_z*.38))
	for j in seeds.size():
		var p = seeds[j]
		for i in 161:
			for k in 2:
				st.set_uv(Vector2(i/160.,k))
				st.set_uv2(Vector2(j,p.x))
				st.add_vertex(Vector3(8.5-17.*i/160.,p.y,p.z))
			if i:
				var idx = 2*(j*161+i)
				for offset in [-2,-1,0,0,-1,1]: st.add_index(idx+offset)
	return st.commit()

func configure(s):
	aero = Aero.new(s)
	var hull = HULL[s.id]
	hull.z += s.get("rideHeight",0.)
	hull.w += s.get("rideHeight",0.)
	for m in streams:
		m.material_override.set_shader_parameter("envelope",hull)
		m.material_override.set_shader_parameter("trim",Vector3(aero.wing_angle,aero.splitter,aero.diffuser_angle))
	refresh()

func refresh():
	forces = aero.loads(speed/3.6)
	show_loads()
	for i in 2:
		streams[i].visible = speed>0 and mode!=2-i
		streams[i].material_override.set_shader_parameter("wind",sqrt(speed/400.))
	if not is_instance_valid(gauge): return
	gauge.loads = Vector2(forces.x,forces.y)*.5
	gauge.queue_redraw()
	var total = forces.x+forces.y
	var balance = ("%.1f %% vorn"%(100.*forces.x/total)) if total>1. else "—"
	forces_label.text = ("Abtrieb    %.0f N     /     %s\nWiderstand    %.0f N     ·     %.1f kW\nCdA    %.3f m²     /     Staudruck    %.0f Pa" % [
		total,balance,forces.z,forces.z*speed/3600.,aero.drag_area,Aero.HALF_RHO*pow(speed/3.6,2)]).replace(".",",")

func frame(game,dt):
	var pitch = game.orbit_pitch
	var angle = game.orbit
	var eye = Vector3(cos(angle)*cos(pitch),sin(pitch),sin(angle)*cos(pitch))
	var target = position+Vector3.UP*.89*Car.SCALE
	var across = Vector3(-sin(angle),0,cos(angle))
	var center = target+across*1.84*Car.SCALE
	game.camera.position = center+eye*7.4*Car.SCALE
	game.camera.look_at(center)
	game.camera.fov = 43
	if speed==0: return
	distance += speed/3.6*dt*.103
	for m in streams: m.material_override.set_shader_parameter("travel",distance)
