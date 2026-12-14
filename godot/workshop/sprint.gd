extends Control
## Gerade ohne Gefälle. Dieselben 240-Hz-Teilschritte wie im Rennen.
const Car = preload("res://scripts/car.gd")
const SURFACES = preload("res://assets/course.json").data.surfaces
const GAS = {"gas":1.,"brake":0.,"steer":0.,"handbrake":false}
const H = 1./Car.STEP_RATE
const MARKS = [50,100,160,200,300,400]
const GOLD = Color("#ffca30")
const CYAN = Color("#6fe5e0")
var driver
var road
var times = {}
var samples = PackedVector3Array()
var ticks = 0
var peak = 0.
var speed = 0.
var power = 0.
var power_sum = 0.
var running = false
var settled = false
var reference = 0.
var remainder = 0.

func _ready():
	custom_minimum_size = Vector2(394,184)
	mouse_filter = MOUSE_FILTER_IGNORE

func start(s,gravel):
	driver = Car.new(s)
	road = SURFACES.road if gravel else SURFACES.asphalt
	times.clear()
	samples.clear()
	ticks = 0
	peak = 0.
	speed = 0.
	power = 0.
	power_sum = 0.
	reference = 0.
	remainder = 0.
	running = true
	settled = false

func advance(dt):
	remainder += dt
	# Begrenztes Zeitbudget auch bei niedriger Bildrate.
	for i in mini(120,int(remainder/H)):
		if not running: break
		remainder -= H
		driver.update(H,GAS,road,Vector2.ZERO)
		var prev = speed
		speed = driver.speed/Car.SCALE*3.6
		peak = maxf(peak,speed)
		power_sum += maxf(0.,driver.engine_torque*driver.rpm*TAU/60000.)
		for mark in MARKS:
			if prev<mark and speed>=mark and not times.has(mark):
				times[mark] = H*(ticks+inverse_lerp(prev,speed,mark))
		ticks += 1
		if ticks%12==0:
			power = power_sum/12.
			power_sum = 0.
			samples.append(Vector3(ticks*H,speed,power))
		if ticks%(Car.STEP_RATE*5)==0:
			settled = absf(speed-reference)<.15 and driver.shift_timer<=0
			reference = speed
			running = not settled and ticks<180*Car.STEP_RATE
	queue_redraw()

func result(a,b):
	if not times.has(b): return "—"
	return ("%.2f s"%(times[b]-times.get(a,0.))).replace(".",",")

func summary():
	var state = "Messung" if running else ("Endtempo" if settled else "Zeitlimit")
	var output = ("%s    %.1f s    ·    %.1f km/h    ·    %.0f kW\n0–100    %s      /      100–160    %s\n0–200    %s      /      Spitze    %.1f km/h" % [
		state,ticks*H,speed,power,result(0,100),result(100,160),result(0,200),peak]).replace(".",",")
	if times.has(300): output += "\n0–300    %s      /      0–400    %s" % [result(0,300),result(0,400)]
	return output

func label_at(x,y,caption,color):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,13,color)

func _draw():
	var rect = Rect2(36,30,size.x-81,size.y-55)
	var span = maxf(10.,ceil(ticks*H/10.)*10.)
	var limits = Vector2(maxf(100.,ceil(peak/50.)*50.),100.)
	for sample in samples: limits.y = maxf(limits.y,ceil(sample.z/50.)*50.)
	label_at(0,15,"Geschwindigkeit  ·  km/h",CYAN)
	label_at(size.x-153,15,"Motorleistung  ·  kW",GOLD)
	for i in 5:
		var y = rect.end.y-rect.size.y*i/4.
		draw_line(Vector2(rect.position.x,y),Vector2(rect.end.x,y),Color("ffffff25"))
		label_at(0,y+4,str(roundi(limits.x*i/4)),CYAN)
		label_at(rect.end.x+6,y+4,str(roundi(limits.y*i/4)),GOLD)
		label_at(rect.position.x+rect.size.x*i/4.-6,size.y-4,("%.1f s"%(span*i/4.)).replace(".",","),Color.WHITE)
	if samples.size()<2: return
	for axis in 2:
		var line = PackedVector2Array()
		for sample in samples:
			line.append(Vector2(rect.position.x+sample.x/span*rect.size.x,rect.end.y-sample[axis+1]/limits[axis]*rect.size.y))
		draw_polyline(line,CYAN if axis==0 else GOLD,1.8,true)
