extends AudioStreamPlayer
## Die Stimmen teilen sich einen Kurbelwinkel. Der native Audiomixer spielt sie
## synchron ab, auch wenn zwischen zwei Bildern die Drehzahl stark ansteigt.
const PROFILES = preload("res://audio/engines.json")
const Induction = preload("res://scripts/induction_sound.gd")
const PREVIEW_SECONDS = 2.5
enum View { CHASE, FAR, COCKPIT, HOOD, BENCH }
# Gesamtpegel, Auspuffanteil, Ansauganteil, obere Grenzfrequenz in Hz.
const MIX = [
	Vector4(0.73, 1.0, 0.39, 9800), Vector4(0.49, 1.0, 0.29, 6900),
	Vector4(0.67, 0.71, 0.53, 1580), Vector4(0.73, 0.71, 0.95, 9000),
	Vector4(0.74, 0.87, 0.75, 9200),
]
var muted = false
var motor_level = 1.0
var turbo_level = 1.0
var sample_time = 0.0
var induction = Induction.new()
var turbo = induction.turbo
var relief = induction.relief
var cylinders = 0
var charger = -1
var flatplane = false
var sample_car
var boost_bar = 0.
var lowpass = AudioEffectLowPassFilter.new()
var cabin = AudioEffectDelay.new()
var cabin_mix = 0.0
var engine_bus: StringName
var gain = 0.0
var turbo_gain = 0.0
var bank: AudioStreamSynchronized
var anchors: Array
var current_id = ""
var rpm = 0.0
var load_amount = 0.0
var limiter_phase = 0.0
var perspective = MIX[View.CHASE]

func _ready():
	engine_bus = "RallyeMotor%d" % get_instance_id()
	AudioServer.add_bus()
	var id = AudioServer.bus_count-1
	AudioServer.set_bus_name(id,engine_bus)
	AudioServer.add_bus_effect(id,lowpass)
	# Erste Reflexionen der Kabine, einmal links und einmal rechts, ohne Rückkopplung.
	cabin.tap1_delay_ms = 5.8
	cabin.tap2_delay_ms = 10.7
	cabin.tap1_pan = -0.75
	cabin.tap2_pan = 0.70
	cabin.tap1_level_db = -60
	cabin.tap2_level_db = -60
	AudioServer.add_bus_effect(id,cabin)
	playback_type = AudioServer.PLAYBACK_TYPE_STREAM
	bus = engine_bus
	volume_linear = 0
	induction.setup(self)

static func profile_key(spec):
	return "8f" if spec.cylinders==8 and spec.get("flatplane",0) else str(int(spec.cylinders))

static func firing_text(spec):
	var profile = PROFILES.data.firing[profile_key(spec)]
	var ids = PackedStringArray()
	for id in profile.order: ids.append(str(int(id)))
	return "Zündfolge    " + "–".join(ids)

func play_draft(spec):
	silence()
	sample_car = preload("res://scripts/car.gd").new(spec)
	sample_time = PREVIEW_SECONDS

func select_engine(spec):
	stop()
	induction.select(spec)
	current_id = spec.id
	cylinders = int(spec.cylinders)
	charger = int(spec.get("charger",0))
	flatplane = bool(spec.get("flatplane",0))
	boost_bar = spec.boostBar
	# Nur die Bank des eingebauten Motors laden. Serienmotoren behalten ihre
	# individuellen Krümmer, beim Umbau entscheidet die tatsächliche Zylinderzahl.
	var key = "swap_" + profile_key(spec)
	if PROFILES.data.has(current_id) and PROFILES.data[current_id].order.size()==cylinders:
		key = current_id
	elif cylinders==4: key = "compact"
	elif cylinders==5: key = "groupB"
	anchors = PROFILES.data[key].rpm if PROFILES.data.has(key) else PROFILES.data.swap_rpm
	var atlas = load("res://audio/%s.wav" % key)
	var pcm: PackedByteArray = atlas.data
	bank = AudioStreamSynchronized.new()
	bank.stream_count = anchors.size()*3
	var bytes_per_voice = pcm.size()/bank.stream_count
	for i in bank.stream_count:
		var voice = AudioStreamWAV.new()
		voice.format = AudioStreamWAV.FORMAT_16_BITS
		voice.mix_rate = atlas.mix_rate
		voice.stereo = atlas.stereo
		voice.data = pcm.slice(i*bytes_per_voice,(i+1)*bytes_per_voice)
		voice.loop_mode = AudioStreamWAV.LOOP_FORWARD
		voice.loop_end = bytes_per_voice/(4 if voice.stereo else 2)
		bank.set_sync_stream(i,voice)
		bank.set_sync_stream_volume(i,-80)
	stream = bank
	gain = 0.0
	turbo_gain = 0.0
	load_amount = 0.0
	rpm = spec.idleRpm

func synthesize(car, active, dt, view = View.CHASE):
	var preview = sample_time > 0
	if sample_car and not active: car = sample_car
	sample_time = maxf(0,sample_time-dt)
	var audible = (active or preview) and not muted
	if not audible and not playing: return
	var spec = car.spec
	if audible and (current_id!=spec.id or cylinders!=spec.cylinders or charger!=spec.get("charger",0) or boost_bar!=spec.boostBar
		or flatplane!=bool(spec.get("flatplane",0)) or induction.nebula!=Induction.Power.is_nebula(spec)):
		select_engine(spec)
	var target_rpm = car.rpm
	var pedal = car.throttle
	var shifting = car.shift_timer > 0
	var boost = car.boost
	var demand = clampf(car.engine_torque / maxf(1,car.torque_at(target_rpm)),0,1)
	if preview:
		var t = 1.0-sample_time/PREVIEW_SECONDS
		var climb = smoothstep(0.0,0.68,t)
		var lift = smoothstep(0.70,1.0,t)
		target_rpm = lerpf(spec.idleRpm,spec.maxRpm*0.85,climb)*(1-0.44*lift)
		pedal = 0.75+0.25*climb if t < 0.70 else 0.0
		demand = pedal
		boost = 0.25+0.75*climb
		shifting = false
		view = View.CHASE
	if audible and not playing:
		rpm = target_rpm
		volume_linear = 0
		play()
	var fast = 1-exp(-dt/0.025)
	var smooth = 1-exp(-dt/0.075)
	rpm = lerpf(rpm,target_rpm,fast)
	pitch_scale = rpm/PROFILES.data.reference_rpm
	limiter_phase = fmod(limiter_phase+dt*11,1.0)
	if pedal > 0.8 and rpm >= spec.maxRpm*0.991 and limiter_phase < 0.38:
		demand = 0.04
	load_amount = lerpf(load_amount,0.0 if shifting else demand,fast)
	perspective = perspective.lerp(MIX[view],smooth)
	lowpass.cutoff_hz = perspective.w
	cabin_mix = lerpf(cabin_mix,1.0 if view == View.COCKPIT else 0.0,smooth)
	cabin.tap1_level_db = linear_to_db(maxf(0.001,0.19*cabin_mix))
	cabin.tap2_level_db = linear_to_db(maxf(0.001,0.13*cabin_mix))
	gain = lerpf(gain,perspective.x if audible else 0.0,smooth)
	volume_linear = gain*motor_level
	mix_engine(spec)
	var inlet = gain*turbo_level*(.72+.44*perspective.z)
	turbo_gain = induction.mix(spec,rpm,pedal,boost,shifting,audible,dt,inlet,gain*motor_level*perspective.y)*inlet
	if not audible and gain < 0.0005: silence()

func mix_engine(spec):
	var hi = clampi(anchors.bsearch(rpm),1,anchors.size()-1)
	var blend = smoothstep(anchors[hi-1],anchors[hi],rpm)
	var revs = clampf(rpm/spec.maxRpm,0,1)
	var coast = lerpf(0.33,0.49,revs)*(1-load_amount)
	var power = load_amount*(0.74+0.17*revs)
	# Große Einzelhubräume betonen den Auspuff, die Turbine dämpft die Mündung.
	var size = clampf(spec.displacement/spec.cylinders,.15,1.2)
	var exhaust = perspective.y*(.91+.18*size)*(.91 if spec.turbo else 1.)
	if induction.nebula: exhaust *= .68
	var intake = (.055+load_amount*(.21+.34*revs))*perspective.z*(1.1-.24*size)
	for i in anchors.size():
		var weight = 0.0
		if i == hi-1: weight = 1-blend
		elif i == hi: weight = blend
		bank.set_sync_stream_volume(3*i,linear_to_db(maxf(0.00001,weight*coast*exhaust)))
		bank.set_sync_stream_volume(3*i+1,linear_to_db(maxf(0.00001,weight*power*exhaust)))
		bank.set_sync_stream_volume(3*i+2,linear_to_db(maxf(0.00001,weight*intake)))

func silence():
	sample_car = null
	sample_time = 0
	gain = 0
	turbo_gain = 0
	stop()
	induction.stop()

func _exit_tree():
	silence()
	var id = AudioServer.get_bus_index(engine_bus)
	if id > 0: AudioServer.remove_bus(id)
