extends RefCounted
## Die Kennfeldnummern entsprechen Power.TYPES. Druckaufbau und Abfall bei
## hoher Drehzahl folgen demselben Verdichterkennfeld wie die Motorleistung.
const Power = preload("res://workshop/power_unit.gd")
const SPOOL = preload("res://audio/compressor.wav")
const ROTORS = preload("res://audio/induction.wav")
const OVERFLOW = preload("res://audio/relief.wav")
const POP = preload("res://audio/overrun.wav")
enum Rotor { ROOTS, SCREW, RADIAL, ELECTRIC, WAVE, SCROLL }
const ROTOR = {8:Rotor.ROOTS,9:Rotor.SCREW,10:Rotor.RADIAL,11:Rotor.ROOTS,
	12:Rotor.ELECTRIC,13:Rotor.ELECTRIC,14:Rotor.ELECTRIC,15:Rotor.WAVE,16:Rotor.SCROLL}
# Relative Drehzahl des ersten Laders, zweite Stimme und Lastanteil der zweiten Stufe.
const TURBINES = {
	2:Vector3(1,0,0), 3:Vector3(1.05,0,0), 4:Vector3(1.12,0,0),
	5:Vector3(1.10,1.116,.62), 6:Vector3(1.19,.88,.84), 7:Vector3(1.16,.78,.70),
	11:Vector3(.91,0,0), 12:Vector3(.98,0,0), 13:Vector3(1.08,0,0),
	17:Vector3(1.22,.96,.85), 18:Vector3(1.13,1.02,.92)}
var turbo = AudioStreamPlayer.new()
var second = AudioStreamPlayer.new()
var rotor = AudioStreamPlayer.new()
var relief = AudioStreamPlayer.new()
var pop = AudioStreamPlayer.new()
var kind = 1
var nebula = false
var shaft = 0.
var charge = 0.0
var armed = false
var release_level = 0.0
var overrun_left = 0.0
var next_pop = 0.0
var pop_level = 0.0
var rng = RandomNumberGenerator.new()

func setup(parent):
	for voice in [turbo,second,rotor,relief,pop]:
		voice.playback_type = AudioServer.PLAYBACK_TYPE_STREAM
		voice.bus = parent.bus
		voice.volume_linear = 0
		parent.add_child(voice)
	var loop = SPOOL.duplicate()
	loop.loop_mode = AudioStreamWAV.LOOP_FORWARD
	loop.loop_end = loop.data.size()/2
	turbo.stream = loop
	second.stream = loop
	relief.stream = OVERFLOW
	pop.stream = POP

func select(spec):
	stop()
	kind = Power.mode(spec)
	nebula = Power.is_nebula(spec)
	if nebula: rotor.stream = preload("res://audio/nebula.res")
	if kind==0: kind = 2 if spec.turbo else 1
	if kind in ROTOR:
		var sample = AudioStreamWAV.new()
		sample.mix_rate = ROTORS.mix_rate
		sample.format = AudioStreamWAV.FORMAT_16_BITS
		var length = sample.mix_rate*2
		var offset = ROTOR[kind]*length
		sample.data = ROTORS.data.slice(offset,offset+length)
		sample.loop_mode = AudioStreamWAV.LOOP_FORWARD
		sample.loop_end = sample.mix_rate
		rotor.stream = sample

func stop():
	for voice in [turbo,second,rotor,relief,pop]:
		voice.stop()
		voice.volume_linear = 0.
	charge = 0.
	shaft = 0.
	release_level = 0.
	overrun_left = 0.
	armed = false

func mix(spec, rpm, pedal, boost, shifting, audible, dt, level, exhaust_level):
	if kind==1 or spec.boostBar<=0: return 0.
	var u = rpm/(spec.maxRpm-spec.get("limiter",0))
	var pressure = Power.pressure_fraction(kind,u)*boost*spec.boostBar
	var target = sqrt(maxf(0.,pressure/2.5))
	# Ladedruck reagiert bereits in der Fahrphysik. Das Laufrad dreht beim Lupfen nach.
	var decay = .23 if kind in TURBINES else .055
	charge = lerpf(charge,target,1-exp(-dt/(.042 if target>charge else decay)))
	# Noch vor dem ersten Überdruck strömt Abgas durch die Turbine.
	var idle_flow = .085*u*pedal if kind in TURBINES else 0.
	var power = maxf(charge*(.16+.84*pedal),idle_flow)
	var handover = smoothstep(.34,.69,u)
	if nebula:
		# Träge Welle mit Nachlauf beim Schalten. Quad-Turbo und V12 bleiben hörbar.
		var demand = .43*u+.57*charge
		shaft = lerpf(shaft,demand,1.-exp(-dt/(.115 if demand>shaft else .48)))
		if audible and not rotor.playing: rotor.play()
		rotor.pitch_scale = .58+shaft*1.66
		rotor.volume_linear = level*(.071+.35*shaft+.116*power)
	if kind in ROTOR:
		var electric = ROTOR[kind]==Rotor.ELECTRIC
		var fraction = 1.
		if kind==11: fraction = 1.-handover
		elif kind==12: fraction = 1.-smoothstep(.21,.56,u)
		elif kind==13: fraction = .38*(1.-smoothstep(.29,.72,u))
		if audible and not rotor.playing: rotor.play()
		# Riemen und Getriebe sind fest an die Kurbelwelle gekoppelt.
		rotor.pitch_scale = .48+charge*.91 if electric else rpm/3000.
		rotor.volume_linear = level*fraction*(.235*power+.020*minf(u,1.))
	if kind in TURBINES:
		var stages = TURBINES[kind]
		var balance = stages.z
		if kind in [6,17,18]:
			var threshold = .58 if kind==6 else (.46 if kind==17 else .67)
			balance *= smoothstep(threshold-.12,threshold+.08,u)
		var rotor_speed = .36+1.23*charge
		var first = power*(handover if kind==11 else 1.)/sqrt(1.+balance*balance)
		if audible and not turbo.playing: turbo.play()
		turbo.pitch_scale = rotor_speed*stages.x
		turbo.volume_linear = level*first*.26
		if stages.y>0:
			if audible and not second.playing: second.play()
			second.pitch_scale = rotor_speed*stages.y
			second.volume_linear = level*first*.26*balance
		var bypass = charge*(handover if kind==11 else 1.)
		if audible and pedal>.58 and bypass>.23 and not shifting:
			armed = true
		elif armed and (pedal<.27 or shifting):
			armed = false
			if audible:
				release_level = bypass*.49
				relief.pitch_scale = .85+.25*charge
				relief.play()
				if spec.get("antiLag",false) and u>.48 and pedal<.27:
					overrun_left = rng.randf_range(.36,.84)
					next_pop = 0.
		relief.volume_linear = level*release_level
		if spec.get("antiLag",false):
			mix_overrun(audible and pedal<.27 and u>.39,dt,exhaust_level)
	return power

func mix_overrun(enabled,dt,level):
	if not enabled:
		overrun_left = 0.
		if pop.playing: pop.stop()
		return
	if overrun_left>0.:
		overrun_left -= dt
		next_pop -= dt
		if next_pop<=0.:
			pop_level = rng.randf_range(.20,.41)*(.55+.55*overrun_left)
			pop.pitch_scale = rng.randf_range(.76,1.34)
			pop.play()
			next_pop = rng.randf_range(.064,.205)
	pop.volume_linear = pop_level*level
