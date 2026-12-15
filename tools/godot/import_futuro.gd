extends SceneTree
## Einmaliger Import des Meshy-Modells. Die Vorlage ist ein einziges geschlossenes Netz.
const S = 10.5
const SPEC = preload("res://assets/vehicles.json").data.futuro
const SEGMENTS = 32
const ARCH = .391
const CUT_DEPTH = .49
var car = Node3D.new()
var body = Node3D.new()
var parts = {}
var skins = {}
var axes = [SPEC.cgToFront,-SPEC.cgToRear]

func _initialize():
	var gltf = GLTFDocument.new()
	var state = GLTFState.new()
	state.handle_binary_image = GLTFState.HANDLE_BINARY_EMBED_AS_UNCOMPRESSED
	var err = gltf.append_from_file(ProjectSettings.globalize_path("res://../models/futuro.glb"),state)
	if err!=OK:
		push_error(error_string(err))
		car.free()
		body.free()
		quit(1)
		return
	var model = gltf.generate_scene(state)
	var source = model.find_children("*","MeshInstance3D",true,false)[0]
	car.name = "Futuro"
	attach(body,car,"Body")
	var mat = source.get_active_material(0)
	mat.albedo_texture = pack_map(mat.albedo_texture)
	mat.normal_texture = pack_map(mat.normal_texture)
	mat.roughness_texture = pack_map(mat.roughness_texture)
	mat.metallic_texture = mat.roughness_texture
	mat.cull_mode = BaseMaterial3D.CULL_BACK
	mat.clearcoat_enabled = true
	mat.clearcoat = .38
	mat.clearcoat_roughness = .24
	for key in ["futuro_shell","futuro_front","futuro_rear"]:
		var surface = mat.duplicate()
		surface.resource_name = key
		skins[key] = surface
	var glass = material("090e19")
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color = Color(.033,.048,.083,.69)
	glass.roughness = .065
	glass.metallic_specular = .98
	glass.set_meta("smoked",true)
	separate(source.mesh.surface_get_arrays(0))
	model.free()
	var panes = parts["090e19"]
	parts.erase("090e19")
	flush(body,"Außenhaut")
	parts["090e19"] = panes
	flush(body,"Rauchglas")
	for axle in axes:
		for side in [-1,1]: liner(axle,side)
	flush(body,"Radhäuser")
	cabin()
	wheels()
	var packed = PackedScene.new()
	err = packed.pack(car)
	if err==OK: err = ResourceSaver.save(packed,"res://assets/futuro.scn",ResourceSaver.FLAG_COMPRESS)
	car.free()
	if err!=OK: push_error(error_string(err))
	quit(0 if err==OK else 1)

func pack_map(source):
	var image = source.get_image()
	if image.get_width()>2048: image.resize(2048,2048,Image.INTERPOLATE_LANCZOS)
	image.generate_mipmaps()
	var tex = PortableCompressedTexture2D.new()
	tex.keep_compressed_buffer = true
	tex.create_from_image(image,PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY,false,.96)
	return tex

func attach(node,parent,label):
	node.name = label
	parent.add_child(node)
	node.owner = car
	return node

func material(key):
	if not skins.has(key):
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(key)
		m.roughness = .78
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		if key in ["ff4daf","54eaff"]:
			m.emission_enabled = true
			m.emission_energy_multiplier = 1.5
			m.emission = m.albedo_color
		skins[key] = m
	return skins[key]

func surface(key):
	if not parts.has(key):
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(material(key))
		parts[key] = st
	return parts[key]

func mesh_from(groups):
	var mesh = ArrayMesh.new()
	for st in groups.values():
		st.index()
		st.commit(mesh)
	return mesh

func flush(parent,label):
	var node = attach(MeshInstance3D.new(),parent,label)
	node.mesh = mesh_from(parts)
	parts = {}
	return node

# Attribute der Schnittpunkte interpolieren. So bleiben UV-Nähte und Normalenkarte erhalten.
func clip(poly,n,d,outside):
	var inside = []
	var a = poly.back()
	var sa = a[0].dot(n)-d
	for b in poly:
		var sb = b[0].dot(n)-d
		if (sa>0)!=(sb>0):
			var t = sa/(sa-sb)
			var v = [a[0].lerp(b[0],t),a[1].lerp(b[1],t).normalized(),a[2].lerp(b[2],t),a[3].lerp(b[3],t).normalized(),a[4]]
			inside.append(v)
			outside.append(v)
		(outside if sb>0 else inside).append(b)
		sa = sb
		a = b
	return inside

func emit(poly,key):
	if poly.size()<3: return
	if key=="futuro_shell" and poly.any(func(v):return v[0].y>.85):
		glazing(poly,0)
	else: write_polygon(poly,key)

# Trapezförmige Scheiben entlang der A-Säulen. Die Schnittkanten sind für
# Rahmen und Glas identisch, die Außenhaut liegt also nicht hinter der Scheibe.
const PANES = [
	[Plane(-1,0,0,-.013),Plane(1,0,0,.682),Plane(0,-1,0,-.855),
		Plane(-.214,0,1,.474),Plane(-.214,0,-1,.474)],
	[Plane(0,0,-1,-.531),Plane(0,-1,0,-.899),Plane(0,1,0,1.173),
		Plane(-1,.35,0,.84),Plane(1,2.1,0,2.39)],
	[Plane(0,0,1,-.531),Plane(0,-1,0,-.899),Plane(0,1,0,1.173),
		Plane(-1,.35,0,.84),Plane(1,2.1,0,2.39)]]

func glazing(poly,index):
	if poly.size()<3: return
	if index==PANES.size():
		write_polygon(poly,"futuro_shell")
		return
	for plane in PANES[index]:
		var outside = []
		poly = clip(poly,plane.normal,plane.d,outside)
		glazing(outside,index+1)
		if poly.size()<3: return
	var pane = []
	for v in poly:
		var p = v[0]
		var normal = Vector3(.45,1.,p.z*.27) if index==0 else Vector3(.025,.52,signf(p.z))
		pane.append([p,normal.normalized(),v[2],v[3],v[4]])
	write_polygon(pane,"090e19")

func write_polygon(poly,key):
	if poly.size()<3: return
	var st = surface(key)
	for i in range(1,poly.size()-1):
		for v in [poly[0],poly[i],poly[i+1]]:
			st.set_normal(v[1])
			st.set_uv(v[2])
			st.set_tangent(Plane(v[3],v[4]))
			st.add_vertex(v[0]*S)

# Die Vorlage enthält großflächige Wellen im Blech. Gemeinsame Stützflächen
# für beide Seiten verwenden, auch über getrennte UV-Inseln hinweg.
func fair_panel(p,n):
	var x = p.x
	var z = absf(p.z)
	var side = signf(p.z)
	var y = p.y
	var axle = axes[0] if x>-.12 else axes[1]
	var gap = absf(x-axle)
	var flare = 1.-smoothstep(.24,.69,gap)
	var taper = maxf(0.,absf(x+.12)-1.51)
	var crown = y-.657
	var width = .832+.024*(x+.12)+.016*flare-.16*crown*crown
	if x<-.575: width = lerpf(width,.826+.073*flare,smoothstep(.575,1.,-x))
	width -= taper*(.165 if x>0 else .19)
	var weight = smoothstep(.713,.799,z)*smoothstep(.396,.53,y)*(1.-smoothstep(.742,.858,y))
	weight *= 1.-smoothstep(1.73,2.,absf(x+.12))
	if weight>0.:
		p.z = side*lerpf(z,width,weight)
		var slope = .024 if x>-.575 else 0.
		if gap>.24 and gap<.69:
			var u = (gap-.24)/.45
			slope -= signf(x-axle)*(.073 if x<-.575 else .016)*6.*u*(1.-u)/.45
		if taper>0.: slope -= signf(x)*.17
		var normal = Vector3(-slope,.32*crown,side).normalized()
		n = n.lerp(normal,weight*smoothstep(.45,.88,absf(n.z))).normalized()
	# Gewölbte Keilhaube mit fließendem Übergang zur Nase.
	var t = x-.806
	var hood = .893-.187*t-.098*t*t-.053*z*z
	var bonnet = smoothstep(.762,.89,x)*(1.-smoothstep(1.69,1.92,x))*(1.-smoothstep(.645,.823,z))
	bonnet *= 1.-smoothstep(.025,.079,absf(y-hood))
	if bonnet>0.:
		p.y = lerpf(y,hood,bonnet)
		n = n.lerp(Vector3(.187+.196*t,1.,.106*p.z).normalized(),bonnet*smoothstep(.28,.8,n.y)).normalized()
	var roof = smoothstep(1.2,1.26,y)*(1.-smoothstep(.442,.573,z))
	if roof>0.:
		p.y = lerpf(y,1.30-.065*(x+.665)*(x+.665)-.068*z*z,roof)
		n = n.lerp(Vector3(.13*(x+.665),1.,.136*p.z).normalized(),roof*smoothstep(.3,.88,n.y)).normalized()
	return [p,n]

func separate(a):
	var vertices = []
	var tangents = a[Mesh.ARRAY_TANGENT]
	for i in a[Mesh.ARRAY_VERTEX].size():
		var p = a[Mesh.ARRAY_VERTEX][i]
		var xyz = Vector3(-p.x*2.24-.12,(p.y+.29681)*2.22,-p.z*2.22)
		var n = a[Mesh.ARRAY_NORMAL][i]
		var t = Vector3(-tangents[4*i],tangents[4*i+1],-tangents[4*i+2])
		var panel = fair_panel(xyz,Vector3(-n.x,n.y,-n.z))
		vertices.append([panel[0],panel[1],a[Mesh.ARRAY_TEX_UV][i],t,tangents[4*i+3]])
	var ids = a[Mesh.ARRAY_INDEX]
	for i in range(0,ids.size(),3):
		var poly = [vertices[ids[i]],vertices[ids[i+1]],vertices[ids[i+2]]]
		var center = (poly[0][0]+poly[1][0]+poly[2][0])/3.
		var key = "futuro_front" if center.x>1.47 else ("futuro_rear" if center.x< -1.72 else "futuro_shell")
		var axle = axes[0] if center.x>-.12 else axes[1]
		var side = signf(center.z)
		var box = AABB(poly[0][0],Vector3.ZERO).expand(poly[1][0]).expand(poly[2][0])
		if box.position.y>.77 or box.end.x<axle-ARCH or box.position.x>axle+ARCH or maxf(box.end.z,-box.position.z)<CUT_DEPTH:
			emit(poly,key)
			continue
		var outside = []
		poly = clip(poly,Vector3.FORWARD*side,-CUT_DEPTH,outside)
		emit(outside,key)
		# Ein nach unten offener Halbkreis schafft Federweg und trennt den Reifen ab.
		for j in SEGMENTS+1:
			if poly.size()<3: break
			var angle = PI*j/SEGMENTS
			var n = Vector3(cos(angle),sin(angle),0)
			outside = []
			poly = clip(poly,n,ARCH+n.dot(Vector3(axle,.374,0)),outside)
			emit(outside,key)

func quad(key,a,b,c,d):
	var st = surface(key)
	var normal = (c-a).cross(b-a).normalized()
	for v in [a,b,c,a,c,d]:
		st.set_normal(normal)
		st.add_vertex(v*S)

func liner(x,side):
	var hub = Vector3(x,.374,CUT_DEPTH*side)
	var last = Vector3(ARCH,-.243,0)
	var last_edge = arch_edge(hub,last,side)
	for j in SEGMENTS+2:
		var angle = PI*j/SEGMENTS
		var next = Vector3(cos(angle),sin(angle),0)*ARCH if j<=SEGMENTS else Vector3(-ARCH,-.243,0)
		var edge = arch_edge(hub,next,side)
		quad("13141b",hub+last,hub+next,edge[0],last_edge[0])
		for i in 2:
			quad("24242c",last_edge[i],edge[i],edge[i+1],last_edge[i+1])
		if j>0 and j<=SEGMENTS: quad("101116",hub+last,hub+next,hub,hub)
		last = next
		last_edge = edge
	var base = hub-Vector3.UP*.25
	quad("101116",base-Vector3.RIGHT*ARCH,base+Vector3.RIGHT*ARCH,hub+Vector3.RIGHT*ARCH,hub-Vector3.RIGHT*ARCH)

# Die gebördelte Radlaufkante reicht vom Innenkotflügel bis ins Außenblech.
func arch_edge(hub,point,side):
	var p = hub+point
	var radial = Vector3(point.x,maxf(point.y,0.),0).normalized()
	p.z = side*(.903-.054*smoothstep(1.37,1.76,absf(p.x+.12)))
	var rim = p+radial*.019
	return [p-radial*.005,rim,rim+radial*.014-Vector3.BACK*side*.108]

# Jedes Rad teilt sich denselben Rotationskörper. Alle Radien beziehen sich
# auf die Nulllinie des Radträgers, einschließlich Leuchtring und Nabendeckel.
func lathe(key,profile):
	for i in 96:
		var a = Vector3(cos(TAU*i/96),sin(TAU*i/96),0)
		var b = Vector3(cos(TAU*(i+1)/96),sin(TAU*(i+1)/96),0)
		for j in profile.size()-1:
			var u = profile[j]
			var v = profile[j+1]
			quad(key,b*u.x+Vector3.BACK*u.y,a*u.x+Vector3.BACK*u.y,a*v.x+Vector3.BACK*v.y,b*v.x+Vector3.BACK*v.y)

func polar(angle,r,z):
	return Vector3(cos(angle)*r,sin(angle)*r,z)

func wheels():
	var r = SPEC.tireRadius
	var profile = [Vector2(0,-.116),Vector2(.287,-.116),Vector2(.326,-.122),Vector2(r,-.103)]
	for z in [-.065,-.028,.028,.065]:
		profile.append_array([Vector2(r,z-.005),Vector2(r-.007,z),Vector2(r,z+.005)])
	profile.append_array([Vector2(r,.103),Vector2(.333,.12),Vector2(.311,.132),Vector2(.28,.13),Vector2(.262,.119)])
	lathe("19191e",profile)
	lathe("28282d",[Vector2(.322,.126),Vector2(.318,.132),Vector2(.311,.133)])
	lathe("101016",[Vector2(.266,.118),Vector2(.250,.089),Vector2(0,.089)])
	var metal = material("949499")
	metal.metallic = .76
	metal.roughness = .29
	lathe("949499",[Vector2(.27,.123),Vector2(.267,.137),Vector2(.245,.137),Vector2(.229,.125),Vector2(.221,.091)])
	lathe("ff4daf",[Vector2(.263,.138),Vector2(.255,.138)])
	lathe("949499",[Vector2(.147,.095),Vector2(.14,.125),Vector2(.127,.133),Vector2(.067,.133)])
	lathe("1c1b22",[Vector2(.076,.124),Vector2(.07,.145),Vector2(.064,.151),Vector2(0,.151)])
	for i in 36:
		var a = TAU*i/36
		var tip = polar(a,.14,.123)
		var rim = polar(a+.074,.23,.124)
		var tail = polar(a+.18,.23,.106)
		var base = polar(a+.097,.14,.104)
		quad("949499",tip,base,tail,rim)
		quad("3d3c46",tip,rim,rim-Vector3.BACK*.029,tip-Vector3.BACK*.028)
	for i in 3:
		var a = TAU*i/3
		var b = TAU*(i+1)/3
		quad("ff4daf",polar(a,.045,.152),polar(b,.045,.152),polar(b,.029,.152),polar(a,.029,.152))
	var mesh = mesh_from(parts)
	for i in 4:
		var pivot = attach(Node3D.new(),car,"Pivot%d"%i)
		var side = -1 if i%2==0 else 1
		pivot.position = Vector3(axes[0 if i<2 else 1],r,side*SPEC.trackFront*.5)*S
		var wheel = attach(Node3D.new(),pivot,"Wheel%d"%i)
		var tire = attach(MeshInstance3D.new(),wheel,"Serienrad")
		tire.mesh = mesh
		if side<0: tire.rotation.y = PI

func shape(key,mesh,center,angles=Vector3.ZERO):
	surface(key).append_from(mesh,0,Transform3D(Basis.from_euler(angles),center).scaled(Vector3.ONE*S))

func box(key,center,size,angles=Vector3.ZERO):
	var mesh = BoxMesh.new()
	mesh.size = size
	shape(key,mesh,center,angles)

func bar(key,a,b,radius):
	var mesh = CylinderMesh.new()
	mesh.radial_segments = 12
	mesh.rings = 1
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = a.distance_to(b)
	shape(key,mesh,(a+b)*.5,Quaternion(Vector3.UP,(b-a).normalized()).get_euler())

func cabin():
	# Aufgesetztes Kombiinstrument, Mittelkonsole und eingelassene Lüftungsdüsen.
	box("1a1b24",Vector3(.456,.68,0),Vector3(.48,.25,1.4))
	box("292935",Vector3(.487,.8,0),Vector3(.515,.046,1.4),Vector3(0,0,.026))
	box("ff4daf",Vector3(.211,.765,0),Vector3(.008,.006,1.37))
	box("0b0e17",Vector3(.413,.854,-.345),Vector3(.136,.117,.391))
	box("393a4c",Vector3(.409,.911,-.345),Vector3(.161,.008,.409))
	for i in 12:
		box("373747",Vector3(.204,.698,-.493+.027*i),Vector3(.023,.084,.013))
	box("13141d",Vector3(.182,.638,.035),Vector3(.095,.29,.238),Vector3(0,0,-.23))
	box("080a11",Vector3(.13,.681,.035),Vector3(.016,.117,.20))
	for i in 8:
		box("414452",Vector3(.197,.687+.008*i,.39),Vector3(.036,.004,.306))
		box("54eaff" if i<5 else "ff4daf",Vector3(.111,.676,-.04+.022*i),Vector3(.007,.017,.017))
	for i in 3:
		bar("424454",Vector3(.078,.574,-.038+i*.073),Vector3(.16,.574,-.038+i*.073),.024)
		box("54eaff",Vector3(.076,.586,-.038+i*.073),Vector3(.005,.011,.003))
	box("222431",Vector3(-.25,.354,0),Vector3(1.09,.24,.199))
	bar("414452",Vector3(-.081,.466,0),Vector3(-.138,.65,0),.012)
	bar("15151b",Vector3(-.138,.63,0),Vector3(-.155,.688,0),.029)
	box("11131a",Vector3(-.41,.323,0),Vector3(2.4,.03,1.34))
	for side in [-1,1]:
		var top = Vector3(-.052,1.233,side*.524)
		bar("24232d",top,Vector3(.78,.828,side*.694),.045)
		bar("191923",Vector3(.551,.85,side*.716),Vector3(-.42,.85,side*.708),.032)
		bar("191923",Vector3(.551,.85,side*.716),top,.027)
		bar("30303b",top,Vector3(-1.48,1.18,side*.51),.031)
		bar("30303b",Vector3(-.76,1.21,.56*side),Vector3(-.83,.28,.66*side),.034)
		box("242532",Vector3(-.12,.593,.729*side),Vector3(1.34,.425,.052))
		box("ff4daf",Vector3(-.12,.743,.7*side),Vector3(1.24,.005,.005))
		# Zwei Schalensitze mit Seitenwangen, Quernähten und farbigen Gurten.
		var seat = Vector3(-.517,.421,.34*side)
		box("171824",seat,Vector3(.43,.079,.466))
		box("242632",seat+Vector3(-.197,.29,0),Vector3(.078,.614,.405),Vector3(0,0,.143))
		box("151620",seat+Vector3(-.246,.61,0),Vector3(.098,.206,.251))
		for i in 7:
			box("303344",seat+Vector3(-.126-i*.008,.09+i*.055,0),Vector3(.026,.046,.31),Vector3(0,0,.143))
		for sign_z in [-1,1]:
			box("191a28",seat+Vector3(-.114,.226,sign_z*.20),Vector3(.168,.433,.063),Vector3(0,0,.22))
			box("ae1d5e",seat+Vector3(-.111,.288,sign_z*.093),Vector3(.013,.529,.042),Vector3(0,0,.16))
			box("797880",seat+Vector3(-.074,.159,sign_z*.093),Vector3(.019,.052,.045))
		bar("343548",Vector3(-.89,1.144,side*.524),Vector3(-1.403,.375,-side*.537),.024)
	box("181923",Vector3(-.743,1.245,0),Vector3(1.435,.035,1.10))
	flush(body,"Cockpit")
	var display = attach(MeshInstance3D.new(),body,"Kombiinstrument")
	display.mesh = QuadMesh.new()
	display.mesh.size = Vector2(.348,.093)*S
	display.mesh.material = material("080a11")
	display.position = Vector3(.344,.854,-.345)*S
	display.rotation.y = -PI/2
	var column = attach(Node3D.new(),body,"Lenksäule")
	column.position = Vector3(.012,.735,-.345)*S
	column.rotation.z = -.26
	var ring = TorusMesh.new()
	ring.inner_radius = .147
	ring.outer_radius = .183
	ring.rings = 56
	ring.ring_segments = 12
	shape("22212a",ring,Vector3.ZERO,Vector3(0,0,PI/2))
	for angle in [0.,PI,PI*.5]:
		box("414452",Vector3(0,-sin(angle),cos(angle))*.09,Vector3(.021,.036,.14),Vector3(angle,0,0))
	bar("15151b",Vector3(-.037,0,0),Vector3(.22,0,0),.059)
	box("ff4daf",Vector3(0,.165,0),Vector3(.038,.038,.014))
	for i in 3:
		var a = TAU*i/3
		var b = TAU*(i+1)/3
		bar("ff4daf",Vector3(-.039,cos(a)*.03,sin(a)*.03),Vector3(-.039,cos(b)*.03,sin(b)*.03),.0025)
	flush(column,"Steering")
