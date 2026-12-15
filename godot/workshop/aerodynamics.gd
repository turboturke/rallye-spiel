extends RefCounted
## Quasistationäres Längsmodell. Alle Flächen enthalten bereits den Kraftbeiwert.
## Positives Vorzeichen für Abtrieb. Die Achsanteile folgen aus dem Momentengleichgewicht.
const HALF_RHO = 1.225 / 2.0
const EFFICIENCY = .78
var front_area: float
var rear_area: float
var drag_area: float
var wing_angle: float
var diffuser_angle: float
var splitter: float

func _init(s):
	var data = s.aero
	wing_angle = data.wing + s.get("wingTrim",0.)
	diffuser_angle = data.diffuser + s.get("diffuserTrim",0.)
	splitter = data.splitter + s.get("splitterTrim",0.)
	var span = data.span
	var wing_area = span * data.chord
	var aspect = span * span / wing_area
	var slope = TAU / (1. + 2. / (EFFICIENCY*aspect))
	var cl = lift(wing_angle,slope)
	var stock_cl = lift(data.wing,slope)
	var floor_effect = 1. - clampf(s.get("rideHeight",0.)*4.,-.22,.24)
	var nose = splitter * span * .95 * floor_effect
	var floor_load = diffuser(diffuser_angle) * span * floor_effect
	var tail = cl * wing_area
	# Splitter und Flügel liegen außerhalb des Radstands, Unterboden dazwischen.
	var moment = nose*(s.cgToFront+.42) - tail*(s.cgToRear+.27) - floor_load*s.cgToRear*.28
	var total = nose+tail+floor_load
	front_area = (moment + total*s.cgToRear) / s.wheelbase
	rear_area = total - front_area
	# Werkswiderstand enthält die Serienanbauten bereits.
	var induced = (cl*cl-stock_cl*stock_cl)*wing_area/(PI*aspect*EFFICIENCY)
	var profile = .18*wing_area*(sin(deg_to_rad(wing_angle))-sin(deg_to_rad(data.wing)))
	drag_area = s.dragCoeff/HALF_RHO + induced + profile + .19*span*(splitter-data.splitter) \
		+ .00018*(diffuser_angle*diffuser_angle-data.diffuser*data.diffuser)

static func lift(angle,slope):
	return slope*deg_to_rad(minf(angle,17.))*(1.-.34*smoothstep(17.,26.,angle))

static func diffuser(angle):
	return .016*minf(angle,11.)*(1.-.55*smoothstep(11.,19.,angle))

func loads(speed):
	var q = HALF_RHO * speed * speed
	return Vector3(front_area,rear_area,drag_area)*q
