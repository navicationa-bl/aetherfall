class_name AudioSys
extends Node
## Music (region/battle crossfade) and pooled SFX players.
var sfx_lib = {}
var pool: Array[AudioStreamPlayer] = []
var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var cur_track = ""
var music_vol = 0.5
var sfx_vol = 0.8
const TRACKS := {"field": "field.mp3", "city": "city.ogg", "palace": "palace.ogg", "battle": "battle.mp3", "boss": "boss.wav", "outpost": "outpost.mp3"}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for f in DirAccess.get_files_at("res://assets/audio/sfx"):
		if f.ends_with(".wav"): sfx_lib[f.get_basename()] = load("res://assets/audio/sfx/" + f)
		elif f.ends_with(".wav.import"): var n = f.trim_suffix(".import"); sfx_lib[n.get_basename()] = load("res://assets/audio/sfx/" + n)
	for i in 16:
		var p = AudioStreamPlayer.new(); add_child(p); pool.append(p)
	music_a = AudioStreamPlayer.new(); music_b = AudioStreamPlayer.new(); add_child(music_a); add_child(music_b)

func set_volumes(m: float, s: float) -> void: music_vol = m; sfx_vol = s

func sfx_play(name: String, pitch_var := 0.06) -> void:
	if not sfx_lib.has(name): return
	for p in pool:
		if not p.playing:
			p.stream = sfx_lib[name]; p.volume_db = linear_to_db(maxf(sfx_vol, 0.001)); p.pitch_scale = 1.0 + randf_range(-pitch_var, pitch_var); p.play(); return

func sfx(name: String) -> void: sfx_play(name)

func music(track: String) -> void:
	if track == cur_track or not TRACKS.has(track): return
	cur_track = track
	var path: String = "res://assets/audio/music/" + TRACKS[track]
	if not ResourceLoader.exists(path): return
	var st = load(path)
	if st is AudioStreamMP3: st.loop = true
	elif st is AudioStreamOggVorbis: st.loop = true
	elif st is AudioStreamWAV: st.loop_mode = AudioStreamWAV.LOOP_FORWARD; st.loop_end = st.get_length() * st.mix_rate if st.loop_end == 0 else st.loop_end
	var old = music_a; music_a = music_b; music_b = old
	music_a.stream = st; music_a.volume_db = -40.0; music_a.play()
	var tw = create_tween(); tw.set_parallel(true)
	tw.tween_property(music_a, "volume_db", linear_to_db(maxf(music_vol, 0.001)), 2.0)
	tw.tween_property(music_b, "volume_db", -60.0, 2.0)
	tw.chain().tween_callback(music_b.stop)

func refresh_music_volume() -> void:
	music_a.volume_db = linear_to_db(maxf(music_vol, 0.001))
