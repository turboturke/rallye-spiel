extends Node3D
## Gemeinsames Skelett für den Fahrersitz und den Rundgang durch die Werkstatt.
const MODEL = preload("res://assets/racing_driver.scn")
const S = preload("res://scripts/car.gd").SCALE
const STRIDE = 1.49  # Weg eines vollständigen Doppelschritts im Clip „Walking“.
var hip = Vector3(-.425,.528,-.323)
var hub = Vector3(-.018,.77,-.323)
var grip = Vector3(.038,.139,.145)
var avatar = MODEL.instantiate()
var skeleton: Skeleton3D = avatar.get_node("Armature/Skeleton3D")
var player: AnimationPlayer = avatar.get_node("AnimationPlayer")
var skin: MeshInstance3D = avatar.get_node("Armature/Skeleton3D/char1")
var route: Curve3D
var feet = []
var distance = 0.
var steering = 0.
var arms = []
var neck: int
var in_cockpit = false

func _init():
	name = "Rennfahrer"
	add_child(avatar)
	skin.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func bone(part):
	return skeleton.find_bone("mixamorig_"+part)

func rest(id):
	return skeleton.get_bone_global_rest(id)

func orient(id,delta):
	var parent = skeleton.get_bone_parent(id)
	var parent_basis = skeleton.get_bone_global_pose(parent).basis
	var target = Basis(delta)*rest(id).basis
	skeleton.set_bone_pose_rotation(id,(parent_basis.inverse()*target).get_rotation_quaternion())

func aim(id,child,direction):
	var original = rest(child).origin-rest(id).origin
	orient(id,Quaternion(original.normalized(),direction.normalized()))

func sit(vehicle_id):
	if vehicle_id=="futuro":
		hip = Vector3(-.456,.509,-.345)
		hub = Vector3(.012,.735,-.345)
		grip = Vector3(.043,.16,.179)
	# Die Figur schaut nach +Z, der Wagen nach +X. Das Rig arbeitet in Zentimetern.
	scale = Vector3.ONE*S
	rotation.y = PI*.5
	skeleton.reset_bone_poses()
	avatar.position = -rest(bone("Hips")).origin*.01
	position = hip*S
	orient(bone("Spine"),Quaternion(Vector3.RIGHT,-.13))
	neck = bone("Neck")
	orient(neck,Quaternion.IDENTITY)
	for side in [1.,-1.]:
		var prefix = "Left" if side>0. else "Right"
		var thigh = bone(prefix+"UpLeg")
		var shin = bone(prefix+"Leg")
		var foot = bone(prefix+"Foot")
		aim(thigh,shin,Vector3(.06*side,.32,1.))
		aim(shin,foot,Vector3(-.03*side,-.35,.94))
		orient(foot,Quaternion(Vector3.RIGHT,-.63))
		var upper = bone(prefix+"Arm")
		var lower = bone(prefix+"ForeArm")
		var wrist = bone(prefix+"Hand")
		var a = rest(upper).origin.distance_to(rest(lower).origin)
		var b = rest(lower).origin.distance_to(rest(wrist).origin)
		arms.append([side,upper,lower,wrist,a,b])
	steer(0.,0.)

func cockpit(active):
	if in_cockpit==active: return
	in_cockpit = active
	# Kopf unter der Augenposition ausblenden, damit die Handschuhe sichtbar bleiben.
	skeleton.set_bone_pose_scale(neck,Vector3.ONE*(.001 if active else 1.))

func steer(input,dt):
	# Begrenzter Griffbereich am Lenkrad. Der Kopf folgt dem Kurvenausgang.
	var target = .89*tanh(input*6.)
	if dt>0.:
		if absf(steering-target)<.0001: return
		steering = lerpf(steering,target,1.-exp(-13.*dt))
	orient(neck,Quaternion(Vector3.UP,-steering*.26))
	for arm in arms:
		var side = arm[0]
		var angle = .17+side*steering
		var point = hub+grip*Vector3(sin(angle),sin(angle),-side*cos(angle))
		# Der Handballen liegt vor dem Handgelenk. Ellenbogen nach unten und außen führen.
		var wrist = Vector3(hip.z-point.z,point.y-hip.y,point.x-hip.x)+Vector3(side*.01,-.032,-.061)
		var start = skeleton.get_bone_global_pose(arm[1]).origin
		var line = (wrist-avatar.position)*100.-start
		var axis = line.normalized()
		var reach = clampf(line.length(),absf(arm[4]-arm[5])+.01,arm[4]+arm[5]-.01)
		var along = (arm[4]*arm[4]-arm[5]*arm[5]+reach*reach)/(2.*reach)
		var pole = Vector3(side*.46,-1.,-.12).slide(axis).normalized()
		var elbow = axis*along+pole*sqrt(maxf(0.,arm[4]*arm[4]-along*along))
		aim(arm[1],arm[2],elbow)
		aim(arm[2],arm[3],axis*reach-elbow)
		var original = rest(arm[3]).origin-rest(arm[2]).origin
		orient(arm[3],Quaternion(original.normalized(),Vector3(-side*.14,.38,1.).normalized()))

func walk():
	# Geschlossener Weg um die Rampen, am Werkzeugwagen vorbei und zur Werkbank.
	route = Curve3D.new()
	route.bake_interval = .04
	var points = [Vector2(-4.4,-1.45),Vector2(-3.55,-3.65),Vector2(-.8,-4.65),
		Vector2(2.8,-4.25),Vector2(4.5,-2.05),Vector2(4.5,1.9),
		Vector2(2.5,3.55),Vector2(-1.9,3.55),Vector2(-4.35,2.1)]
	for i in points.size()+1:
		var p = points[i%points.size()]
		var t = (points[(i+1)%points.size()]-points[i-1])/6.
		var handle = Vector3(t.x,0,t.y)
		route.add_point(Vector3(p.x,0,p.y),-handle,handle)
	# Die Sohlen bekommen auch im diffusen Licht der Werkstatt einen Kontaktschatten.
	var shadow = PlaneMesh.new()
	shadow.size = Vector2(.42,.59)
	var shade = GradientTexture2D.new()
	shade.fill = GradientTexture2D.FILL_RADIAL
	shade.fill_from = Vector2(.5,.5)
	shade.fill_to = Vector2(1.,.5)
	shade.gradient = Gradient.new()
	shade.gradient.colors = PackedColorArray([Color(0,0,0,.68),Color(0,0,0,.26),Color(0,0,0,0)])
	shade.gradient.offsets = PackedFloat32Array([0.,.48,1.])
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_texture = shade
	shadow.material = mat
	for side in ["Left","Right"]:
		var patch = MeshInstance3D.new()
		patch.mesh = shadow
		patch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(patch)
		feet.append([bone(side+"Foot"),bone(side+"ToeBase"),patch])
	distance = route.get_baked_length()-3.43
	player.play("Walking")
	advance(0.)

func advance(dt):
	var length = route.get_baked_length()
	var step = dt*.88
	player.advance(step)
	distance = fposmod(distance+STRIDE*step/player.current_animation_length,length)
	position = route.sample_baked(distance,true)
	position.y = -.025  # Gemessener Abstand der Sohle zum Ursprung im Gehzyklus.
	var forward = route.sample_baked(fposmod(distance+.24,length),true)-route.sample_baked(fposmod(distance-.24,length),true)
	rotation.y = atan2(forward.x,forward.z)
	for foot in feet:
		var heel = skeleton.get_bone_global_pose(foot[0]).origin*.01
		var toe = skeleton.get_bone_global_pose(foot[1]).origin*.01
		var patch = foot[2]
		patch.position = heel.lerp(toe,.65)
		patch.position.y = .003-position.y
		patch.rotation.y = atan2(toe.x-heel.x,toe.z-heel.z)
		patch.transparency = smoothstep(.052,.19,toe.y)
