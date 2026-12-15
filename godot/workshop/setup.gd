extends RefCounted
## Schrittweiten beziehen sich auf die SI-Werte der unveränderten Fahrzeugdaten.
const Transmission = preload("res://workshop/transmission.gd")
const Power = preload("res://workshop/power_unit.gd")
const RIMS = ["Werk","Rallye · Weiß","Sprint · Bronze","Sport · Graphit","Cross · Silber"]
const TIRES = ["Allround","Schotter","Asphalt","Regen","Schnee","Schlamm"]
const GROUPS = {
	"Fahrwerk": ["springFront","springRear","arbFront","arbRear","dampingRatio"],
	"Dämpfer und Höhe": ["rideHeight","bumpFront","reboundFront","bumpRear","reboundRear"],
	"Motorwechsel": ["cylinders","displacement","charger","flatplane"],
	"Motorkennlinie": ["boostBar","cam","ignition","limiter"],
	"Räder und Reifen": ["rim","rimInch","compound"],
	"Achsgeometrie": ["toeFront","toeRear","rearSteer"],
	"Bremsen und Antrieb": ["brakeFront","finalDrive","diffLockFront","centerLock","diffLockRear"],
	"Getriebe": ["finalDrive","ratio1","ratio2","ratio3","ratio4","ratio5","ratio6","traction"],
	"Windkanal": ["wingTrim","splitterTrim","diffuserTrim"],
}
const FIELDS = {
	"rearSteer": {"name":"Hinterachslenkung","step":.02,"min":-5,"max":5,"scale":100,"unit":"%","help":"Anteil des vorderen Lenkwinkels. Gegenlenken macht den Wagen agiler, Mitlenken stabilisiert ihn."},
	"traction": {"name":"Traktionskontrolle","step":.1,"min":0,"max":10,"scale":100,"unit":"%","help":"Reduziert bei Schlupf das Antriebsmoment. Höhere Werte greifen früher ein."},
	"wingTrim": {"name":"Heckflügel","step":1,"min":0,"max":26,"scale":1,"unit":"°","help":"Ab 17° kann die Strömung abreißen."},
	"splitterTrim": {"name":"Frontsplitter","step":.005,"min":0,"max":36,"scale":1000,"unit":"mm","help":"Überstand der Frontlippe."},
	"diffuserTrim": {"name":"Diffusor","step":1,"min":0,"max":19,"scale":1,"unit":"°","help":"Ab 11° nimmt die Wirkung wieder ab."},
	"ratio1": {"name":"1. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"ratio2": {"name":"2. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"ratio3": {"name":"3. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"ratio4": {"name":"4. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"ratio5": {"name":"5. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"ratio6": {"name":"6. Gang","step":.01,"scale":1,"unit":"","help":"Kürzer mit größerer Zahl. Umschalt ändert in Zehnteln."},
	"flatplane": {"name":"V8-Kurbelwelle","step":1,"min":0,"max":1,"scale":1,"unit":"","help":"Crossplane lässt die beiden Abgasstränge ungleichmäßig pulsieren. Flatplane wechselt gleichmäßig zwischen den Bänken."},
	"cylinders": {"name":"Zylinder","step":1,"min":2,"max":16,"scale":1,"unit":"","help":"Bis sechs Zylinder in Reihe, darüber als V-Motor. Mehr Zylinder erhöhen Masse und Trägheit."},
	"displacement": {"name":"Hubraum","step":0.1,"min":5,"max":100,"scale":1,"unit":"l","help":"Mehr Volumen liefert mehr Drehmoment. Große Einzelzylinder senken die Nenndrehzahl. Umschalt + Pfeil für ganze Liter."},
	"charger": {"name":"Aufladung","step":1,"min":0,"max":18,"scale":1,"unit":"","help":""},
	"boostBar": {"name":"Ladedruck","step":0.1,"min":0,"max":25,"scale":1,"unit":"bar","help":"Zielwert über Umgebungsdruck. Der tatsächliche Druck hängt vom Lader und der Drehzahl ab."},
	"cam": {"name":"Einlassnockenwelle","step":2,"min":-5,"max":5,"scale":1,"unit":"°","help":"Früher (+) bringt mehr Durchzug unten, später (−) begünstigt hohe Drehzahlen."},
	"ignition": {"name":"Zündwinkel","step":1,"min":-6,"max":6,"scale":1,"unit":"°","help":"Versatz zur Grundkennlinie. Zu frühe und zu späte Zündung kosten Drehmoment."},
	"limiter": {"name":"Drehzahlgrenze","step":100,"min":-8,"max":8,"scale":1,"unit":"1/min","help":"Schaltpunkte folgen dem Begrenzer. Mehr Drehzahl lohnt nur, wenn der Motor oben noch Leistung liefert."},
	"rim": {"name":"Felge","step":1,"min":0,"max":4,"scale":1,"unit":"","help":"Speichen, Lack und Rotationsträgheit ändern sich. Leichte Räder beschleunigen schneller."},
	"rimInch": {"name":"Felgengröße","step":1,"min":0,"max":4,"scale":1,"unit":"","help":"Größere Felge, flachere Flanke bei gleichem Abrollumfang. Ändert Radträgheit und Schräglauf."},
	"compound": {"name":"Reifen","step":1,"min":0,"max":5,"scale":1,"unit":"","help":"Belag und Wetter bestimmen, welche Mischung die meiste Kraft überträgt."},
	"rideHeight": {"name":"Fahrzeughöhe","step":0.005,"min":-6,"max":8,"scale":1000,"unit":"mm","help":"Mehr Höhe hebt Karosserie und Schwerpunkt. Mehr Einfederweg, weniger Ausfederweg."},
	"bumpFront": {"name":"Druckstufe vorne","step":0.05,"min":-8,"max":10,"scale":100,"unit":"%","help":"Dämpfung beim Einfedern auf Bodenwellen. 100 % entspricht der gewählten Aufbaudämpfung."},
	"reboundFront": {"name":"Zugstufe vorne","step":0.05,"min":-8,"max":10,"scale":100,"unit":"%","help":"Dämpfung beim Ausfedern hinter Kuppen. 100 % entspricht der gewählten Aufbaudämpfung."},
	"bumpRear": {"name":"Druckstufe hinten","step":0.05,"min":-8,"max":10,"scale":100,"unit":"%","help":"Dämpfung beim Einfedern auf Bodenwellen. 100 % entspricht der gewählten Aufbaudämpfung."},
	"reboundRear": {"name":"Zugstufe hinten","step":0.05,"min":-8,"max":10,"scale":100,"unit":"%","help":"Dämpfung beim Ausfedern hinter Kuppen. 100 % entspricht der gewählten Aufbaudämpfung."},

	"toeFront": {
		"name":"Spur vorne", "step":0.05, "min":-6, "max":6, "scale":1, "unit":"°",
		"help":"Winkel je Rad. Bei positiver Vorspur zeigen die Vorderräder leicht zueinander."
	},
	"toeRear": {
		"name":"Spur hinten", "step":0.05, "min":-6, "max":6, "scale":1, "unit":"°",
		"help":"Positive Vorspur richtet die Hinterräder nach innen. Sie beeinflusst Seitenführung und Geradeauslauf."
	},
	"springFront": {
		"name":"Radfederrate vorne", "step":2000, "min":-5, "max":6, "scale":0.001, "unit":"N/mm",
		"help":"Härtere Vorderfedern verringern das Eintauchen und erhöhen die Wanksteifigkeit vorne."
	},
	"springRear": {
		"name":"Radfederrate hinten", "step":2000, "min":-5, "max":6, "scale":0.001, "unit":"N/mm",
		"help":"Härtere Hinterfedern erhöhen den hinteren Anteil am elastischen Radlasttransfer."
	},
	"arbFront": {
		"name":"Stabilisator vorne", "step":1000, "min":-6, "max":9, "scale":0.001, "unit":"kNm/rad",
		"help":"Ein steiferer Stabilisator verlagert in Kurven mehr Radlast zwischen den Vorderrädern."
	},
	"arbRear": {
		"name":"Stabilisator hinten", "step":1000, "min":-3, "max":9, "scale":0.001, "unit":"kNm/rad",
		"help":"Mehr hintere Wanksteifigkeit kann das Eindrehen erleichtern."
	},
	"dampingRatio": {
		"name":"Aufbaudämpfung", "step":0.05, "min":-4, "max":5, "scale":100, "unit":"%",
		"help":"Höhere Dämpfung bremst die Nick- und Wankbewegung nach einem Lastwechsel."
	},
	"brakeFront": {
		"name":"Bremskraft vorne", "step":0.01, "min":-12, "max":8, "scale":100, "unit":"%",
		"help":"Mehr Bremsmoment vorne entlastet die Hinterradbremsen. Die Vorderräder blockieren eher."
	},
	"finalDrive": {
		"name":"Achsübersetzung", "step":0.1, "min":2., "max":7.5, "scale":1, "unit":": 1",
		"help":"Ein größerer Wert erhöht das Radmoment und senkt die Geschwindigkeit je Gang."
	},
	"diffLockFront": {
		"name":"Sperrwirkung vorne", "step":0.05, "min":-10, "max":10, "scale":100, "unit":"%",
		"help":"Die Sperre überträgt Moment vom schneller zum langsamer drehenden Vorderrad."
	},
	"centerLock": {
		"name":"Sperrwirkung Mitte", "step":0.05, "min":-10, "max":6, "scale":100, "unit":"%",
		"help":"Die Mittelsperre gleicht Drehzahldifferenzen zwischen Vorder- und Hinterachse aus."
	},
	"diffLockRear": {
		"name":"Sperrwirkung hinten", "step":0.05, "min":-10, "max":8, "scale":100, "unit":"%",
		"help":"Mehr Sperrwirkung koppelt die Hinterräder unter Antriebsmoment stärker."
	},
}

static func available(base, key):
	if key=="rearSteer": return base.has(key)
	if key in Transmission.KEYS: return Transmission.KEYS.find(key)<base.gears.size()
	if key in ["centerLock","diffLockRear"]: return base.frontDriveShare < 1
	return FIELDS.has(key)

static func origin(base,key):
	if key in Transmission.KEYS: return base.gears[Transmission.KEYS.find(key)]
	if key.ends_with("Trim"): return base.aero[key.trim_suffix("Trim")]
	if key in ["bumpFront","bumpRear","reboundFront","reboundRear"]: return 1.0
	return base.get(key,0.0)

static func maximum(base,key,steps={}):
	if key in ["rearSteer","traction","charger"]: return FIELDS[key].max-roundi(origin(base,key)/FIELDS[key].step)
	if key in Transmission.KEYS: return Transmission.limits(base,steps,Transmission.KEYS.find(key)).y
	if key=="finalDrive": return floori((7.5-base.finalDrive)*10.+.0001)
	if key.ends_with("Trim"): return FIELDS[key].max-roundi(origin(base,key)/FIELDS[key].step)
	var last = FIELDS[key].max
	if key=="cylinders": return last-int(base.cylinders)
	if key=="displacement": return last-roundi(base.displacement*10)
	if key=="boostBar": return last-roundi(base.boostBar*10)
	return last

static func minimum(base, key,steps={}):
	if key=="charger" and base.has(key): return 1-int(base.charger)
	if key in ["rearSteer","traction"]: return FIELDS[key].min-roundi(origin(base,key)/FIELDS[key].step)
	if key in Transmission.KEYS: return Transmission.limits(base,steps,Transmission.KEYS.find(key)).x
	if key=="finalDrive": return ceili((2.-base.finalDrive)*10.-.0001)
	if key.ends_with("Trim"): return -roundi(origin(base,key)/FIELDS[key].step)
	if key=="cylinders": return 2-int(base.cylinders)
	if key=="displacement": return 5-roundi(base.displacement*10)
	if key=="boostBar": return -roundi(base.boostBar*10)
	if key.begins_with("diffLock") or key == "centerLock":
		return maxi(FIELDS[key].min,ceili(-base[key]/FIELDS[key].step-0.00001))
	return FIELDS[key].min

static func clean(base, raw):
	var settings = {}
	if not raw is Dictionary: return settings
	for key in FIELDS:
		if not available(base,key): continue
		var value = raw.get(key,0)
		if typeof(value) != TYPE_INT: continue
		var steps = clampi(value,minimum(base,key,settings),maximum(base,key,settings))
		if steps != 0: settings[key] = steps
	if int(base.cylinders)+settings.get("cylinders",0)!=8: settings.erase("flatplane")
	return settings

static func value(base, steps, key):
	if key in ["traction","rearSteer"]:
		var step = FIELDS[key].step
		return (roundi(origin(base,key)/step)+steps.get(key,0))*step
	return origin(base,key)+steps.get(key,0)*FIELDS[key].step

static func display(base, steps, key):
	var v = value(base,steps,key)
	if key in Transmission.KEYS: return String.num(v,3).replace(".",",")
	match key:
		"rearSteer":
			if is_zero_approx(v): return "Aus"
			return "%s  %.0f %%" % ["Mitlenken" if v>0 else "Gegenlenken",absf(v)*100.]
		"traction": if v==0: return "Aus"
		"flatplane": return "Flatplane" if v else "Crossplane"
		"charger": return Power.TYPES[int(v)]
		"rim": return RIMS[int(v)]
		"compound": return TIRES[int(v)]
		"rimInch": return "Werk" if v==0 else "%d Zoll" % (14+v)
		"limiter": return "%d 1/min" % build(base,steps).maxRpm
		"boostBar":
			if not Power.forced(build(base,steps)): return "Sauger"
		"cylinders": return ("R" if v<=6 else "V")+str(int(v))
	var field = FIELDS[key]
	var number = String.num(value(base,steps,key)*field.scale,2 if key in ["finalDrive","toeFront","toeRear"] else (1 if key in ["boostBar","displacement"] else 0))
	return number.replace(".",",")+" "+field.unit

static func build(base, raw):
	var steps = clean(base,raw)
	var s = base.duplicate(true)
	if steps.is_empty(): return s
	for key in steps:
		if key in Transmission.KEYS:
			s.gears[Transmission.KEYS.find(key)] = value(base,steps,key)
		elif key.ends_with("Trim"):
			s[key] = steps[key]*FIELDS[key].step
		else: s[key] = value(base,steps,key)
	Power.apply(s,base,steps)
	s.maxSpeed *= base.finalDrive/s.finalDrive*s.maxRpm/base.maxRpm*base.gears[-1]/s.gears[-1]
	var height = s.get("rideHeight",0.)
	s.cgHeight += height
	s.bumpTravel += height
	s.droopTravel -= height
	if steps.has("rim") or steps.has("rimInch"):
		var size = int(s.get("rimInch",0))
		var delta = size-2 if size else 0
		s.wheelInertia *= [1.,1.04,.89,.95,1.08][int(s.get("rim",0))]+delta*.045
		s.peakSlipAngleFront *= 1-delta*.035
		s.peakSlipAngleRear *= 1-delta*.035
	return s
