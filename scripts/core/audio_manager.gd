extends Node
## Self-contained procedural audio engine (zero external assets required; works on PC & Android!).
## Generates crisp punch/kick/block SFX, taiko Hajime/KO gongs, victory/defeat stingers, and ambient dojo BGM.

const MIX_RATE := 22050

var _sfx_players: Array[AudioStreamPlayer] = []
var _music_player: AudioStreamPlayer
var _sfx_bank: Dictionary = {}
var _bgm_stream: AudioStreamWAV

func _ready() -> void:
	_music_player = AudioStreamPlayer.new()
	_music_player.name = "MusicPlayer"
	add_child(_music_player)

	for i in range(8):
		var p := AudioStreamPlayer.new()
		p.name = "SFXPlayer_%d" % i
		add_child(p)
		_sfx_players.append(p)

	_build_sound_bank()
	_start_dojo_bgm()

func _make_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.mix_rate = MIX_RATE
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.stereo = false
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in range(samples.size()):
		var v := clampi(int(clampf(samples[i], -1.0, 1.0) * 32767.0), -32768, 32767)
		bytes.encode_s16(i * 2, v)
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav

func _build_sound_bank() -> void:
	_sfx_bank["whoosh"] = _gen_whoosh(0.14)
	_sfx_bank["punch_hit"] = _gen_impact(150.0, 58.0, 0.16, 0.55)
	_sfx_bank["kick_hit"] = _gen_impact(120.0, 42.0, 0.24, 0.72)
	_sfx_bank["special_hit"] = _gen_impact(180.0, 36.0, 0.36, 0.85)
	_sfx_bank["block"] = _gen_block(0.12)
	_sfx_bank["dodge"] = _gen_whoosh(0.10)
	_sfx_bank["hajime"] = _gen_hajime_gong()
	_sfx_bank["ko"] = _gen_ko_taiko()
	_sfx_bank["victory"] = _gen_stinger([293.66, 349.23, 440.0, 587.33]) # D minor pentatonic rise
	_sfx_bank["defeat"] = _gen_stinger([349.23, 293.66, 261.63, 220.0])  # Falling cadence
	_bgm_stream = _gen_dojo_bgm()

func _gen_whoosh(dur: float) -> AudioStreamWAV:
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var lp := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var env := sin(t * PI) * 0.32
		var noise := randf_range(-1.0, 1.0)
		lp = lerpf(lp, noise, 0.22)
		out[i] = lp * env
	return _make_wav(out)

func _gen_impact(f_start: float, f_end: float, dur: float, noise_mix: float) -> AudioStreamWAV:
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		var freq := lerpf(f_start, f_end, pow(t, 0.5))
		phase += TAU * freq / float(MIX_RATE)
		var body := sin(phase) * exp(-t * 14.0)
		var snap := randf_range(-1.0, 1.0) * exp(-t * 28.0) * noise_mix
		out[i] = (body * 0.85 + snap * 0.65)
	return _make_wav(out)

func _gen_block(dur: float) -> AudioStreamWAV:
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	var phase := 0.0
	for i in range(n):
		var t := float(i) / float(n)
		phase += TAU * 220.0 / float(MIX_RATE)
		var thud := sin(phase) * exp(-t * 26.0)
		var knock := randf_range(-1.0, 1.0) * exp(-t * 40.0) * 0.35
		out[i] = (thud * 0.65 + knock)
	return _make_wav(out)

func _gen_hajime_gong() -> AudioStreamWAV:
	var dur := 0.72
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var sec := float(i) / float(MIX_RATE)
		var t := float(i) / float(n)
		# Crisp dojo taiko drum + bright brass bell ping ("HAJIME!")
		var taiko := sin(TAU * lerpf(115.0, 62.0, minf(1.0, sec * 4.5)) * sec) * exp(-sec * 6.5) * 0.72
		var gong := (sin(TAU * 523.25 * sec) + 0.5 * sin(TAU * 783.99 * sec)) * exp(-sec * 4.2) * 0.32
		out[i] = clampf((taiko + gong) * (1.0 - t * 0.15), -1.0, 1.0)
	return _make_wav(out)

func _gen_ko_taiko() -> AudioStreamWAV:
	var dur := 0.95
	var n := int(MIX_RATE * dur)
	var out := PackedFloat32Array()
	out.resize(n)
	for i in range(n):
		var sec := float(i) / float(MIX_RATE)
		var hit1 := sin(TAU * lerpf(108.0, 44.0, minf(1.0, sec * 5.0)) * sec) * exp(-sec * 5.2) * 0.75
		var hit2 := 0.0
		if sec > 0.22:
			var s2 := sec - 0.22
			hit2 = sin(TAU * lerpf(126.0, 48.0, minf(1.0, s2 * 5.0)) * s2) * exp(-s2 * 4.2) * 0.85
		out[i] = clampf(hit1 + hit2, -1.0, 1.0)
	return _make_wav(out)

func _gen_stinger(notes: Array) -> AudioStreamWAV:
	var step := 0.16
	var total := step * notes.size() + 0.35
	var n := int(MIX_RATE * total)
	var out := PackedFloat32Array()
	out.resize(n)
	for idx in range(notes.size()):
		var freq := float(notes[idx])
		var start_s := idx * step
		var start_i := int(start_s * MIX_RATE)
		for i in range(start_i, n):
			var dt := float(i - start_i) / float(MIX_RATE)
			out[i] += sin(TAU * freq * dt) * exp(-dt * 4.8) * 0.28
	return _make_wav(out)

func _gen_dojo_bgm() -> AudioStreamWAV:
	# 6.4-second looping Japanese In-Sen / pentatonic ambient koto + soft taiko heartbeat
	var bpm_step := 0.40
	var melody: Array = [293.66, 0.0, 329.63, 440.0, 0.0, 392.0, 329.63, 0.0, 293.66, 0.0, 220.0, 261.63, 0.0, 293.66, 440.0, 0.0]
	var total := bpm_step * melody.size()
	var n := int(MIX_RATE * total)
	var out := PackedFloat32Array()
	out.resize(n)
	for idx in range(melody.size()):
		var s0 := idx * bpm_step
		var i0 := int(s0 * MIX_RATE)
		var f := float(melody[idx])
		# Soft plucked koto note
		if f > 1.0:
			for i in range(i0, mini(n, i0 + int(0.85 * MIX_RATE))):
				var dt := float(i - i0) / float(MIX_RATE)
				var pluck := (sin(TAU * f * dt) + 0.32 * sin(TAU * f * 2.0 * dt)) * exp(-dt * 4.2) * 0.14
				out[i] += pluck
		# Gentle distant taiko pulse on beats 0, 4, 8, 12
		if idx % 4 == 0:
			for i in range(i0, mini(n, i0 + int(0.35 * MIX_RATE))):
				var dt := float(i - i0) / float(MIX_RATE)
				out[i] += sin(TAU * lerpf(86.0, 46.0, minf(1.0, dt * 6.0)) * dt) * exp(-dt * 7.5) * 0.22
	return _make_wav(out, true)

func _start_dojo_bgm() -> void:
	if _bgm_stream == null:
		return
	_music_player.stream = _bgm_stream
	_music_player.volume_db = -11.0 + linear_to_db(maxf(0.001, SettingsManager.music_volume * SettingsManager.master_volume))
	_music_player.play()

func play_named_sfx(sfx_name: String, volume_db: float = 0.0) -> void:
	var stream: AudioStream = _sfx_bank.get(sfx_name, null)
	if stream != null:
		play_sfx(stream, volume_db)

func play_sfx(stream: AudioStream, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	for p in _sfx_players:
		if not p.playing:
			p.stream = stream
			p.volume_db = volume_db + linear_to_db(maxf(0.001, SettingsManager.sfx_volume * SettingsManager.master_volume))
			p.play()
			return

func play_music(stream: AudioStream, volume_db: float = -6.0) -> void:
	if stream == null:
		return
	_music_player.stream = stream
	_music_player.volume_db = volume_db + linear_to_db(maxf(0.001, SettingsManager.music_volume * SettingsManager.master_volume))
	_music_player.play()

func stop_music() -> void:
	_music_player.stop()
