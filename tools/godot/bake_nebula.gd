extends SceneTree
## Zwei leicht verstimmte Verdichterwellen und bandbegrenztes Strömungsgeräusch.
## Ganzzahlige Periodenzahlen schließen auch die Phasenmodulation nahtlos.
const RATE = 32000
const N = RATE*2

func _initialize():
	var signal_data = PackedFloat32Array()
	signal_data.resize(N)
	var rng = RandomNumberGenerator.new()
	rng.seed = 4000
	var low = 0.
	var high = 0.
	# Filter einschwingen lassen, dann dieselbe Rauschfolge periodisch abtasten.
	for run in 2:
		rng.seed = 4000
		for i in N:
			var noise = rng.randf_range(-1.,1.)
			low += .12*(noise-low)
			high += .63*(noise-high)
			if not run: continue
			var p = TAU*i/N
			var a = 846.*p+.62*sin(7.*p)+.12*sin(31.*p)
			var b = 851.*p+.48*sin(5.*p)
			var blades = .29*sin(a)+.21*sin(b)+.14*sin(2.*a)+.11*sin(3.*b)+.048*sin(7.*a)
			var air = (high-low)*(.61+.073*sin(11.*p)+.048*sin(73.*p))
			signal_data[i] = tanh(blades+air+.19*sin(212.*p)+.12*sin(426.*p))
	var stream = AudioStreamWAV.new()
	var bytes = PackedByteArray()
	bytes.resize(N*2)
	for i in N: bytes.encode_s16(i*2,roundi(signal_data[i]*31500.))
	stream.data = bytes
	stream.mix_rate = RATE
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = N
	quit(0 if ResourceSaver.save(stream,"res://audio/nebula.res")==OK else 1)
