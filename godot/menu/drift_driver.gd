extends RefCounted
## Der Menüfahrer bedient dieselben Pedale und dieselbe Lenkung wie ein Spieler.
const Car = preload("res://scripts/car.gd")
const STEP = 1.0 / 60.0
const S = Car.SCALE
# Grenzwerte auf trockenem Schotter in m/s bzw. m/s².
const STRAIGHT_SPEED = 22.
const CORNER_ACCELERATION = 6.45
const BRAKING_DECELERATION = 3.95
var speed_plan = PackedFloat32Array()
var boost_response: float
var road
var surfaces: Dictionary
var car
var progress = 0.0
var slip_angle = 0.0
var inputs = {"steer":0.0,"gas":0.0,"brake":0.0,"handbrake":false}
var handbrake_left = 0.0
var entry_armed = true

func _init(track, spec, ground):
	road = track
	surfaces = ground
	car = Car.new(spec.duplicate(true))
	boost_response = 1.-exp(-STEP*3./spec.turboLag)
	var start = road.center(0)
	var direction = road.direction(0)
	car.reset(Vector2(start.x,start.z)*S,atan2(direction.z,direction.x))

	car.sample_road(self,0.0)
	plan_lap()

func ground_at(x,y):
	x /= S
	y /= S
	return Vector3(road.elevation(x+0.5,y)-road.elevation(x-0.5,y),
		road.elevation(x,y)*S,road.elevation(x,y+0.5)-road.elevation(x,y-0.5))

func surface_at_wheel(pos):
	var p = Vector3(pos.x/S,0,pos.y/S)
	var center = road.route.get_closest_point(p)
	var distance = Vector2(p.x-center.x,p.z-center.z).length()
	if distance < road.ROAD_EDGE: return surfaces.road
	return surfaces.verge if distance < road.VERGE_EDGE else surfaces.grass

func curvature(distance):
	var before = road.direction(distance-3)
	var after = road.direction(distance+3)
	return atan2(before.x*after.z-before.z*after.x,before.dot(after))/6.0

func drive():
	var position = Vector2(car.x,car.y)/S
	var speed = car.speed/S
	var grip = car.tire_grip(surfaces.road)*(.61 if car.snowy else (.79 if car.water else 1.))
	var lookahead = clampf(2.7+speed*.43,3.8,11.)
	# Vor der Kehre nach innen ziehen, damit am Ausgang Platz zum Abfangen bleibt.
	var ahead = progress+lookahead
	var apex = clampf(curvature(ahead)*23.,-1.28,1.28)*minf(grip,1.)
	var target = road.center(ahead)+road.direction(ahead).cross(Vector3.UP)*apex
	var aim = Vector2(target.x,target.z)-position
	var angle = wrapf(aim.angle()-car.heading,-PI,PI)
	var bend = curvature(progress+lookahead*.55)
	var center = road.center(progress)
	var off_line = position.distance_to(Vector2(center.x,center.z))
	var yaw_error = car.yaw_rate-speed*bend
	inputs.steer = clampf(angle*3.3+bend*1.8+slip_angle*.53-car.yaw_rate*.14,-1,1)
	# Beim Einlenken Last verlagern und lösen, sobald das Heck eindreht.
	if absf(bend)<.039: entry_armed = true
	if entry_armed and absf(bend)>.052 and speed>8.5*sqrt(grip) and off_line<1.3:
		handbrake_left = .54*sqrt(grip)
		entry_armed = false
	if absf(slip_angle-.15*yaw_error)>.32 or off_line>1.5: handbrake_left = 0.
	inputs.handbrake = handbrake_left>0.
	handbrake_left = maxf(0.,handbrake_left-STEP)
	var demand = corner_speed(grip)-speed-maxf(0.,off_line-.75)*1.2
	pedals(demand,grip,speed,bend)
	car.drive_on(self,STEP,inputs)
	progress = road.route.get_closest_offset(Vector3(car.x,0,car.y)/S)
	slip_angle = atan2(car.lateral_speed,maxf(car.forward_speed,.1))

func pedals(demand,grip,speed,bend):
	var s = car.spec
	var mu_g = grip*surfaces.road.mu*Car.G
	# Auf dem Reibkreis bleibt nach dem Einlenken nur ein Teil für Gas und Bremse.
	var lateral = minf(.97,speed*speed*absf(bend)/mu_g)
	var reserve = sqrt(1.-lateral*lateral)
	var spin = 0.
	var lock = 0.
	for i in 4:
		if car.wheel_load[i]<=0.: continue
		if car.share[i]>0.: spin = maxf(spin,car.wheel_slip[i])
		if i<2: lock = maxf(lock,-car.wheel_slip[i])
	var brake = minf(maxf(0.,-demand-.12)*3.9,mu_g*maxf(.42,reserve))
	inputs.brake = brake*s.mass*s.tireRadius/s.brakeTorque*(1.-smoothstep(.12,.48,lock))
	inputs.brake = minf(inputs.brake,1.)
	inputs.gas = 0.
	if brake>0. or inputs.handbrake: return
	# Radzugkraft pro Gaspedalweg aus Motor, Ladedruck und eingelegtem Gang.
	var ratio = car.gear_ratio(car.gear)
	var torque = car.torque_at(maxf(car.rpm,s.launchRpm if car.gear==1 else 0.))
	var engaged = car.rpm_at(speed,car.gear)>=(s.launchRpm if car.gear==1 else s.idleRpm)
	var drag = s.engineBrake*(.3+.7*car.rpm/s.maxRpm) if engaged else 0.
	# Kurze Laderreaktion erfordert die Druckprognose für den nächsten Pedalwert.
	var boost = lerpf(s.baseBoost,1.,car.boost*(1.-boost_response))
	var rising = torque*boost_response*(1.-s.baseBoost)
	var gain = ratio*s.driveEfficiency/(s.mass*s.tireRadius)
	var driven = .55 if s.frontDriveShare==1. else 1.
	var launch = lerpf(.72,1.,smoothstep(1.,5.,speed))
	var request = clampf(.55+demand*3.6,0.,mu_g*reserve*driven*launch)
	var factor = 1.-smoothstep(s.peakSlipRatio,3.*s.peakSlipRatio,spin)
	var need = request/gain+drag
	var available = torque*boost+drag
	# Pedalwert p aus (available + rising * p) * p = need.
	var pedal = 2.*need/(available+sqrt(available*available+4.*rising*need))
	inputs.gas = minf(1.,pedal)*maxf(.08,factor)

func corner_speed(grip):
	var count = speed_plan.size()
	var index = progress*count/road.length
	var i = floori(index)
	return sqrt(grip*lerpf(speed_plan[i%count],speed_plan[(i+1)%count],index-i))

func plan_lap():
	# Quadratische Geschwindigkeiten rückwärts fortschreiben. Der zweite
	# Durchgang berücksichtigt Bremswege über die Startlinie hinweg.
	var count = ceili(road.length)
	var step = road.length/count
	speed_plan.resize(count)
	for i in count:
		var curve = absf(curvature(i*step))
		speed_plan[i] = minf(STRAIGHT_SPEED*STRAIGHT_SPEED,CORNER_ACCELERATION/maxf(.001,curve))
	for j in 2:
		for i in range(count-1,-1,-1):
			speed_plan[i] = minf(speed_plan[i],speed_plan[(i+1)%count]+2.*BRAKING_DECELERATION*step)
