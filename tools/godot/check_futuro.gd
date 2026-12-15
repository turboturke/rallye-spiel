extends SceneTree
## Regression für Radsatz, Prüfstand, Allradlenkung und Wechsel der Ansichten.
const Car = preload("res://scripts/car.gd")
const Setup = preload("res://workshop/setup.gd")
const Dyno = preload("res://workshop/dyno.gd")
const SPEC = Car.VEHICLES.data.futuro
var failed = false

func check(ok,label):
	if not ok: failed = true
	print(("OK  " if ok else "FEHLER  ")+label)

func _initialize():
	call_deferred("run")

func steering(steps):
	var car = Car.new(Setup.build(SPEC,{"rearSteer":steps}))
	car.reset(Vector2.ZERO,0)
	car.vx = 10.*Car.SCALE
	car.wheel_omega.fill(10./SPEC.tireRadius)
	var inputs = {"gas":.0,"brake":.0,"steer":.31,"handbrake":false}
	for i in 12:
		car.update(1./60,inputs,preload("res://assets/course.json").data.surfaces.asphalt,Vector2.ZERO)
	var rear = (car.steer_wheel[2]+car.steer_wheel[3])*.5
	check(absf(rear/car.steer_angle-car.spec.rearSteer)<.001,Setup.display(SPEC,{"rearSteer":steps},"rearSteer"))
	return car.yaw_rate

func wheel_runout(game):
	var drift = 0.
	var radius_error = 0.
	var wobble = 0.
	for i in 4:
		var wheel = game.wheels[i]
		var part = wheel.get_node("Serienrad")
		var points = PackedVector3Array()
		var ring = PackedVector3Array()
		for j in part.mesh.get_surface_count():
			var vertices = part.mesh.surface_get_arrays(j)[Mesh.ARRAY_VERTEX]
			points.append_array(vertices)
			if part.mesh.surface_get_material(j).emission_enabled:
				for v in vertices:
					if v.length()>.24*Car.SCALE: ring.append(v)
		check(ring.size()>=192,"Leuchtring %d vollständig"%i)
		var target = Vector3(SPEC.cgToFront if i<2 else -SPEC.cgToRear,SPEC.tireRadius,(-1 if i%2==0 else 1)*SPEC.trackFront*.5)
		check(game.pivots[i].position.distance_to(target*Car.SCALE)<.001,"Radträger %d auf der physischen Achse"%i)
		for step in 72:
			wheel.rotation.z = TAU*step/72
			var t = wheel.transform*part.transform
			var box = t*points
			var bounds = AABB(box[0],Vector3.ZERO)
			for p in box: bounds = bounds.expand(p)
			var center = bounds.get_center()
			drift = maxf(drift,Vector2(center.x,center.y).length())
			radius_error = maxf(radius_error,absf(bounds.size.y*.5-SPEC.wheelRadius))
			for p in t*ring:
				wobble = maxf(wobble,absf(absf(p.z)-.138*Car.SCALE))
				var r = Vector2(p.x,p.y).length()/Car.SCALE
				drift = maxf(drift,minf(absf(r-.263),absf(r-.255))*Car.SCALE)
		wheel.rotation.z = 0.
	var mm = 1000./Car.SCALE
	print("Mitte %.4f mm, Höhenabweichung %.4f mm, Seitenschlag %.4f mm"%[drift*mm,radius_error*mm,wobble*mm])
	check(drift*mm<.01 and radius_error*mm<.2 and wobble*mm<.01,"Vier Räder über je eine volle Umdrehung zentriert")

func run():
	var bench = Dyno.new()
	bench.start(SPEC)
	bench.advance(12.)
	check(not bench.running and absf(bench.crank_power.y*Setup.Power.PS-4000.)<.5,"NEBULA XR-4000 am Prüfstand")
	check(Setup.build(SPEC,{"charger":-17}).charger==1 and not Setup.build(SPEC,{"cylinders":-4}).has("engineName"),"Lader und Motor austauschbar")
	var counter = steering(-7)
	var neutral = steering(-2)
	var same = steering(3)
	check(counter>neutral and neutral>same and same>0.,"Gegenlenken erhöht die Gierrate, Mitlenken senkt sie")
	check(Setup.clean(Car.VEHICLES.data.groupB,{"rearSteer":3}).is_empty(),"Keine Hinterachslenkung an anderen Autos")
	var game = load("res://main.tscn").instantiate()
	var path = OS.get_temp_dir().path_join("rallye-futuro-%d.cfg"%OS.get_process_id())
	game.save_path = path
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	await game.menu_action("garage")
	game.switch_car(-1)
	wheel_runout(game)
	check(not game.pilot.visible and game.walker.visible,"Fahrersitz in der Garage frei")
	check(game.body.get_node("Rauchglas").get_active_material(0).get_shader_parameter("smoked"),"Getönte Scheiben")
	var menu = game.service
	menu.action("quick/engine")
	game.update_garage_camera(1.)
	check(menu.inspection.motor.name=="Nebula" and menu.inspection.angle==1.,"V12 unter offener Motorhaube")
	var sound = game.get_node("Sound")
	sound.select_engine(menu.preview)
	check(sound.induction.nebula and sound.induction.kind==18,"Turbinenstimme und Quad-Turbo")
	menu.change("displacement",-1)
	sound.select_engine(menu.preview)
	check(menu.inspection.motor.name!="Nebula" and not sound.induction.nebula,"Motorwechsel trotz gleicher Zylinderzahl")
	menu.change("displacement",1)
	menu.action("categories")
	menu.action("alignment")
	menu.change("rearSteer",-4)
	menu.action("apply")
	var saved = ConfigFile.new()
	check(saved.load(path)==OK and saved.get_value("abstimmung","futuro").rearSteer==-4,"Abstimmung gespeichert")
	await game.menu_action("main")
	check(game.menu_film.pilot.visible and game.menu_film.driver.car.rear_steer<0.,"Menüfahrer übernimmt die Hinterachslenkung")
	game.start_race()
	game.get_node("Sound").muted = true
	game.camera_mode = 2
	game._process(.02)
	check(game.car.rear_steer<0. and game.pilot.visible and game.pilot.in_cockpit and game.bodywork.display!=null,"Fahrer, Instrument und Lenkung im Rennen")
	game.queue_free()
	await process_frame
	await process_frame
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	quit(1 if failed else 0)
