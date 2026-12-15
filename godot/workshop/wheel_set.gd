extends RefCounted
## Lokale Z-Achse ist die Radachse. Ein gemeinsames Netz für alle vier Räder.
const COLORS = ["c3c6c6","efece2","b17a43","505863","cfd3d8"]
var surfaces = {}
var shapes = {}

static func fit(model,s):
	model.find_child("Body").position.y = s.get("rideHeight",0.)*10.5
	var rim = int(s.get("rim",0))
	var inch = int(s.get("rimInch",0))
	var tire = int(s.get("compound",0))
	var signature = Vector3i(rim,inch,tire)
	if model.get_meta("wheel_set",Vector3i.ZERO)==signature: return
	model.set_meta("wheel_set",signature)
	var mesh
	if signature!=Vector3i.ZERO: mesh = new().make(rim,inch,tire,s.tireRadius)
	for i in 4:
		var wheel = model.find_child("Wheel%d"%i)
		var prev = wheel.get_node_or_null("Radsatz")
		if prev: prev.free()
		for part in wheel.get_children(): part.visible = rim==0 and inch==0
		if mesh:
			var part = MeshInstance3D.new()
			part.name = "Radsatz"
			part.mesh = mesh
			part.scale = Vector3.ONE*10.5
			if i%2==0: part.rotation.y = PI
			wheel.add_child(part)

func put(shape, color, pos, size, angles=Vector3.ZERO):
	if not surfaces.has(color):
		var tool = SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		surfaces[color] = tool
	surfaces[color].append_from(shapes[shape],0,Transform3D(Basis.from_euler(angles).scaled_local(size),pos))

func disc(color,r,width,z):
	put("disc",color,Vector3(0,0,z),Vector3(r,width,r),Vector3(PI/2,0,0))

func make(rim,inch,tire,radius):
	var drum = CylinderMesh.new()
	drum.top_radius = 1
	drum.bottom_radius = 1
	drum.height = 1
	drum.radial_segments = 48
	drum.rings = 1
	var ring = TorusMesh.new()
	ring.inner_radius = .945
	ring.outer_radius = 1
	ring.rings = 48
	ring.ring_segments = 8
	shapes = {"disc":drum,"block":BoxMesh.new(),"ring":ring}
	var width = .20 if tire!=4 else .18
	var r = .0127*(14+inch if inch else 16)
	if rim!=0 or inch!=0:
		disc("191b1d",radius-.011,width,0)
		disc("26282a",radius-.022,width+.017,0)
		disc("121316",r,.01,width*.5+.011)
		disc("686769",r*.78,.007,width*.5+.019)
		disc("343639",r*.48,.006,width*.5+.024)
		for edge in [r,r*.90,radius-.026]:
			put("ring",COLORS[rim] if edge==r else "303236",Vector3(0,0,width*.5+.024 if edge<=r else width*.5+.008),Vector3.ONE*edge,Vector3(PI/2,0,0))
		var count = [8,12,6,5,10][rim]
		for i in count:
			var angle = TAU*i/count
			var axis = Vector3(cos(angle),sin(angle),0)
			for offset in ([-.115,.115] if rim in [3,4] else [0.]):
				var ray = angle+offset
				var center = axis*r*.23+Vector3(cos(ray),sin(ray),0)*r*.38
				put("block",COLORS[rim],center+Vector3.BACK*(width*.5+.034),Vector3(r*.77,.018 if rim in [3,4] else .036,.016),Vector3(0,.09,ray))
		disc(COLORS[rim],r*.30,.024,width*.5+.037)
		disc("222427",r*.14,.028,width*.5+.041)
		for i in 5:
			var a = TAU*i/5
			put("disc","aaa9a5",Vector3(cos(a)*r*.22,sin(a)*r*.22,width*.5+.052),Vector3(.008,.015,.008),Vector3(PI/2,0,0))
	# Bei Serienfelgen bleibt die originale Seitenwand samt Radstern sichtbar.
	var rows = [3,4,3,4,5,3][tire]
	var blocks = [40,34,52,42,46,26][tire]
	for i in blocks:
		for j in rows:
			var a = TAU*(i+.35*(j%2))/blocks
			var tread = Vector3(cos(a),sin(a),0)
			var pos = tread*(radius-.002)+Vector3.BACK*width*((j+.5)/rows-.5)
			var angle = signf(pos.z)*[.08,.24,0.,.45,.30,.48][tire]
			put("block","202124",pos,Vector3(.017,TAU*radius/blocks*(.96 if tire==2 else .72),width/rows*.94),Vector3(angle,0,a))
			if tire==4 and j in [0,rows-1]:
				put("block","aaa9a5",pos+tread*.009,Vector3(.004,.006,.006),Vector3(0,0,a))
	var result = ArrayMesh.new()
	for color in surfaces:
		var m = StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.metallic = .0 if color in ["191b1d","26282a","202124"] else .54
		m.roughness = .83 if m.metallic==0 else .30
		surfaces[color].set_material(m)
		surfaces[color].commit(result)
	return result
