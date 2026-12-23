extends Node

const SETTINGS_PATH := "user://glider_settings.json"
const MIX_RATE := 16000

var bgm_volume: float = 0.65
var sfx_volume: float = 0.85
var bgm_muted: bool = false
var sfx_muted: bool = false
var fullscreen: bool = false
var touch_mode: String = "auto"

var bgm_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_index: int = 0

var sfx_cache: Dictionary = {}
var bgm_cache: Dictionary = {}
var current_bgm_key: String = ""

func _ready() -> void:
    bgm_player = AudioStreamPlayer.new()
    add_child(bgm_player)

    for i in range(6):
        var sp := AudioStreamPlayer.new()
        add_child(sp)
        sfx_players.append(sp)

    load_settings()
    apply_settings()
    _build_all_sfx()

func apply_settings() -> void:
    var bgm_db: float = -80.0 if (bgm_muted or bgm_volume <= 0.005) else linear_to_db(bgm_volume * 0.55)
    bgm_player.volume_db = bgm_db

    var sfx_db: float = -80.0 if (sfx_muted or sfx_volume <= 0.005) else linear_to_db(sfx_volume * 0.85)
    for sp in sfx_players:
        sp.volume_db = sfx_db

    var target_mode := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
    if DisplayServer.window_get_mode() != target_mode:
        DisplayServer.window_set_mode(target_mode)

func save_settings() -> void:
    var data := {
        "bgm_volume": bgm_volume,
        "sfx_volume": sfx_volume,
        "bgm_muted": bgm_muted,
        "sfx_muted": sfx_muted,
        "fullscreen": fullscreen,
        "touch_mode": touch_mode
    }
    var f := FileAccess.open(SETTINGS_PATH, FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data, "\t"))

func load_settings() -> void:
    if not FileAccess.file_exists(SETTINGS_PATH):
        return
    var f := FileAccess.open(SETTINGS_PATH, FileAccess.READ)
    if not f:
        return
    var parsed = JSON.parse_string(f.get_as_text())
    if typeof(parsed) != TYPE_DICTIONARY:
        return
    bgm_volume = clampf(float(parsed.get("bgm_volume", 0.65)), 0.0, 1.0)
    sfx_volume = clampf(float(parsed.get("sfx_volume", 0.85)), 0.0, 1.0)
    bgm_muted = bool(parsed.get("bgm_muted", false))
    sfx_muted = bool(parsed.get("sfx_muted", false))
    fullscreen = bool(parsed.get("fullscreen", false))
    touch_mode = str(parsed.get("touch_mode", "auto"))

func play_sfx(sfx_name: String) -> void:
    if sfx_muted or sfx_volume <= 0.005:
        return
    if not sfx_cache.has(sfx_name):
        return
    var sp: AudioStreamPlayer = sfx_players[sfx_index]
    sfx_index = (sfx_index + 1) % sfx_players.size()
    sp.stream = sfx_cache[sfx_name]
    sp.play()

func play_bgm(track_key: String) -> void:
    if current_bgm_key == track_key and bgm_player.playing:
        return
    current_bgm_key = track_key
    if not bgm_cache.has(track_key):
        bgm_cache[track_key] = _generate_bgm_track(track_key)
    bgm_player.stream = bgm_cache[track_key]
    bgm_player.play()

func _midi_to_hz(midi: int) -> float:
    return 440.0 * pow(2.0, float(midi - 69) / 12.0)

func _pack_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
    var n: int = samples.size()
    var bytes := PackedByteArray()
    bytes.resize(n * 2)
    for i in range(n):
        var v: float = clampf(samples[i], -1.0, 1.0)
        bytes.encode_s16(i * 2, int(v * 32767.0))
    var wav := AudioStreamWAV.new()
    wav.format = AudioStreamWAV.FORMAT_16_BITS
    wav.mix_rate = MIX_RATE
    wav.stereo = false
    wav.data = bytes
    if loop:
        wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
        wav.loop_begin = 0
        wav.loop_end = n
    return wav

func _make_sweep(dur: float, f0: float, f1: float, wave: String, vol: float) -> AudioStreamWAV:
    var n: int = int(dur * float(MIX_RATE))
    var buf := PackedFloat32Array()
    buf.resize(n)
    var phase: float = 0.0
    for i in range(n):
        var t: float = float(i) / float(n)
        var freq: float = lerpf(f0, f1, t)
        phase += (freq / float(MIX_RATE)) * TAU
        var s: float = 0.0
        if wave == "square":
            s = 1.0 if sin(phase) >= 0.0 else -1.0
        elif wave == "tri":
            s = asin(sin(phase)) * 0.6366
        elif wave == "noise":
            s = randf_range(-1.0, 1.0)
        else:
            s = sin(phase)
        var env: float = (1.0 - t) * (1.0 - t * 0.35)
        buf[i] = s * env * vol
    return _pack_wav(buf, false)

func _make_arpeggio(notes: Array, step_dur: float, wave: String, vol: float) -> AudioStreamWAV:
    var step_samples: int = int(step_dur * float(MIX_RATE))
    var total: int = step_samples * notes.size()
    var buf := PackedFloat32Array()
    buf.resize(total)
    var phase: float = 0.0
    for idx in range(notes.size()):
        var freq: float = _midi_to_hz(int(notes[idx]))
        for j in range(step_samples):
            var pos: int = idx * step_samples + j
            var local_t: float = float(j) / float(step_samples)
            phase += (freq / float(MIX_RATE)) * TAU
            var s: float = (1.0 if sin(phase) >= 0.0 else -1.0) if wave == "square" else sin(phase)
            var env: float = 1.0 - local_t * 0.75
            buf[pos] = s * env * vol
    return _pack_wav(buf, false)

func _build_all_sfx() -> void:
    sfx_cache["jump"] = _make_sweep(0.14, 240.0, 620.0, "square", 0.35)
    sfx_cache["glide"] = _make_sweep(0.16, 480.0, 260.0, "noise", 0.14)
    sfx_cache["chip"] = _make_arpeggio([83, 88], 0.055, "square", 0.35)
    sfx_cache["bounce"] = _make_sweep(0.22, 190.0, 820.0, "tri", 0.5)
    sfx_cache["stomp"] = _make_sweep(0.13, 360.0, 95.0, "square", 0.45)
    sfx_cache["boss_hit"] = _make_arpeggio([60, 55, 72], 0.06, "square", 0.45)
    sfx_cache["hurt"] = _make_sweep(0.24, 210.0, 65.0, "noise", 0.42)
    sfx_cache["win"] = _make_arpeggio([72, 76, 79, 84], 0.11, "square", 0.38)
    sfx_cache["lose"] = _make_arpeggio([64, 60, 55], 0.16, "square", 0.35)
    sfx_cache["click"] = _make_sweep(0.05, 680.0, 940.0, "square", 0.28)
    sfx_cache["talk"] = _make_sweep(0.032, 520.0, 660.0, "tri", 0.16)
    sfx_cache["shoot"] = _make_sweep(0.11, 560.0, 220.0, "square", 0.24)
    sfx_cache["dash"] = _make_sweep(0.14, 760.0, 260.0, "noise", 0.34)
    sfx_cache["dive"] = _make_sweep(0.18, 440.0, 110.0, "square", 0.35)
    sfx_cache["crumble"] = _make_sweep(0.20, 190.0, 65.0, "noise", 0.32)
    sfx_cache["key"] = _make_arpeggio([76, 81, 88], 0.06, "square", 0.38)
    sfx_cache["ring"] = _make_arpeggio([72, 79, 86], 0.045, "tri", 0.42)

func _generate_bgm_track(track_key: String) -> AudioStreamWAV:
    var bpm: float = 128.0
    var lead: Array = []
    var bass: Array = []

    match track_key:
        "menu":
            bpm = 118.0
            lead = [69, 0, 72, 76, 79, 0, 76, 72, 67, 0, 71, 74, 76, 0, 74, 71, 65, 0, 69, 72, 76, 0, 72, 69, 64, 0, 68, 71, 76, 0, 71, 68]
            bass = [45, 45, 57, 45, 45, 45, 57, 45, 43, 43, 55, 43, 43, 43, 55, 43, 41, 41, 53, 41, 41, 41, 53, 41, 40, 40, 52, 40, 40, 40, 52, 40]
        "ch1":
            bpm = 132.0
            lead = [72, 75, 79, 0, 82, 79, 75, 0, 74, 77, 81, 0, 79, 77, 74, 0, 72, 75, 79, 84, 82, 79, 75, 72, 70, 74, 77, 0, 79, 75, 74, 0]
            bass = [48, 0, 48, 60, 48, 0, 48, 55, 46, 0, 46, 58, 46, 0, 46, 53, 44, 0, 44, 56, 44, 0, 44, 51, 43, 0, 43, 55, 43, 46, 48, 0]
        "ch2":
            bpm = 124.0
            lead = [62, 0, 65, 69, 70, 0, 69, 65, 60, 0, 64, 67, 69, 0, 67, 64, 58, 0, 62, 65, 69, 0, 65, 62, 57, 61, 64, 0, 69, 64, 61, 0]
            bass = [38, 38, 50, 38, 38, 38, 50, 38, 36, 36, 48, 36, 36, 36, 48, 36, 34, 34, 46, 34, 34, 34, 46, 34, 33, 33, 45, 33, 33, 33, 45, 33]
        "ch3":
            bpm = 144.0
            lead = [76, 79, 83, 79, 86, 83, 79, 76, 74, 78, 81, 78, 83, 81, 78, 74, 72, 76, 79, 76, 83, 79, 76, 72, 71, 75, 78, 83, 78, 75, 71, 0]
            bass = [40, 52, 40, 52, 40, 52, 43, 55, 38, 50, 38, 50, 38, 50, 40, 52, 36, 48, 36, 48, 36, 48, 38, 50, 35, 47, 35, 47, 35, 47, 38, 50]
        "ch4":
            bpm = 114.0
            lead = [67, 0, 70, 0, 74, 77, 74, 70, 65, 0, 69, 0, 72, 74, 72, 69, 63, 0, 67, 0, 70, 74, 70, 67, 62, 0, 66, 69, 74, 0, 69, 66]
            bass = [43, 0, 55, 0, 43, 0, 55, 43, 41, 0, 53, 0, 41, 0, 53, 41, 39, 0, 51, 0, 39, 0, 51, 39, 38, 0, 50, 0, 38, 41, 43, 0]
        _:
            bpm = 152.0
            lead = [66, 69, 73, 78, 76, 73, 69, 66, 64, 68, 71, 76, 73, 71, 68, 64, 62, 66, 69, 74, 73, 69, 66, 62, 61, 65, 68, 73, 76, 73, 68, 65]
            bass = [42, 42, 54, 42, 42, 54, 42, 54, 40, 40, 52, 40, 40, 52, 40, 52, 38, 38, 50, 38, 38, 50, 38, 50, 37, 37, 49, 37, 37, 49, 40, 42]

    var step_sec: float = (60.0 / bpm) * 0.5
    var step_samples: int = int(step_sec * float(MIX_RATE))
    var steps: int = lead.size()
    var total: int = step_samples * steps
    var buf := PackedFloat32Array()
    buf.resize(total)

    var lead_phase: float = 0.0
    var bass_phase: float = 0.0

    for st in range(steps):
        var l_note: int = int(lead[st])
        var b_note: int = int(bass[st])
        var l_hz: float = _midi_to_hz(l_note) if l_note > 0 else 0.0
        var b_hz: float = _midi_to_hz(b_note) if b_note > 0 else 0.0
        var is_kick: bool = (st % 4 == 0)
        var is_hat: bool = (st % 2 == 1)

        for j in range(step_samples):
            var idx: int = st * step_samples + j
            var lt: float = float(j) / float(step_samples)
            var mix: float = 0.0

            if l_hz > 0.0:
                lead_phase += (l_hz / float(MIX_RATE)) * TAU
                var l_wave: float = 1.0 if fmod(lead_phase, TAU) < TAU * 0.35 else -1.0
                mix += l_wave * (1.0 - lt * 0.65) * 0.20

            if b_hz > 0.0:
                bass_phase += (b_hz / float(MIX_RATE)) * TAU
                var b_wave: float = asin(sin(bass_phase)) * 0.6366
                mix += b_wave * (1.0 - lt * 0.45) * 0.28

            if is_kick and lt < 0.35:
                var kt: float = lt / 0.35
                var k_freq: float = lerpf(135.0, 42.0, kt)
                mix += sin(kt * k_freq * 0.14) * (1.0 - kt) * 0.30
            elif is_hat and lt < 0.16:
                mix += randf_range(-1.0, 1.0) * (1.0 - lt / 0.16) * 0.08

            buf[idx] = clampf(mix, -0.95, 0.95)

    return _pack_wav(buf, true)

func is_touch_enabled() -> bool:
    if touch_mode == "on":
        return true
    elif touch_mode == "off":
        return false
    return DisplayServer.is_touchscreen_available()