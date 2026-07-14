extends Node

const MIX_RATE := 22050

var _shoot_player: AudioStreamPlayer
var _explosion_players: Array = []
var _thrust_player: AudioStreamPlayer
var _death_player: AudioStreamPlayer
var _heartbeat_player: AudioStreamPlayer
var _heartbeat_timer: Timer
var _heartbeat_interval := 1.0
var _heartbeat_max_count := 4

func _ready() -> void:
	_shoot_player = _make_player(_make_shoot())
	for i in 3:
		_explosion_players.append(_make_player(_make_explosion(i)))
	_thrust_player = _make_player(_make_thrust())
	_death_player = _make_player(_make_death())
	_heartbeat_player = _make_player(_make_heartbeat_beat())

	_heartbeat_timer = Timer.new()
	_heartbeat_timer.one_shot = true
	_heartbeat_timer.timeout.connect(_on_heartbeat_tick)
	add_child(_heartbeat_timer)

func play_shoot() -> void:
	_shoot_player.play()

func play_explosion(size: int) -> void:
	if size >= 0 and size < _explosion_players.size():
		(_explosion_players[size] as AudioStreamPlayer).play()

func play_thrust(active: bool) -> void:
	if active and not _thrust_player.playing:
		_thrust_player.play()
	elif not active and _thrust_player.playing:
		_thrust_player.stop()

func play_death() -> void:
	_death_player.play()

func start_heartbeat(asteroid_count: int = 4) -> void:
	_heartbeat_max_count = max(asteroid_count, 1)
	_heartbeat_timer.start(_heartbeat_interval)

func stop_heartbeat() -> void:
	_heartbeat_timer.stop()

func update_heartbeat_rate(asteroid_count: int) -> void:
	var ratio: float = clampf(float(asteroid_count) / float(_heartbeat_max_count), 0.0, 1.0)
	_heartbeat_interval = lerpf(0.25, 1.0, ratio)

func _on_heartbeat_tick() -> void:
	_heartbeat_player.play()
	_heartbeat_timer.start(_heartbeat_interval)

func _make_player(stream: AudioStreamWAV) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	return p

static func _make_wav(samples: PackedFloat32Array) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = false
	wav.mix_rate = MIX_RATE
	var data := PackedByteArray()
	data.resize(samples.size() * 2)
	for i in samples.size():
		var v: int = clampi(int(samples[i] * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, v)
	wav.data = data
	return wav

static func _make_shoot() -> AudioStreamWAV:
	var dur := 0.12
	var n := int(MIX_RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / MIX_RATE
		var env := exp(-t * 25.0)
		var freq := 800.0 - t * 4000.0
		s[i] = sin(TAU * maxf(freq, 80.0) * t) * env * 0.55
	return _make_wav(s)

static func _make_explosion(size: int) -> AudioStreamWAV:
	var durations := [0.7, 0.45, 0.28]
	var base_freqs := [70.0, 130.0, 240.0]
	var dur: float = durations[size]
	var freq: float = base_freqs[size]
	var n := int(MIX_RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = (size + 1) * 13337
	for i in n:
		var t := float(i) / MIX_RATE
		var env := exp(-t * (3.5 + size * 2.0))
		var noise := rng.randf_range(-1.0, 1.0)
		s[i] = (sin(TAU * freq * t) * 0.5 + noise * 0.5) * env * 0.7
	return _make_wav(s)

static func _make_thrust() -> AudioStreamWAV:
	var dur := 0.5
	var n := int(MIX_RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 777
	for i in n:
		var t := float(i) / MIX_RATE
		var fade_in := minf(t * 12.0, 1.0)
		var fade_out := minf((dur - t) * 12.0, 1.0)
		s[i] = rng.randf_range(-1.0, 1.0) * fade_in * fade_out * 0.35
	var wav := _make_wav(s)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = int(MIX_RATE * 0.05)
	wav.loop_end = n - int(MIX_RATE * 0.05)
	return wav

static func _make_death() -> AudioStreamWAV:
	var dur := 1.2
	var n := int(MIX_RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	for i in n:
		var t := float(i) / MIX_RATE
		var env := exp(-t * 2.5)
		var freq := 500.0 - t * 350.0
		var noise := rng.randf_range(-1.0, 1.0)
		s[i] = (sin(TAU * maxf(freq, 50.0) * t) * 0.6 + noise * 0.4) * env * 0.7
	return _make_wav(s)

static func _make_heartbeat_beat() -> AudioStreamWAV:
	var dur := 0.1
	var n := int(MIX_RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in n:
		var t := float(i) / MIX_RATE
		var env := exp(-t * 35.0)
		s[i] = sin(TAU * 55.0 * t) * env * 0.85
	return _make_wav(s)
