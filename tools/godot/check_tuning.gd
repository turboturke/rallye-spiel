extends SceneTree
## Prüft Kennfelder, Kraftübertragung, Kontaktkräfte und die Vorschau im Servicepark.
const Car = preload("res://scripts/car.gd")
const Setup = preload("res://workshop/setup.gd")
const Power = Setup.Power
const Dyno = preload("res://workshop/dyno.gd")
const ASPHALT = preload("res://scripts/course.gd").DATA.data.surfaces.asphalt
const SMALL = {"cylinders":-3,"displacement":-16,"charger":1}
const LARGE = {"cylinders":11,"displacement":79,"charger":18,"boostBar":8}
var failed = false
var base = Car.VEHICLES.data.groupB
var path = OS.get_temp_dir().path_join("rallye-umbau-%d.cfg"%OS.get_process_id())

func _initialize():
	call_deferred("run")

func check(ok,label):
	if not ok: failed = true
	print(("OK  " if ok else "FEHLER  ")+label)

func sprint(s):
	var car = Car.new(s)
	var gas = {"gas":1.0,"steer":0.0,"brake":0.0,"handbrake":false}
	for i in 300: car.update(1./60,gas,ASPHALT,Vector2.ZERO)
	return car.vx*3.6/Car.SCALE

func engines():
	var valid = true
	for id in Car.VEHICLES.data:
		var b = Car.VEHICLES.data[id]
		valid = valid and Setup.build(b,{})==b
		for n in range(2,17):
			for kind in range(Power.TYPES.size()):
				var raw = {"cylinders":n-int(b.cylinders),"charger":kind,"boostBar":5,"displacement":n*6-roundi(10*b.displacement)}
				var s = Setup.build(b,raw)
				var peak = Power.peaks(s)
				valid = valid and s.cylinders==n and peak.is_finite() and peak.z>0 and s.maxRpm>s.shiftUpRpm
				valid = valid and s.bumpTravel>0 and s.droopTravel>0 and s.mass>0
	check(valid,"Alle Zylinderzahlen und Aufladungen bei vier Fahrzeugen")
	var speeds = []
	for raw in [SMALL,{},LARGE]:
		var s = Setup.build(base,raw)
		var d = Dyno.new()
		d.start(s)
		d.advance(180.)
		var p = Power.peaks(s)
		speeds.append(sprint(s))
		check(not d.running and d.peak_power.y<d.crank_power.y and absf(p.x/d.crank_power.y-1)<.01,Power.engine_name(s)+" · Spitzenwerte Motor und Rolle")
		print("   %.2f kW / %.2f Nm / Rolle %.2f kW / %.2f km/h nach 5 s" % [d.crank_power.y,d.crank_torque.y,d.peak_power.y,speeds.back()])
	check(speeds[2]>speeds[0] and speeds[0]>0 and speeds[1]>speeds[0],"Motortausch wirkt beim Anfahren auf Asphalt")
	var early = Car.new(Setup.build(base,{"cam":5}))
	var stock = Car.new(base)
	check(early.torque_at(2500)>stock.torque_at(2500) and early.torque_at(7500)<stock.torque_at(7500),"Nockenwelle verlagert das Drehmoment")
	check(Power.peaks(Setup.build(base,{"boostBar":5})).x>Power.peaks(base).x and Power.peaks(Setup.build(base,{"ignition":-6})).x<Power.peaks(base).x,"Druck und Zündung ändern die Spitzenleistung")
	var limited = Setup.build(base,{"limiter":-5})
	check(limited.maxRpm==base.maxRpm-500 and limited.shiftUpRpm<base.shiftUpRpm,"Begrenzer und Schaltpunkt")
	var blower = Car.new(Setup.build(base,{"charger":8}))
	for c in [stock,blower]:
		c.throttle=1
		for i in 12: c.drivetrain(Dyno.H)
	check(blower.boost>stock.boost,"Mechanischer Lader spricht früher an")

func chassis():
	var s = Setup.build(base,{"rideHeight":6,"reboundFront":5,"bumpRear":-5,"rim":2,"rimInch":4})
	check(is_equal_approx(s.cgHeight,.48) and is_equal_approx(s.bumpTravel,.145) and is_equal_approx(s.droopTravel,.075),"30 mm höher verschiebt Schwerpunkt und Federwege")
	check(s.wheelInertia<base.wheelInertia and s.peakSlipAngleFront<base.peakSlipAngleFront and s.tireRadius==base.tireRadius,"Radflanke und Trägheit bei gleichem Abrollumfang")
	var normal = Car.new(base)
	var adjusted = Car.new(s)
	for c in [normal,adjusted]:
		for i in 4: c.road_rate[i]=.15 if i%2==0 else -.15
		c.update_loads()
	var a = normal.wheel_load
	var b = adjusted.wheel_load
	print("   Radlasten in N ",a," / ",b)
	check(b[0]==a[0] and b[1]<a[1] and b[2]<a[2] and b[3]==a[3],"Druck- und Zugstufe wirken getrennt je Achse")
	var wet = Car.new(Setup.build(base,{"compound":3}))
	var dry = Car.new(Setup.build(base,{"compound":2}))
	check(sprint(dry.spec)>sprint(wet.spec),"Asphaltreifen auf trockener Straße")
	wet.water={"snow":false}
	dry.water=wet.water
	check(wet.tire_grip(ASPHALT)>dry.tire_grip(ASPHALT),"Regenreifen auf nassem Asphalt")
	var winter = Car.new(Setup.build(base,{"compound":4}))
	winter.water={"snow":true}
	check(winter.tire_grip(ASPHALT)>1,"Spikes auf Schnee")

func open_game():
	var game = load("res://main.tscn").instantiate()
	game.save_path = path
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	await game.menu_action("garage")
	return game

func run():
	engines()
	chassis()
	var game = await open_game()
	var m = game.service
	var sound = game.get_node("Sound")
	m.action("quick/engine")
	m.change("cylinders",3)
	var torque = m.preview.torqueCurve
	m.dashboard.listen.pressed.emit()
	game._process(.05)
	check(sound.cylinders==8 and not sound.flatplane and game.car.spec==base,"Klangprobe spielt den V8-Entwurf vor")
	m.change("flatplane",1)
	game.handle_key(KEY_K)
	game._process(.05)
	check(sound.flatplane and m.preview.torqueCurve==torque,"Kurbelwelle wechselt Klang und behält die Leistungskennlinie")
	m.change("cylinders",-1)
	check(not m.draft.has("flatplane") and sound.sample_car==null and not sound.playing,"Motorwechsel beendet die Probe und entfernt die V8-Option")
	m.action("categories")
	m.action("cancel")
	m.action("quick/engine")
	m.action("preset")
	m.change("charger",1)
	game.update_garage_camera(1)
	check(m.inspection.angle==1 and m.preview.cylinders==2 and game.car.spec==base,"Offene Haube und Entwurf ohne Speichern")
	m.action("test_draft")
	m.action("run")
	m.advance(90.)
	m.action("axis")
	check(m.bench.motor.spec.cylinders==2 and m.chart.previous.is_empty(),"Prüfstand misst den Entwurf und vergleicht ihn nicht mit sich selbst")
	m.action("garage_home")
	m.action("wheels")
	m.change("rim",2)
	m.change("compound",3)
	m.action("dampers")
	m.change("rideHeight",6)
	check(not game.wheels[1].visible and game.body.position.y>0,"Federbein sichtbar, Fahrzeug angehoben")
	m.change("bumpRear",2)
	game.update_garage_camera(1)
	check(game.wheels[1].visible and not game.wheels[3].visible and m.inspection.rear>.99,"Kamera und Federbein folgen der Hinterachse")
	m.action("categories")
	m.action("cancel")
	check(game.wheels[1].visible and game.wheels[3].visible and not game.wheels[1].has_node("Radsatz") and game.body.position.y==0,"Verwerfen stellt das Modell wieder her")
	m.action("quick/engine")
	m.action("preset")
	m.change("charger",1)
	m.action("wheels")
	m.change("rim",2)
	m.change("compound",3)
	m.action("apply")
	game.free()
	game = await open_game()
	check(game.car.spec.cylinders==2 and game.car.compound==3 and game.wheels[1].has_node("Radsatz"),"Umbau bleibt nach Neustart erhalten")
	game.main_menu()
	check(game.menu_film.driver.car.spec==game.car.spec and game.ghost.spec==game.car.spec,"Menüfahrer und Geist erhalten dieselben Fahrzeugdaten")
	game.start_race()
	check(game.state=="countdown" and game.car.spec.cylinders==2,"Rennen übernimmt die Abstimmung")
	game.free()
	DirAccess.remove_absolute(path)
	quit(1 if failed else 0)
