extends RefCounted
const Setup = preload("res://workshop/setup.gd")
const Power = Setup.Power
const Wheels = preload("res://workshop/wheel_set.gd")
const Dyno = preload("res://workshop/dyno.gd")
const Chart = preload("res://workshop/chart.gd")
const Sprint = preload("res://workshop/sprint.gd")
const Tunnel = preload("res://workshop/wind_tunnel.gd")
var tunnel
var wind_speed = 160
var sprint
var gravel = false
var sprint_return = ""
const IDS = ["suspension","dampers","engine","tuning","wheels","alignment","drive_setup","transmission","aero"]
const PRESETS = [[2,.5],[3,1.],[4,2.],[5,2.5],[6,3.],[8,5.],[10,5.2],[12,6.5],[16,10.]]
var game
var ui
var page = ""
var category = ""
var draft = {}
var bench = Dyno.new()
var chart
var readout
var last_runs = {}
var last_motor = {}
var previous_roller = PackedVector3Array()
var previous_motor = PackedVector3Array()
var display_timer = 0.0
var dashboard = preload("res://workshop/dashboard.gd").new()
var inspection = preload("res://workshop/inspection.gd").new()
var preview
var testing_draft = false
var preset = -1

func _init(owner_game):
	game = owner_game
	ui = game.ui
	dashboard.service = self
	ui.root.add_child(dashboard)
	ui.dashboard = dashboard

func base():
	return game.car.VEHICLES.data[game.car.spec.id]

func saved():
	return Setup.clean(base(),game.save_data.get_value("abstimmung",base().id,{}))

func restore():
	var old_set = game.model.get_meta("wheel_set",Vector3i.ZERO)
	Wheels.fit(game.model,game.car.spec)
	if game.weather==game.Weather.RAIN and old_set!=game.model.get_meta("wheel_set",Vector3i.ZERO):
		game.bodywork.wheel_finishes.clear()
		game.bodywork.bind_wheels(game.wheels)

func stop_demo():
	var sound = game.get_node("Sound")
	if sound.sample_car: sound.silence()

func close():
	leave_tunnel()
	sprint = null
	stop_demo()
	restore()
	page = ""
	category = ""
	bench.running = false
	chart = null
	readout = null
	dashboard.hide()
	inspection.release()
	inspection.focus = 0.
	inspection.wheel = 0.
	inspection.detail = 0.
	inspection.rear = 0.

func overview(selected = 0):
	page = ""
	category = ""
	inspection.opening = false
	bench.running = false
	testing_draft = false
	var best = ui.record_text(game.record("best_race"))
	var times = "Runde   %s     Rennen   %s" % [ui.record_text(game.record("best_lap")),best]
	if game.course.open_stage: times = game.course.meta.title+" · "+best
	var entries = [["switch","Fahrzeug wechseln"],["setup","Abstimmung"],["dyno","Leistungsprüfstand"],
		["quick/engine","Motorwechsel"],["quick/tuning","Motorkennlinie"],["quick/wheels","Räder und Reifen"],["quick/dampers","Dämpfer und Höhe"]]
	var schemes = game.car.spec.get("liveries",[])
	if not schemes.is_empty(): entries.append(["livery","Lackierung",schemes[game.livery_index()%schemes.size()].name])
	entries.append_array([["quick/transmission","Getriebe und Traktion"],["sprint","Beschleunigungstest"],["quick/aero","Windkanal"],["main","Zum Hauptmenü"]])
	dashboard.present("Garage","Fahrzeug",entries,selected,game.car.spec,times)

func groups(selected = 0):
	leave_tunnel()
	page = "groups"
	category = ""
	inspection.opening = false
	inspection.mount_wheel()
	preview = Setup.build(base(),draft)
	Wheels.fit(game.model,preview)
	var entries = []
	for i in IDS.size(): entries.append([IDS[i],Setup.GROUPS.keys()[i]])
	entries.append_array([["standard","Werkswerte laden"],["apply","Übernehmen"],["cancel","Verwerfen und zurück"]])
	dashboard.present("Abstimmung","Entwurf" if draft!=saved() else "Gespeichert",entries,selected,preview)

func fields(selected = 0):
	stop_demo()
	draft = Setup.clean(base(),draft)
	page = "fields"
	preview = Setup.build(base(),draft)
	Wheels.fit(game.model,preview)
	var motor = category in ["Motorwechsel","Motorkennlinie"]
	inspection.suspension(game,preview,category)
	if motor: inspection.open(game,preview)
	else: inspection.opening = false
	var entries = []
	if category=="Getriebe": entries.append(["fit","Automatisch auslegen"])
	if category=="Motorwechsel":
		var pack = PRESETS[(preset+1)%PRESETS.size()]
		entries.append(["preset","Nächstes Paket",("%s%d   /   %.1f l   ›" % ["R" if pack[0]<=6 else "V",pack[0],pack[1]]).replace(".",",")])
	for key in Setup.GROUPS[category]:
		if not Setup.available(base(),key) or (key=="flatplane" and preview.cylinders!=8): continue
		var n = draft.get(key,0)
		var enabled = key!="boostBar" or Power.forced(preview)
		var display = Setup.display(base(),draft,key)
		if key in Setup.Transmission.KEYS:
			var kmh = Setup.Transmission.speed(preview,Setup.Transmission.KEYS.find(key))
			display += "    /    %.0f km/h"%kmh
		entries.append([key,Setup.FIELDS[key].name,display,
			enabled and n>Setup.minimum(base(),key,draft),enabled and n<Setup.maximum(base(),key,draft)])
	if category=="Getriebe": entries.append(["sprint_draft","Beschleunigung testen"])
	if motor: entries.append(["test_draft","Entwurf auf dem Prüfstand testen"])
	if category in ["Motorwechsel","Motorkennlinie","Räder und Reifen","Dämpfer und Höhe","Getriebe","Achsgeometrie"]:
		entries.append(["apply","Übernehmen"])
	entries.append(["categories","Zur Abstimmung"])
	dashboard.present(category,"Entwurf" if draft!=saved() else "Gespeichert",entries,selected,preview,"",motor)

func hint(id):
	if id=="fit": return "Legt Achse und Gänge für die Spitzenleistung auf Asphalt aus. Die Gangwerte zeigen das Tempo am Begrenzer."
	if id=="sprint_draft": return "Testet den gesamten Entwurf auf ebener Strecke mit automatischen Schaltvorgängen."
	if id=="preset": return "Enter lädt das angezeigte von neun Motorpaketen. Aufladung und Feinabstimmung bleiben erhalten."
	if id=="apply": return "Speichert alle Änderungen dieses Fahrzeugs und übernimmt sie für die nächste Fahrt."
	if id=="test_draft": return "Testet die aktuelle Kennlinie, ohne deine gespeicherten Werte zu ändern."
	if not Setup.FIELDS.has(id): return "Weitere Baugruppe wählen, Änderungen speichern oder verwerfen."
	if id=="compound":
		return ["Ausgewogene Haftung bei wechselndem Belag.","Grobes Profil für trockenen Schotter. Auf Asphalt weniger Grip.","Viel Haftung auf trockenem Asphalt. Regen und Schnee kosten deutlich Grip.","Wasserableitung für nassen Asphalt. Bei Trockenheit ist der Asphaltreifen schneller.","Spikes bieten auf Schnee den besten Halt. Auf trockenem Asphalt leiden Lenkung und Traktion.","Offenes Profil für nassen Schotter und weichen Untergrund."][int(preview.get("compound",0))]
	if id=="flatplane": return Setup.FIELDS[id].help
	if id=="charger": return Power.DESCRIPTION[int(preview.get("charger",0))]
	if id=="boostBar" and not Power.forced(preview): return "Für Ladedruck zuerst unter Motorwechsel eine Aufladung wählen."
	var stock = Setup.display(base(),{},id)
	return ("" if stock=="Werk" else "Werk   "+stock+"   ·   ")+Setup.FIELDS[id].help

func change(key, direction):
	if not Setup.FIELDS.has(key) or key not in Setup.GROUPS[category]: return
	if key=="boostBar" and not Power.forced(preview): return
	if (key=="displacement" or key in Setup.Transmission.KEYS) and Input.is_key_pressed(KEY_SHIFT): direction *= 10
	var n = clampi(draft.get(key,0)+direction,Setup.minimum(base(),key,draft),Setup.maximum(base(),key,draft))
	if n!=0: draft[key] = n
	else: draft.erase(key)
	if key=="charger" and not base().turbo:
		if n<=1: draft.erase("boostBar")
		elif not draft.has("boostBar"): draft.boostBar=8
	if page=="wind":
		preview = Setup.build(base(),draft)
		tunnel.configure(preview)
		refresh_wind()
		return
	for i in ui.buttons.size():
		if ui.buttons[i].get_meta("action")==key:
			fields(i)
			break

func load_comparison():
	previous_roller = last_runs.get(base().id,PackedVector3Array())
	previous_motor = last_motor.get(base().id,PackedVector3Array())
	chart.previous = previous_motor if chart.crank else previous_roller

func dyno():
	page = "dyno"
	inspection.opening = false
	bench = Dyno.new()
	if not testing_draft: preview = game.car.spec
	dashboard.present("Prüfstand","Entwurf" if testing_draft else "Messung",
		[["run","Volllastlauf starten"],["axis","Diagramm","Rolle"],["garage_home","Zurück"]],0,preview)
	chart = Chart.new()
	chart.max_rpm = preview.maxRpm
	chart.bench = bench
	load_comparison()
	dashboard.stack.add_child(chart)
	dashboard.stack.move_child(chart,3)
	readout = ui.label(dashboard.stack,"",15,ui.LIGHT)
	dashboard.stack.move_child(readout,4)
	update_display()
	dashboard.panel.reset_size()

func update_display():
	chart.queue_redraw()
	var status = "Bereit   ·   Volllast im 4. Gang"
	if bench.running: status = "%d 1/min   ·   %.1f s" % [bench.motor.rpm,bench.elapsed]
	elif not bench.samples.is_empty(): status = "Abgeschlossen   ·   %.1f s" % bench.elapsed
	readout.text = ("%s\nMotor    %.1f kW / %.0f PS bei %d 1/min\n              %.0f Nm bei %d 1/min\nRolle     %.1f kW bei %d 1/min\n              %.0f Nm bei %d 1/min" % [
		status,bench.crank_power.y,bench.crank_power.y*Power.PS,bench.crank_power.x,bench.crank_torque.y,bench.crank_torque.x,
		bench.peak_power.y,bench.peak_power.x,bench.peak_torque.y,bench.peak_torque.x]).replace(".",",")
	if not chart.previous.is_empty(): readout.text += "\nBlasse Kurven   ·   vorheriger Lauf"
	ui.buttons[0].text = "Lauf neu starten" if bench.running else "Volllastlauf starten"

func advance(dt):
	if page=="sprint" and sprint.running:
		sprint.advance(dt*8.)
		readout.text = sprint.summary()
		return
	if page!="dyno" or not bench.running: return
	bench.advance(dt)
	for wheel in game.wheels: wheel.rotation.z -= bench.wheel_speed*dt
	game.workshop.spin(bench.drum_speed*dt)
	display_timer += dt
	if display_timer>=.08 or not bench.running:
		update_display()
		display_timer = 0
	if not bench.running:
		last_runs[base().id] = bench.samples.duplicate()
		last_motor[base().id] = bench.crank_samples.duplicate()

func action(id):
	if id=="listen_draft":
		if page=="fields" and category in ["Motorwechsel","Motorkennlinie"]:
			game.get_node("Sound").play_draft(preview)
		return
	stop_demo()
	if id.begins_with("quick/") or id=="setup":
		draft = saved()
		preset = -1
		if id=="setup": groups()
		else: action(id.get_slice("/",1))
		return
	if id in IDS:
		category = Setup.GROUPS.keys()[IDS.find(id)]
		if id=="aero": wind()
		else: fields()
		return
	match id:
		"fit":
			Setup.Transmission.fit(preview,base(),draft)
			fields()
		"sprint","sprint_draft":
			sprint_return = category if id=="sprint_draft" else ""
			if id=="sprint": preview = game.car.spec
			sprint_page()
		"sprint_run": sprint.start(preview,gravel)
		"sprint_surface":
			gravel = not gravel
			sprint_page(1)
		"sprint_back":
			sprint = null
			if sprint_return!="": fields()
			else: overview()
		"air_speed": set_speed(mini(400,wind_speed+5))
		"flow_mode":
			tunnel.mode = (tunnel.mode+1)%3
			refresh_wind()
		"preset":
			preset = (preset+1)%PRESETS.size()
			draft.cylinders = PRESETS[preset][0]-int(base().cylinders)
			draft.displacement = roundi((PRESETS[preset][1]-base().displacement)*10)
			draft = Setup.clean(base(),draft)
			fields()
		"categories": groups(Setup.GROUPS.keys().find(category))
		"standard":
			draft.clear()
			groups(IDS.size())
		"apply":
			var previous = saved()
			game.save_data.set_value("abstimmung",base().id,draft.duplicate())
			if not game.persist():
				game.save_data.set_value("abstimmung",base().id,previous)
				return
			leave_tunnel()
			inspection.release()
			game.select_car(base().id)
			game.reset_race()
			game.show_garage()
			ui.select(1)
		"cancel":
			restore()
			overview(1)
		"garage_home":
			bench.running = false
			if testing_draft:
				testing_draft = false
				fields()
			else: overview(2)
		"livery":
			inspection.release()
			game.next_livery()
			overview(7)
		"test_draft":
			testing_draft = true
			dyno()
		"dyno": dyno()
		"axis":
			chart.crank = not chart.crank
			dashboard.values[1].text = "Motor" if chart.crank else "Rolle"
			chart.previous = previous_motor if chart.crank else previous_roller
			update_display()
		"run":
			load_comparison()
			bench.start(preview)
			update_display()
			dashboard.panel.reset_size()
		_:
			if id in ["minus/air_speed","plus/air_speed"]:
				set_speed(wind_speed+(-5 if id.begins_with("minus") else 5))
			elif id.begins_with("minus/") or id.begins_with("plus/"):
				change(id.get_slice("/",1),-1 if id.begins_with("minus/") else 1)
			elif page in ["fields","wind"] and Setup.FIELDS.has(id): change(id,1)

func key(code):
	if code==KEY_K: action("listen_draft")
	if code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		if page=="": game.switch_car(-1 if code in [KEY_LEFT,KEY_A] else 1)
		elif page=="sprint" and ui.selected==1: action("sprint_surface")
		elif page in ["fields","wind"]:
			var id = ui.buttons[ui.selected].get_meta("action")
			if id=="air_speed": set_speed(wind_speed+(-5 if code in [KEY_LEFT,KEY_A] else 5))
			elif id=="flow_mode": action(id)
			elif id=="preset":
				if code in [KEY_LEFT,KEY_A]: preset = posmod(preset-2,PRESETS.size())
				action("preset")
			elif Setup.FIELDS.has(id): change(id,-1 if code in [KEY_LEFT,KEY_A] else 1)
	elif code in [KEY_UP,KEY_W]: ui.select(ui.selected-1)
	elif code in [KEY_DOWN,KEY_S]: ui.select(ui.selected+1)
	elif code in [KEY_ENTER,KEY_KP_ENTER]: ui.confirm()
	elif code==KEY_ESCAPE:
		match page:
			"fields","wind": action("categories")
			"sprint": action("sprint_back")
			"groups": action("cancel")
			"dyno": action("garage_home")
			_: game.menu_action("main")

func sprint_page(selected=0):
	page = "sprint"
	inspection.opening = false
	dashboard.present("Beschleunigung","Entwurf" if sprint_return else "Messung",
		[["sprint_run","Messlauf starten"],["sprint_surface","Untergrund","Schotter" if gravel else "Asphalt"],["sprint_back","Zurück"]],selected,preview)
	sprint = Sprint.new()
	dashboard.stack.add_child(sprint)
	dashboard.stack.move_child(sprint,3)
	readout = ui.label(dashboard.stack,"Bereit   ·   Vollgas aus dem Stand\nEbene Strecke   /   Automatik   /   8× Zeitraffer",15,ui.LIGHT)
	dashboard.stack.move_child(readout,4)
	dashboard.panel.reset_size()

func wind():
	page = "wind"
	inspection.release()
	preview = Setup.build(base(),draft)
	Wheels.fit(game.model,preview)
	tunnel = Tunnel.new()
	game.add_child(tunnel)
	tunnel.speed = wind_speed
	tunnel.start(game,preview)
	var entries = [["air_speed","Windtempo","",true,true]]
	for key in Setup.GROUPS[category]:
		entries.append([key,Setup.FIELDS[key].name,"",true,true])
	entries.append_array([["flow_mode","Strömung"],["apply","Übernehmen"],["categories","Zur Abstimmung"]])
	dashboard.present("Windkanal","Aerodynamik",entries,0,preview)
	var stack = dashboard.stack
	tunnel.slider = HSlider.new()
	tunnel.slider.max_value = 400
	tunnel.slider.value = wind_speed
	tunnel.slider.focus_mode = Control.FOCUS_NONE
	tunnel.slider.custom_minimum_size.y = 25
	stack.add_child(tunnel.slider)
	stack.move_child(tunnel.slider,4)
	tunnel.slider.value_changed.connect(set_speed)
	tunnel.gauge = Tunnel.Gauge.new()
	stack.add_child(tunnel.gauge)
	stack.move_child(tunnel.gauge,9)
	tunnel.forces_label = ui.label(stack,"",16,ui.LIGHT)
	stack.move_child(tunnel.forces_label,10)
	dashboard.bottom.text = "0 – 400 km/h    /    Maus ziehen   Drehen    /    Esc   Zur Abstimmung"
	refresh_wind()
	dashboard.panel.reset_size()

func set_speed(value):
	wind_speed = clampi(int(value),0,400)
	tunnel.slider.set_value_no_signal(wind_speed)
	tunnel.speed = wind_speed
	refresh_wind()

func refresh_wind():
	for i in 4:
		var b = ui.buttons[i]
		var key = b.get_meta("action")
		var n = draft.get(key,0)
		dashboard.values[i].text = "%d km/h"%wind_speed if i==0 else Setup.display(base(),draft,key)
		b.get_parent().get_child(1).disabled = wind_speed<=0 if i==0 else n<=Setup.minimum(base(),key)
		b.get_parent().get_child(2).disabled = wind_speed>=400 if i==0 else n>=Setup.maximum(base(),key)
	dashboard.values[4].text = ["Bahnen + Rauch","Nur Bahnen","Nur Rauch"][tunnel.mode]
	dashboard.comparison.visible = true
	dashboard.comparison.text = "STRÖMUNGSABRISS" if tunnel.aero.wing_angle>17. or tunnel.aero.diffuser_angle>11. else "WINDKANAL    /    %.0f km/h"%wind_speed
	tunnel.refresh()

func leave_tunnel():
	if tunnel:
		tunnel.finish(game)
		tunnel = null
