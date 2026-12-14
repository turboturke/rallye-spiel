extends SceneTree
## Physik, Entwurfswechsel und Darstellung mit separatem Spielstand prüfen.
const Car = preload("res://scripts/car.gd")
const Setup = preload("res://workshop/setup.gd")
const Sprint = preload("res://workshop/sprint.gd")
const Aero = preload("res://workshop/aerodynamics.gd")
var failed = false

func check(ok,label):
	if not ok: failed = true
	print(("OK  " if ok else "FEHLER  ")+label)

func _initialize():
	call_deferred("run")

func measure(base,draft,auto_fit,gravel=false):
	if auto_fit: Setup.Transmission.fit(Setup.build(base,draft),base,draft)
	var s = Setup.build(base,draft)
	var test = Sprint.new()
	test.start(s,gravel)
	for i in 380:
		if not test.running: break
		test.advance(.5)
	print(s.name," ",s.cylinders," Zyl. Achse ",s.finalDrive," ",s.gears,"  ",test.summary())
	var result = test.peak
	check(not test.running and test.times.has(100) and test.samples.size()>10,"Messlauf mit Zwischenzeiten und Kennlinien")
	test.free()
	return result

func loads(s):
	var car = Car.new(s)
	var f = car.aero.loads(200./3.6)
	print(s.id," 200 km/h Fv, Fh, Fw [N] ",f)
	check(car.aero.loads(0.)==Vector3.ZERO and car.aero.loads(400./3.6).is_equal_approx(f*4.),"Staudruckgesetz bis 400 km/h")
	check(is_equal_approx(car.aero.drag_area*Aero.HALF_RHO,s.dragCoeff),"Werkswiderstand")
	car.air_force = f
	for i in 960:
		car.update_loads()
		car.update_body(Sprint.H,0.,0.)
	for i in 4:
		check(absf(car.wheel_load[i]-car.preload_force[i]-.5*f[i>>1])<.5,"Rad %d im Kräftegleichgewicht"%i)
	car.z = Car.SCALE
	car.update_loads()
	check(car.support==0.,"Kein Reifenkontakt in der Luft")
	var trimmed = Aero.new(Setup.build(s,{"wingTrim":3}))
	check(trimmed.rear_area>car.aero.rear_area and trimmed.drag_area>car.aero.drag_area,"Flügel verändert Abtrieb und Widerstand")
	var front = Aero.new(Setup.build(s,{"splitterTrim":3}))
	check(front.front_area>car.aero.front_area,"Längerer Splitter belastet die Vorderachse")
	var maximum = Setup.build(s,{"diffuserTrim":99,"wingTrim":99,"splitterTrim":99,"finalDrive":-999,"ratio1":-999,"ratio6":999})
	for i in range(1,s.gears.size()):
		check(maximum.gears[i]<maximum.gears[i-1] and maximum.gears[i]>0.,"Gänge bleiben geordnet")
	check(maximum.finalDrive>=1.999 and Aero.new(maximum).wing_angle==26.,"Grenzen der Einstellung")

func slip(base,level):
	var car = Car.new(Setup.build(base,{"traction":level}))
	var sum = 0.
	for i in 720:
		car.update(Sprint.H,Sprint.GAS,Sprint.SURFACES.road,Vector2.ZERO)
		sum += maxf(0.,car.wheel_slip[0])+maxf(0.,car.wheel_slip[2])
	print("TC ",level," Schlupf ",sum/1440.," km/h ",car.speed/Car.SCALE*3.6)
	return sum

func run():
	var base = Car.VEHICLES.data.groupB
	for s in Car.VEHICLES.data.values():
		loads(s)
		measure(s,{},true)
	check(slip(base,10)<slip(base,0),"Traktionskontrolle verringert Schlupf auf Schotter")
	var swap = {"cylinders":11,"displacement":79,"charger":18,"boostBar":8}
	var stock = measure(base,swap,false)
	check(measure(base,swap,true)>stock+100.,"V16 nutzt längere Gänge")
	measure(base,{"cylinders":-3,"displacement":-16,"charger":1},true)
	var game = load("res://main.tscn").instantiate()
	var path = OS.get_temp_dir().path_join("rallye-aero-%d.cfg"%OS.get_process_id())
	game.save_path = path
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	await game.menu_action("garage")
	var service = game.service
	game.menu_action("quick/transmission")
	game.menu_action("fit")
	game.menu_action("plus/traction")
	game.menu_action("minus/ratio6")
	var draft = service.draft.duplicate()
	game.menu_action("sprint_draft")
	game.menu_action("sprint_surface")
	game.menu_action("sprint_run")
	for i in 90: service.advance(1./60)
	check(service.sprint.times.has(100) and service.sprint.road.name=="Schotter","Beschleunigungstest im Entwurf")
	game.handle_key(KEY_ESCAPE)
	game.handle_key(KEY_ESCAPE)
	game.menu_action("aero")
	game.update_garage_camera(.1)
	service.tunnel.slider.value = 0
	check(service.tunnel.forces==Vector3.ZERO and not service.tunnel.streams[0].visible,"Windstille")
	service.tunnel.slider.value = 400
	game.menu_action("plus/wingTrim")
	game.menu_action("flow_mode")
	check(service.tunnel.streams[0].visible and not service.tunnel.streams[1].visible,"Nur Strömungslinien")
	var forces = service.tunnel.forces
	game.handle_key(KEY_ESCAPE)
	check(game.workshop.visible and not service.tunnel and game.camera.environment==game.workshop.environment,"Rückkehr zur Garage")
	game.menu_action("aero")
	game.menu_action("apply")
	check(game.car.aero.loads(400./3.6).is_equal_approx(forces) and game.car.traction==.1 and service.saved().ratio6==draft.ratio6,"Speichern übernimmt die Messkonfiguration")
	game.menu_action("quick/aero")
	game.menu_action("minus/wingTrim")
	game.handle_key(KEY_ESCAPE)
	game.handle_key(KEY_ESCAPE)
	check(game.car.aero.loads(400./3.6).is_equal_approx(forces),"Verwerfen erhält die bisherigen Kräfte")
	game.free()
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	quit(1 if failed else 0)
