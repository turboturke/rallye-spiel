extends SceneTree
## Misst den tatsächlichen Ausgang des Godot-Mixers. Optional je Fahrzeug eine
## kurze Fahrt als WAV schreiben: -- /vorhandener/ausgabeordner
const Setup = preload("res://workshop/setup.gd")
const Car = preload("res://scripts/car.gd")
const Sound = preload("res://scripts/engine_sound.gd")
var sound = Sound.new()
var capture = AudioEffectCapture.new()
var rate: float
var failed = false

func _initialize():
	call_deferred("run")

func check(ok, label):
	print(("OK  " if ok else "FEHLER  ")+label)
	if not ok: failed = true

func samples(car, seconds, active = true, view = Sound.View.CHASE):
	var result = PackedVector2Array()
	capture.clear_buffer()
	var until = Time.get_ticks_msec()+int(1000*seconds)+2000
	while result.size() < rate*seconds and Time.get_ticks_msec() < until:
		sound.synthesize(car,active,0.012,view)
		await create_timer(0.012).timeout
		result.append_array(capture.get_buffer(capture.get_frames_available()))
	return result

func rms(buffer):
	var energy = 0.0
	for frame in buffer: energy += frame.x*frame.x
	return sqrt(energy/maxi(1,buffer.size()))

func amplitude(buffer, hz):
	var real = 0.0
	var imag = 0.0
	for i in buffer.size():
		var hann = 0.5-0.5*cos(TAU*i/buffer.size())
		var phase = TAU*hz*i/rate
		real += hann*buffer[i].x*cos(phase)
		imag += hann*buffer[i].x*sin(phase)
	return 4*Vector2(real,imag).length()/maxi(1,buffer.size())

func high_band(buffer):
	var energy = 0.0
	for i in range(1,buffer.size()): energy += pow(buffer[i].x-buffer[i-1].x,2)
	return sqrt(energy/maxi(1,buffer.size()))/maxf(rms(buffer),0.00001)

func measure(spec):
	var car = Car.new(spec)
	car.rpm = 3000
	car.throttle = 1
	car.engine_torque = car.torque_at(car.rpm)
	car.boost = 0.8
	await samples(car,0.45)
	var full = await samples(car,0.32)
	var hz = car.rpm*spec.cylinders/120
	var fundamental = amplitude(full,hz)
	var adjacent = maxf(amplitude(full,hz-11),amplitude(full,hz+11))
	check(fundamental > 0.01 and fundamental > adjacent*4,
		"%s · %.0f Hz Zündfrequenz am Mixerausgang" % [spec.name,hz])
	await samples(car,0.35,true,Sound.View.COCKPIT)
	var cockpit = await samples(car,0.28,true,Sound.View.COCKPIT)
	check(high_band(cockpit) < high_band(full),"%s · Höhen im Cockpit gedämpft" % spec.name)
	car.engine_torque = 0
	car.throttle = 0
	sound.synthesize(car,true,0.016)
	check(sound.relief.playing == bool(spec.turbo),"%s · Druckablass passend zum Antrieb" % spec.name)
	await samples(car,0.65)
	var coast = await samples(car,0.28)
	check(rms(full) > 1.2*rms(coast) and rms(coast)>0.008,
		"%s · Volllast und Schub bei identischer Drehzahl: %.1f / %.1f dBFS (RMS)" % [spec.name,linear_to_db(rms(full)),linear_to_db(rms(coast))])
	sound.muted = true
	await samples(car,0.85)
	var quiet = await samples(car,0.12)
	check(rms(quiet)<0.0001 and not sound.playing and not sound.turbo.playing,"Stumm schaltet alle Stimmen ab")
	sound.muted = false

func record_drive(spec, folder):
	var car = Car.new(spec)
	var road = preload("res://assets/course.json").data.surfaces.road
	var inputs = {"gas":0.0,"brake":0.0,"steer":0,"handbrake":false}
	var recording = PackedVector2Array()
	var simulated = 0.0
	var peak = 0.0
	var shifts = 0
	capture.clear_buffer()
	var until = Time.get_ticks_msec()+11000
	while recording.size() < rate*7.8 and Time.get_ticks_msec() < until:
		var t = recording.size()/rate
		while simulated <= t:
			inputs.gas = 1.0 if simulated > 0.7 and simulated < 5.2 else 0.0
			var gear = car.gear
			car.update(1.0/60,inputs,road,Vector2.ZERO)
			if car.gear > gear: shifts += 1
			simulated += 1.0/60
		sound.synthesize(car,t < 7.1,0.012)
		await create_timer(0.012).timeout
		recording.append_array(capture.get_buffer(capture.get_frames_available()))
	var bytes = PackedByteArray()
	bytes.resize(2*recording.size())
	for i in recording.size():
		var mono = (recording[i].x+recording[i].y)*0.5
		peak = maxf(peak,absf(mono))
		bytes.encode_s16(2*i,roundi(clampf(mono,-1,1)*32767))
	check(shifts > 0 and peak > 0.1 and peak < 0.98,"%s · %d Hochschaltungen, Spitze %.1f dBFS" % [spec.name,shifts,linear_to_db(peak)])
	var track = AudioStreamWAV.new()
	track.format = AudioStreamWAV.FORMAT_16_BITS
	track.mix_rate = roundi(rate)
	track.data = bytes
	check(track.save_to_wav(folder.path_join(spec.id+".wav"))==OK,"Hörbeispiel geschrieben")

## Gleicher Drehzahlverlauf für den A/B-Vergleich, ohne Einfluss der Übersetzung.
func record_swaps(folder):
	for row in [[8,5.,1,"v8-crossplane"],[8,5.,1,"v8-flatplane"],[8,5.,8,"v8-roots"],
			[8,5.,2,"v8-turbo"],[16,10.,18,"v16-quad"],[5,2.1,2,"r5-turbo"],
			[2,.5,1,"r2"],[10,5.2,11,"v10-twincharger"],[12,6.5,1,"v12"]]:
		var steps = {"cylinders":row[0]-5,"displacement":roundi((row[1]-2.1)*10),
			"charger":row[2],"flatplane":int(row[3]=="v8-flatplane")}
		var car = Car.new(Setup.build(Car.VEHICLES.data.groupB,steps))
		var frames = PackedVector2Array()
		capture.clear_buffer()
		var until = Time.get_ticks_msec()+8500
		while frames.size()<rate*5.2 and Time.get_ticks_msec()<until:
			var t = frames.size()/rate
			car.rpm = lerpf(3000,6000,smoothstep(1.35,3.8,t))-3200*smoothstep(3.88,5.2,t)
			car.throttle = 1. if t<3.86 else 0.
			car.engine_torque = car.throttle*car.torque_at(car.rpm)
			car.boost = car.throttle
			sound.synthesize(car,t<4.96,.012,Sound.View.BENCH)
			await create_timer(.012).timeout
			frames.append_array(capture.get_buffer(capture.get_frames_available()))
		var bytes = PackedByteArray()
		bytes.resize(frames.size()*4)
		var peak = 0.
		for i in frames.size():
			peak = maxf(peak,maxf(absf(frames[i].x),absf(frames[i].y)))
			for ch in 2: bytes.encode_s16(i*4+2*ch,roundi(clampf(frames[i][ch],-1.,1.)*32767))
		var wav = AudioStreamWAV.new()
		wav.format = AudioStreamWAV.FORMAT_16_BITS
		wav.stereo = true
		wav.mix_rate = roundi(rate)
		wav.data = bytes
		check(frames.size()>=rate*5.2 and peak>.1 and peak<.99 and wav.save_to_wav(folder.path_join(row[3]+".wav"))==OK,
			"%s · %.1f dBFS Spitze, Stereoprobe" % [row[3],linear_to_db(peak)])
		sound.silence()
		await create_timer(.2).timeout

func loaded_car(spec, revs):
	var car = Car.new(spec)
	car.rpm = revs
	car.throttle = 1.
	car.boost = 1.
	car.engine_torque = car.torque_at(revs)
	return car

func measure_swaps():
	var base = Car.VEHICLES.data.groupB
	var cross = 0.
	for n in range(2,17):
		var raw = {"cylinders":n-5,"charger":1,"displacement":n*5-21}
		var car = loaded_car(Setup.build(base,raw),3000)
		await samples(car,.22)
		var frames = await samples(car,.32)
		var hz = n*25.
		var fundamental = amplitude(frames,hz)
		var valid = fundamental>.004 and fundamental>3*amplitude(frames,hz+11)
		check(valid and sound.cylinders==n and not sound.turbo.playing,
			"%d Zylinder · %.0f Hz am selben Fahrzeug, %.1f dBFS" % [n,hz,linear_to_db(fundamental)])
		if n==8:
			cross = amplitude(frames,75)+amplitude(frames,125)
			raw.flatplane = 1
			car = loaded_car(Setup.build(base,raw),3000)
			await samples(car,.22)
			frames = await samples(car,.32)
			var flat = amplitude(frames,75)+amplitude(frames,125)
			check(cross>flat*2. and amplitude(frames,200)>.02,"Crossplane betont 75 und 125 Hz gegenüber Flatplane")
	sound.silence()

func measure_chargers():
	var layer = sound.induction
	for mode in range(1,Setup.Power.TYPES.size()):
		var car = loaded_car(Setup.build(Car.VEHICLES.data.groupB,{"charger":mode}),5900)
		sound.synthesize(car,true,.24)
		var turbine = mode in [2,3,4,5,6,7,11,12,13,17,18]
		var rotor = mode in [8,9,10,11,12,13,14,15,16]
		var paired = mode in [5,6,7,17,18]
		var correct = layer.turbo.playing==turbine and layer.rotor.playing==rotor and layer.second.playing==paired
		car.throttle = 0.
		car.engine_torque = 0.
		car.boost = 0.
		sound.synthesize(car,true,.016)
		check(correct and layer.relief.playing==turbine and not layer.pop.playing,Setup.Power.TYPES[mode]+" · Lader und Druckablass")
		await samples(car,.055)
	sound.motor_level = 0.
	var roots = loaded_car(Setup.build(Car.VEHICLES.data.groupB,{"charger":8}),3000)
	await samples(roots,.24)
	var first = await samples(roots,.32)
	roots.rpm = 4500
	await samples(roots,.24)
	var second = await samples(roots,.32)
	check(amplitude(first,450)>.005 and amplitude(second,675)>.005,"Roots folgt dem Riemenantrieb von 450 auf 675 Hz")
	sound.turbo_level = 0.
	await samples(roots,.2)
	check(rms(await samples(roots,.1))<.0001,"Lader separat stumm")
	sound.turbo_level = 1.
	sound.motor_level = 1.
	for mode in [0,1,8]:
		var car = loaded_car(Setup.build(Car.VEHICLES.data.wrc27,{"charger":mode}),5800)
		await samples(car,.24)
		car.throttle = 0.
		car.engine_torque = 0.
		car.boost = 0.
		sound.synthesize(car,true,.016)
		check(layer.pop.playing==(mode==0),"WRC 27 · Anti-Lag mit "+Setup.Power.TYPES[mode])
		car.throttle = 1.
		sound.synthesize(car,true,.016)
		check(not layer.pop.playing,"Wieder Gas beendet das Knattern")
	sound.silence()
	await samples(roots,.2,false)
	check(not layer.rotor.playing and not layer.second.playing and not layer.pop.playing,"Alle Zusatzstimmen beendet")

func run():
	rate = AudioServer.get_mix_rate()
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(0,capture)
	root.add_child(sound)
	var args = OS.get_cmdline_user_args()
	if args.size()==2 and args[1]=="umbau":
		await record_swaps(args[0])
	else:
		for spec in Car.VEHICLES.data.values():
			await measure(spec)
			if not args.is_empty(): await record_drive(spec,args[0])
		await measure_swaps()
		await measure_chargers()
	check(capture.get_discarded_frames()==0,"Keine verworfenen Aufnahmeblöcke")
	sound.free()
	await create_timer(.3).timeout
	AudioServer.remove_bus_effect(0,AudioServer.get_bus_effect_count(0)-1)
	quit(1 if failed else 0)
