extends SceneTree
## Prüft die Wechsel zwischen Menü, Werkstatt und Rennbetrieb mit eigenem Spielstand.
var failed = false

func check(ok,label):
	if not ok: failed = true
	print(("OK  " if ok else "FEHLER  ")+label)

func _initialize():
	call_deferred("run")

func run():
	var game = load("res://main.tscn").instantiate()
	var path = OS.get_temp_dir().path_join("rallye-fahrer-%d.cfg"%OS.get_process_id())
	game.save_path = path
	root.add_child(game)
	game.set_process(false)
	game.set_physics_process(false)
	var hero = game.menu_film.pilot
	check(hero and hero.is_visible_in_tree() and hero.get_parent()==game.menu_film.hero.find_child("Body"),"Fahrer im Menüwagen")
	var wrist = hero.bone("LeftHand")
	var before = hero.skeleton.get_bone_global_pose(wrist).origin
	hero.steer(.26,1.)
	check(before.distance_to(hero.skeleton.get_bone_global_pose(wrist).origin)>6.,"Hand folgt dem Lenkeinschlag")
	await game.menu_action("garage")
	var walker = game.walker
	check(walker.is_visible_in_tree() and not game.pilot.visible and not hero.is_visible_in_tree(),"Nur der Rundgang ist sichtbar")
	var last = walker.position
	var start = walker.distance
	var safe = true
	var wrapped = false
	var ankle = walker.bone("LeftFoot")
	var foot = walker.skeleton.get_bone_global_pose(ankle).origin
	var stride = 0.
	for i in 60*25:
		walker.advance(1./60)
		var p = walker.position
		var inside_lift = absf(p.x)<3.8 and absf(p.z)<1.5
		var inside_cart = absf(p.x-1.74)<1.1 and absf(p.z+2.52)<.87
		safe = safe and not inside_lift and not inside_cart and last.distance_to(p)<.03
		if walker.distance<start: wrapped = true
		last = p
		stride = maxf(stride,foot.distance_to(walker.skeleton.get_bone_global_pose(ankle).origin))
	check(safe and wrapped and walker.distance!=start,"Rundgang ohne Sprünge durch den freien Gang")
	check(walker.player.is_playing() and stride>30.,"Gehzyklus bewegt die Füße")
	game.switch_car(1)
	check(not game.pilot and game.walker==walker,"Kompaktwagen bleibt unverändert")
	game.switch_car(-1)
	game.menu_action("quick/aero")
	check(not walker.is_visible_in_tree(),"Werkstattfigur bleibt außerhalb des Windkanals")
	game.handle_key(KEY_ESCAPE)
	game.start_race()
	game.get_node("Sound").muted = true
	game.camera_mode = 2
	game._process(1./60)
	check(game.pilot.in_cockpit and game.pilot.visible and not walker.is_visible_in_tree(),"Cockpit mit freier Sicht")
	game.camera_mode = 0
	game._process(1./60)
	check(not game.pilot.in_cockpit and game.pilot.visible and game.pilot.skeleton.get_bone_pose_scale(game.pilot.neck).is_equal_approx(Vector3.ONE),"Außenkamera mit vollständiger Figur")
	game.queue_free()
	await process_frame
	await process_frame
	if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	quit(1 if failed else 0)
