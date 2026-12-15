extends RefCounted
## Nur in der Werkstatt wird die originale Außenhaut in zwei komplementäre Flächen geteilt.
const HOOD = preload("res://workshop/hood.gdshader")
const Bay = preload("res://workshop/engine_bay.gd")
const S = 10.5
# Scharnier, Vorderkante, halbe Breite, Unterkante und Scharnierhöhe in Metern.
const LIMITS = {"groupB":[.73,1.77,.57,.60,.90],"compact":[.91,1.47,.50,.795,.97],
	"wrc":[.99,1.93,.56,.88,1.04],"wrc27":[.86,1.69,.55,.735,1.01],
	"futuro":[.85,1.735,.428,.52,.89]}
var hinge: Node3D
var assembly: Node3D
var motor
var original = []
var signature = Vector3i.ZERO
var angle = 0.0
var opening = false
var focus = 0.0
var wheel = 0.0
var removed: Node3D
var strut: Node3D
var detail = 0.
var rear = 0.
var rear_selected = false

func open(game,s):
	opening = true
	var bounds = LIMITS[s.id]
	var body = game.body
	if not hinge:
		hinge = Node3D.new()
		body.add_child(hinge)
		hinge.position = Vector3(bounds[0],bounds[4],0)*S
		var mask = Vector4(bounds[0],bounds[1],bounds[2],bounds[3])
		for n in body.find_children("*","MeshInstance3D",true,false):
			var t = body.global_transform.affine_inverse()*n.global_transform
			var box = t*n.get_aabb()
			if box.end.x<bounds[0]*S or box.end.y<bounds[3]*S or box.position.x>bounds[1]*S: continue
			var panel
			for i in n.mesh.get_surface_count():
				var source = n.get_active_material(i)
				if not source is ShaderMaterial or source.shader==game.bodywork.GLASS: continue
				if not panel:
					panel = MeshInstance3D.new()
					panel.mesh = n.mesh
					hinge.add_child(panel)
					panel.transform = hinge.transform.affine_inverse()*t
				original.append([n,i,source])
				for movable in [false,true]:
					var mat = ShaderMaterial.new()
					mat.shader = HOOD
					if source.shader==game.bodywork.FUTURO:
						mat.shader = source.shader
						for key in ["relief","finish_map"]:
							mat.set_shader_parameter(key,source.get_shader_parameter(key))
					for key in ["mesh_to_body","body_to_mesh","paint","livery","roughness","specular","metal","coat","coat_roughness","cutout","single_decal","glow","silt"]:
						var value = source.get_shader_parameter(key)
						if value!=null: mat.set_shader_parameter(key,value)
					mat.set_shader_parameter("bonnet",mask)
					mat.set_shader_parameter("moving_panel",movable)
					(panel if movable else n).set_surface_override_material(i,mat)
		# Versteifungsblech mit umlaufender Bördelkante unter der Haube.
		var lining = Bay.new()
		lining.palette()
		var length = bounds[1]-bounds[0]
		var width = bounds[2]*1.92
		lining.box(Vector3(length*.5,-.05,0),Vector3(length*.96,.018,width),"lead")
		for side in [-1,1]:
			lining.box(Vector3(length*.5,-.065,side*width*.44),Vector3(length*.94,.028,.03),"darksteel")
			lining.box(Vector3(length*.5,-.068,0),Vector3(length*1.05,.021,.039),"darksteel",Vector3(0,side*.54,0))
			lining.box(Vector3(length*(.5+side*.44),-.065,0),Vector3(.028,.028,width*.9),"darksteel")
		hinge.add_child(lining.bay)
		lining.bay.scale = Vector3.ONE*S
		var lip = .60 if s.id=="futuro" else maxf(bounds[3],.74)+.025
		lining.bay.rotation.z = atan((lip-bounds[4])/length)
		assembly = Node3D.new()
		body.add_child(assembly)
		assembly.position = Vector3((bounds[0]+bounds[1])*.5,bounds[4]-.49,0)*S
		assembly.rotation.y = PI*.5
		assembly.scale = Vector3(bounds[2]/.81,.80,(bounds[1]-bounds[0])/1.31)*S
		if s.id=="futuro":
			assembly.position.y = .307*S
			assembly.scale.y = .728*S
		var light = OmniLight3D.new()
		light.position = Vector3(.04,.96,.35)
		light.light_energy = 1.4
		light.omni_range = 1.65*S
		light.light_color = Color("fff3db")
		assembly.add_child(light)
	var kind = int(s.get("charger",0))
	if not kind: kind=2 if s.turbo else 1
	var key = Vector3i(s.cylinders,kind,int(preload("res://workshop/power_unit.gd").is_nebula(s)))
	if signature!=key:
		if motor: motor.free()
		var kit = preload("res://workshop/nebula_bay.gd").new() if key.z else Bay.new()
		motor = kit.assemble(key.x,key.y)
		assembly.add_child(motor)
		signature = key

func release():
	mount_wheel()
	close_hood()

func close_hood():
	for record in original: record[0].set_surface_override_material(record[1],record[2])
	original.clear()
	if is_instance_valid(hinge): hinge.free()
	if is_instance_valid(assembly): assembly.free()
	hinge = null
	assembly = null
	motor = null
	signature = Vector3i.ZERO
	opening = false
	angle = 0.

func frame(dt, category):
	var rate = 1-exp(-5.6*dt)
	rear = lerpf(rear,1. if rear_selected else 0.,rate)
	detail = lerpf(detail,1. if strut else 0.,rate)
	focus = lerpf(focus,1. if opening else 0.,rate)
	wheel = lerpf(wheel,1. if category in ["Räder und Reifen","Dämpfer und Höhe","Fahrwerk","Achsgeometrie"] else 0.,rate)
	if hinge:
		angle = move_toward(angle,1. if opening else 0.,dt*1.35)
		hinge.rotation.z = smoothstep(0,1,angle)*1.24
		if not opening and angle==0: close_hood()

func select_axle(game, key):
	if key.ends_with("Rear") or key=="rearSteer": rear_selected = true
	elif key.ends_with("Front") or key in ["rideHeight","dampingRatio"]: rear_selected = false
	if not strut: return
	var index = 3 if rear_selected else 1
	if removed==game.wheels[index]: return
	removed.show()
	removed = game.wheels[index]
	removed.hide()
	strut.reparent(game.pivots[index],false)

func mount_wheel():
	rear_selected = false
	if is_instance_valid(removed): removed.show()
	if is_instance_valid(strut): strut.free()
	removed = null
	strut = null

func suspension(game,s,category):
	if category not in ["Dämpfer und Höhe","Fahrwerk"]:
		mount_wheel()
		return
	if not strut:
		removed = game.wheels[1]
		removed.hide()
		var kit = Bay.new()
		kit.palette()
		kit.finish("spring","ffac10",.42,.25)
		strut = kit.bay
		game.pivots[1].add_child(strut)
		strut.position.z = .245*S
		strut.scale = Vector3.ONE*S
		# Bremsscheibe mit Nabe, Stehbolzen und Sattel.
		for disk in [[.155,.024,.0,"zinc"],[.148,.003,.012,"steel"],[.088,.025,.02,"darksteel"],[.050,.036,.03,"zinc"],[.031,.02,.05,"shadow"]]:
			kit.round_part(Vector3(0,0,disk[2]),disk[0],disk[1],disk[3]).rotation.x=PI/2
		for i in 5:
			var a = TAU*i/5
			kit.round_part(Vector3(.064*cos(a),.064*sin(a),.044),.009,.034,"zinc",8).rotation.x=PI/2
		kit.box(Vector3(-.126,0,.018),Vector3(.069,.15,.075),"red")
		kit.box(Vector3(-.126,0,.053),Vector3(.045,.126,.015),"darksteel")
		kit.box(Vector3(0,0,-.093),Vector3(.06,.085,.20),"darksteel")
		kit.round_part(Vector3(0,.121,-.055),.032,.22,"spring")
		kit.round_part(Vector3(0,.3,-.055),.016,.26,"aluminium")
		for i in 4: kit.round_part(Vector3(0,.152+.011*i,-.055),.034,.006,"darksteel")
		var coil = Bay.new()
		coil.paint = kit.paint
		coil.bay.name = "Feder"
		strut.add_child(coil.bay)
		coil.bay.position = Vector3(0,.195,-.055)
		var points = []
		for i in 145:
			var a = i*TAU/24
			points.append(Vector3(.065*cos(a),i*.23/144,.065*sin(a)))
		coil.hose(points,.009,"spring")
		for y in [0,.23]:
			coil.round_part(Vector3.UP*y,.079,.014,"darksteel")
			coil.round_part(Vector3.UP*(y+.012),.075,.008,"zinc")
		coil.round_part(Vector3.UP*.248,.055,.022,"rubber")
		coil.round_part(Vector3.UP*.265,.024,.015,"red",8)
	strut.get_node("Feder").scale.y = 1.+s.get("rideHeight",0.)/.23
