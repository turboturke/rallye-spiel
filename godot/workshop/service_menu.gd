extends RefCounted
const Setup = preload("res://workshop/setup.gd")
const Power = Setup.Power
const Wheels = preload("res://workshop/wheel_set.gd")
const Dyno = preload("res://workshop/dyno.gd")
const Chart = preload("res://workshop/chart.gd")
const IDS = ["suspension","dampers","engine","tuning","wheels","alignment","drive_setup"]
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
	entries.append(["main","Zum Hauptmenü"])
	dashboard.present("Garage","Fahrzeug",entries,selected,game.car.spec,times)

func groups(selected = 0):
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
	if category=="Motorwechsel":
		var pack = PRESETS[(preset+1)%PRESETS.size()]
		entries.append(["preset","Nächstes Paket",("%s%d   /   %.1f l   ›" % ["R" if pack[0]<=6 else "V",pack[0],pack[1]]).replace(".",",")])
	for key in Setup.GROUPS[category]:
		if not Setup.available(base(),key) or (key=="flatplane" and preview.cylinders!=8): continue
		var n = draft.get(key,0)
		var enabled = key!="boostBar" or Power.forced(preview)
		entries.append([key,Setup.FIELDS[key].name,Setup.display(base(),draft,key),
			enabled and n>Setup.minimum(base(),key),enabled and n<Setup.maximum(base(),key)])
	if motor: entries.append(["test_draft","Entwurf auf dem Prüfstand testen"])
	if category in ["Motorwechsel","Motorkennlinie","Räder und Reifen","Dämpfer und Höhe"]:
		entries.append(["apply","Übernehmen"])
	entries.append(["categories","Zur Abstimmung"])
	dashboard.present(category,"Entwurf" if draft!=saved() else "Gespeichert",entries,selected,preview,"",motor)

func hint(id):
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
	if key=="displacement" and Input.is_key_pressed(KEY_SHIFT): direction *= 10
	var n = clampi(draft.get(key,0)+direction,Setup.minimum(base(),key),Setup.maximum(base(),key))
	if n!=0: draft[key] = n
	else: draft.erase(key)
	if key=="charger" and not base().turbo:
		if n<=1: draft.erase("boostBar")
		elif not draft.has("boostBar"): draft.boostBar=8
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
		fields()
		return
	match id:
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
			if id.begins_with("minus/") or id.begins_with("plus/"):
				change(id.get_slice("/",1),-1 if id.begins_with("minus/") else 1)
			elif page=="fields" and Setup.FIELDS.has(id): change(id,1)

func key(code):
	if code==KEY_K: action("listen_draft")
	if code in [KEY_LEFT,KEY_RIGHT,KEY_A,KEY_D]:
		if page=="": game.switch_car(-1 if code in [KEY_LEFT,KEY_A] else 1)
		elif page=="fields":
			var id = ui.buttons[ui.selected].get_meta("action")
			if id=="preset":
				if code in [KEY_LEFT,KEY_A]: preset = posmod(preset-2,PRESETS.size())
				action("preset")
			elif Setup.FIELDS.has(id): change(id,-1 if code in [KEY_LEFT,KEY_A] else 1)
	elif code in [KEY_UP,KEY_W]: ui.select(ui.selected-1)
	elif code in [KEY_DOWN,KEY_S]: ui.select(ui.selected+1)
	elif code in [KEY_ENTER,KEY_KP_ENTER]: ui.confirm()
	elif code==KEY_ESCAPE:
		match page:
			"fields": action("categories")
			"groups": action("cancel")
			"dyno": action("garage_home")
			_: game.menu_action("main")
