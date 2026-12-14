extends SceneTree
## Die echte Schieferkehre und Radphysik ohne Geometrie, Zuschauer oder Renderaufwand.
const Driver = preload("res://menu/drift_driver.gd")
const Setup = preload("res://workshop/setup.gd")
const Film = preload("res://weather/water_film.gd")
const SURFACES = preload("res://assets/course.json").data.surfaces
const LAPS = 5
var failed = false

class TestTrack extends "res://menu/gravel_loop.gd":
	func build_ground(_original): pass
	func plant_verges(_original): pass

func _initialize():
	var road = TestTrack.new()
	road.build(null)
	var base = Driver.Car.VEHICLES.data.groupB
	# 10 l, V16, Turbo mit E-Booster und langes Getriebe ohne Traktionskontrolle.
	var setup = {"charger":12,"cylinders":11,"displacement":79,"finalDrive":-31,
		"ratio1":-140,"ratio2":-72,"ratio3":-49,"ratio4":-38,"ratio5":-28,"ratio6":-20}
	for weather in [null,Film.new(),Film.new(true)]:
		run(road,Setup.build(base,setup),weather)
	run(road,Setup.build(base,setup.merged({"traction":10})),null)
	run(road,Setup.build(base,{"cylinders":11,"displacement":79,"charger":18,"boostBar":8}),null)
	road.free()
	quit(1 if failed else 0)

func run(road,s,weather):
	var driver = Driver.new(road,s,SURFACES)
	var car = driver.car
	car.water = weather
	var laps = 0
	var max_speed = 0.
	var max_offset = 0.
	var max_drift = 0.
	var wheel_departures = 0
	var elapsed = 0.
	var distance = 0.
	var controlled = true
	for tick in 60*32*LAPS:
		var old = driver.progress
		driver.drive()
		elapsed += Driver.STEP
		var point = Vector3(car.x,0,car.y)/Driver.S
		max_offset = maxf(max_offset,point.distance_to(road.center(driver.progress)))
		max_speed = maxf(max_speed,car.speed/Driver.S)
		if car.speed>6.*Driver.S: max_drift = maxf(max_drift,absf(driver.slip_angle))
		for surface in car.wheel_surface:
			if surface!=SURFACES.road: wheel_departures += 1
		var step = driver.progress-old
		if step < -road.length*.5:
			laps += 1
			step += road.length
		distance += step
		controlled = controlled and step>-.1 and step<1. and car.spec==s
		if laps==LAPS: break
	var ok = laps==LAPS and distance>=LAPS*road.length-.1 and controlled and wheel_departures==0
	if not weather: ok = ok and max_speed>16. and max_drift>deg_to_rad(15.)
	failed = failed or not ok
	var sky = ("Schnee" if weather.snow else "Regen") if weather else "trocken"
	print("%s  %s · %s · TC %.0f %% · %d Runden in %.1f s · %.1f km/h · %.1f° Drift · %.2f m Versatz · %d Radkontakte außerhalb" % [
		"OK" if ok else "FEHLER",Setup.Power.TYPES[int(s.charger)],sky,car.traction*100,laps,elapsed,
		max_speed*3.6,rad_to_deg(max_drift),max_offset,wheel_departures])
