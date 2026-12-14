extends RefCounted
const Aero = preload("res://workshop/aerodynamics.gd")
const Power = preload("res://workshop/power_unit.gd")
const KEYS = ["ratio1","ratio2","ratio3","ratio4","ratio5","ratio6"]

static func speed(s,gear):
	return TAU*s.tireRadius*s.maxRpm*.06/(s.finalDrive*s.gears[gear])

# Auch bei alten oder bearbeiteten Spielständen bleibt Platz für jeden Folgegang.
static func limits(base,steps,i):
	var lo = .43 + .06*(base.gears.size()-1-i)
	var hi = 5.5
	if i>0: hi = base.gears[i-1]+steps.get(KEYS[i-1],0)*.01-.05
	return Vector2i(ceili((lo-base.gears[i])*100.-.0001),floori((hi-base.gears[i])*100.+.0001))

static func fit(s,base,draft):
	# Auf ebener Straße die Leistungsgrenze einschließlich Rollwiderstand suchen.
	var air = Aero.new(s)
	var peak = Power.peaks(s)
	var low = 0.
	var high = 180.
	for i in 22:
		var v = (high+low)*.5
		var force = air.loads(v)
		if v*(force.z+.015*(9.81*s.mass+force.x+force.y)) < peak.x*1000.*s.driveEfficiency:
			low = v
		else: high = v
	var top = TAU*s.tireRadius*peak.y/(60.*high)
	var axle = clampf(top/.9,2.2,6.6)
	draft.finalDrive = roundi((axle-base.finalDrive)*10.)
	axle = base.finalDrive + draft.finalDrive*.1
	# Kurzer erster Gang für schwache Motoren, engere Sprünge oben.
	var first = clampf(1.25*s.mass*9.81*s.tireRadius/(peak.z*s.driveEfficiency),top*3.1,top*5.2)
	first = minf(first,5.4*axle)
	# Mit niedriger Nenndrehzahl muss der vorletzte Gang rechtzeitig
	# den Schaltpunkt erreichen, auch bei hohem Luftwiderstand.
	var penultimate = top*s.shiftUpRpm/(peak.y*.93)
	for i in base.gears.size():
		var f = float(i)/(base.gears.size()-1)
		var ratio = first*pow(top/first,1.-pow(1.-f,1.32))/axle
		if i==base.gears.size()-2: ratio = maxf(ratio,penultimate/axle)
		draft[KEYS[i]] = roundi((ratio-base.gears[i])*100.)
