extends "res://workshop/engine_bay.gd"
## Eigener Motorraum für den Futuro. Der gemeinsame Aufbau setzt danach
## die Lader des gewählten Motors ein und bündelt wiederholte Bauteile.
func engine(cylinders=12,charger=18):
	bay.name = "Nebula"
	finish("ceramic","141522",.59,.23)
	finish("violet","392a56",.65,.29)
	finish("gold","b17f4b",.73,.29)
	for pair in [["cyan","49edff"],["pink","ff2886"]]:
		finish(pair[0],pair[1],.13,.27)
		var m = paint[pair[0]]
		m.emission_enabled = true
		m.emission = m.albedo_color
		m.emission_energy_multiplier = 2.
	box(Vector3(0,-.045,0),Vector3(1.76,.08,1.39),"shadow")
	box(Vector3(0,.15,-.622),Vector3(1.64,.42,.06),"ceramic")
	cover(Vector3(0,.075,-.092),1.09,.66,.185,.06,"darksteel")
	# Sechs Ansaugkanäle je Zylinderbank unter zwei beleuchteten Deckeln.
	for side in [-1,1]:
		var color = "cyan" if side<0 else "pink"
		cover(Vector3(.70*side,.012,0),.262,1.26,.152,.051,"ceramic")
		round_part(Vector3(.68*side,.196,-.42),.108,.069,"violet")
		round_part(Vector3(.68*side,.233,-.42),.082,.012,color)
		round_part(Vector3(.68*side,.249,-.42),.068,.022,"ceramic")
		bolt(Vector3(.68*side,.268,-.42),.023)
		cover(Vector3(side*.354,.246,-.107),.32,.71,.10,.045,"violet")
		box(Vector3(.511*side,.34,-.11),Vector3(.013,.015,.61),color)
		for j in 6:
			var z = -.36+j*.102
			hose([Vector3(side*.11,.357,z),Vector3(side*.206,.396,z),Vector3(side*.316,.391,z),Vector3(side*.415,.34,z)],.031,"aluminium")
			box(Vector3(.333*side,.403,z),Vector3(.023,.016,.051),"gold")
			bolt(Vector3(side*.457,.346,z),.009)
		hose([Vector3(.67*side,.173,-.26),Vector3(.656*side,.303,.048),Vector3(.57*side,.301,.349),Vector3(.337*side,.232,.40)],.041,"rubber",true)
		hose([Vector3(.744*side,.176,-.266),Vector3(.731*side,.268,.11),Vector3(.61*side,.249,.46)],.011,color)
		for j in 10: box(Vector3(.67*side,.17,-.223+j*.055),Vector3(.17,.015,.021),"steel")
	cover(Vector3(0,.253,-.104),.317,.792,.174,.042,"ceramic")
	for side in [-1,1]:
		box(Vector3(.137*side,.427,-.094),Vector3(.009,.009,.666),"pink")
		for j in 5: bolt(Vector3(.106*side,.427,-.43+j*.166),.009)
	for j in 9:
		box(Vector3(0,.43,-.409+.018*j),Vector3(.153,.011,.009),"steel")
	for j in 5:
		box(Vector3(0,.434,.084+j*.027),Vector3(.154-.017*j,.018,.012),"cyan")
	var badge = Label3D.new()
	badge.text = "NEBULA\nXR-4000"
	badge.font_size = 82
	badge.pixel_size = .00055
	badge.outline_size = 0
	badge.position = Vector3(0,.436,-.106)
	badge.rotation.x = -PI*.5
	bay.add_child(badge)
	box(Vector3(0,.108,.572),Vector3(1.51,.231,.068),"ceramic")
	for i in 58:
		box(Vector3((i-28.5)*.024,.221,.572),Vector3(.009,.015,.063),"zinc")
	box(Vector3(0,.204,.61),Vector3(1.45,.012,.014),"pink")
