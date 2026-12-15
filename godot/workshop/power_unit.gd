extends RefCounted
## Mitteldruckmodell für Viertakter. Kalibrierwerte sind Spielannahmen, keine Messdaten.
const TYPES = ["Werk","Saugmotor","Abgasturbo","Twin-Scroll","VTG-Turbo","Biturbo parallel",
	"Biturbo sequenziell","Zweistufig in Reihe","Roots-Kompressor","Schraubenlader","Radialkompressor",
	"Twincharger","Turbo + E-Booster","E-Turbo","E-Kompressor","Druckwellenlader","G-Lader","Triturbosystem","Quad-Turbo"]
const DESCRIPTION = [
	"Originale Aufladung und Leistungskennlinie des Fahrzeugs.",
	"Direkte Gasannahme. Die Zylinder füllen sich ohne zusätzlichen Ladedruck.",
	"Abgas treibt die Turbine. Viel Schub, sobald der Lader auf Drehzahl kommt.",
	"Getrennte Abgaskanäle nutzen die Druckpulse bei niedriger Drehzahl.",
	"Verstellbare Leitschaufeln für frühes Ansprechen über ein breites Drehzahlband.",
	"Zwei kleinere, parallel arbeitende Lader teilen den Luftstrom.",
	"Ein kleiner Lader spricht früh an. Der zweite steigt bei höherer Drehzahl ein.",
	"Zwei Verdichter hintereinander liefern hohen Druck im mittleren Drehzahlbereich.",
	"Riemenantrieb mit frühem Schub. Der Leistungsbedarf steigt mit dem Druck.",
	"Innere Verdichtung senkt die Antriebsverluste gegenüber dem Roots-Gebläse.",
	"Mechanischer Antrieb. Der Druck steigt stark mit der Drehzahl.",
	"Unten arbeitet der Kompressor, oben übernimmt der Abgasturbo.",
	"Ein elektrischer Zusatzverdichter überbrückt das Turboloch.",
	"Ein Elektromotor beschleunigt die Welle des Abgasturbos.",
	"Sofortiger Druck. Bei hohem Luftbedarf begrenzt die elektrische Leistung den Schub.",
	"Abgasdruckwellen verdichten die Luft direkt. Kräftige Mitte, begrenzter Durchsatz.",
	"Ein riemengetriebener Spirallader baut früh Druck auf.",
	"Kleiner Vorlader mit zwei weiteren Turbos für hohen Durchsatz.",
	"Zwei Laderpaare arbeiten gestaffelt. Hoher Luftdurchsatz bei hoher Drehzahl."]
# Start und Ende des Druckanstiegs, Druckabfall oben, Ansprechzeit in s, mechanischer Verlust je bar.
const MAP = [
	[],[0,1,0,.06,0],[.22,.58,.13,.43,0],[.17,.49,.14,.29,0],[.11,.42,.18,.22,0],
	[.19,.51,.07,.30,0],[.11,.36,.07,.23,0],[.12,.42,.09,.33,0],[0,.26,.27,.04,.16],
	[0,.31,.11,.04,.11],[0,1,0,.045,.10],[.10,.38,.09,.10,.13],[.05,.36,.12,.08,0],
	[.08,.40,.06,.12,0],[0,.2,.65,.065,.08],[.06,.38,.31,.095,.04],[.03,.39,.2,.055,.12],
	[.12,.40,.04,.26,0],[.18,.45,.02,.31,0]]
const KEYS = ["cylinders","displacement","charger","boostBar","cam","ignition","limiter"]
const PS = 1.3596216

static func mode(s):
	return int(s.get("charger",0))

static func forced(s):
	return s.turbo if mode(s)==0 else mode(s)!=1

static func is_nebula(s):
	return s.id=="futuro" and s.has("engineName")

static func engine_name(s):
	if is_nebula(s): return "%s  ·  V%d  ·  %s" % [s.engineName,s.cylinders,TYPES[mode(s)]]
	var layout = "R" if s.cylinders<=6 else "V"
	return "%s%d  ·  %s l  ·  %s" % [layout,s.cylinders,("%.1f"%s.displacement).replace(".",","),
		("Turbo" if s.turbo else "Sauger") if mode(s)==0 else TYPES[mode(s)]]

static func pressure_fraction(kind, u):
	if kind==1: return 0.
	var row = MAP[kind]
	var amount = smoothstep(row[0],row[1],u)
	match kind:
		6,17,18:
			var split = .58 if kind==6 else (.46 if kind==17 else .67)
			amount *= .74+.26*smoothstep(split-.12,split+.08,u)
		7: amount = minf(1,amount*(1.16-.16*u))
		10: amount = minf(1.0,u*u)
		11,12: amount = maxf(.79,amount)
		13,14: amount = maxf(.65,amount)
	return amount*(1-row[2]*smoothstep(.72,1.05,u))

static func apply(s,base,steps):
	if not KEYS.any(func(k): return steps.has(k)): return
	var swapped = steps.has("displacement") or steps.has("cylinders")
	if swapped or steps.has("charger"): s.erase("engineName")
	var kind = mode(s)
	if kind==0: kind = 2 if base.turbo else 1
	var map = MAP[kind]
	var limit = base.maxRpm
	if swapped:
		# Bei ähnlicher Bohrung/Hub-Geometrie wächst der Hub mit der Kubikwurzel des Einzelhubraums.
		limit = roundi(clampf(7600*pow(.45*s.cylinders/s.displacement,1./3.),4100,10500)/100)*100
		s.idleRpm = clampf(limit*.135,750,1350)
		s.engineInertia = .032+.023*s.displacement+.005*s.cylinders
		s.engineBrake = 16.*s.displacement+1.4*s.cylinders
		var extra = (s.displacement-base.displacement)*23+(s.cylinders-base.cylinders)*4.5
		s.mass += extra
		s.inertia += extra*base.cgToFront*base.cgToFront
		s.pitchInertia += extra*base.cgToFront*base.cgToFront
	s.maxRpm = limit+s.get("limiter",0)
	s.shiftUpRpm = s.maxRpm * base.shiftUpRpm/base.maxRpm
	s.shiftDownRpm = s.maxRpm * base.shiftDownRpm/base.maxRpm
	s.launchRpm = s.maxRpm*base.launchRpm/base.maxRpm
	s.turbo = kind not in [1,8,9,10,14,15,16]
	if kind==1: s.boostBar = 0.0
	s.turboLag = base.turboLag if mode(s)==0 else map[3]
	s.baseBoost = 1.0/(1.0+s.boostBar*.85)
	if mode(s)==0 and not steps.has("boostBar"): s.baseBoost = base.baseBoost
	s.torqueCurve = []
	var factory = preload("res://scripts/car.gd").new(base)
	var revs = float(s.idleRpm)
	while true:
		var u = revs/limit
		var head = pressure_fraction(kind,u)
		var bar = head*s.boostBar
		var friction = map[4]*(1-smoothstep(.35,.68,u) if kind==11 else 1.)
		# Druck, Erwärmung und Antriebsarbeit der mechanischen Lader.
		var charge = (1+bar)/(1+.115*bar)-friction*bar
		var nm = 0.0
		if swapped:
			var filling = .72+.31*smoothstep(.05,.61,u)-.26*smoothstep(.70,1.14,u)
			var bmep = 12.1*filling*charge-.35*u*u
			nm = bmep*100*s.displacement/(2*TAU)
		else:
			var stock_bar = base.boostBar*pressure_fraction(int(base.get("charger",2)),u)
			var stock_charge = (1+stock_bar)/(1+.115*stock_bar)
			nm = factory.torque_at(revs)*charge/stock_charge
		var phase = s.get("cam",0)/10.
		var advance = s.get("ignition",0)
		var optimum = 1.8*u-.85*bar
		nm *= 1+phase*(.12-.24*smoothstep(.35,.86,u))-.018*phase*phase
		nm *= clampf(1-.0024*(pow(advance-optimum,2)-optimum*optimum),.70,1.04)
		nm *= 1-.22*smoothstep(1.,1.22,u)
		s.torqueCurve.append([revs,nm])
		if revs>=s.maxRpm: break
		revs = minf(revs+100,s.maxRpm)
	s.description = "%s · %.0f PS" % [engine_name(s),peaks(s).x*PS]

static func peaks(s):
	var top = Vector4.ZERO
	for point in s.torqueCurve:
		var power = point[0]*point[1]*TAU/60000.
		if power>top.x:
			top.x = power
			top.y = point[0]
		if point[1]>top.z:
			top.z = point[1]
			top.w = point[0]
	return top
