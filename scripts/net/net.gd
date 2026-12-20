class_name Net
extends Node
## Optional online layer: shared-world presence + chat via the WebSocket relay in /server.
var game
var ws: WebSocketPeer
var connected = false
var status = "Çevrimdışı"
var my_id = -1
var peers = {}
var send_t = 0.0
var online = 0
var pname = "Yolcu"

func connect_to(url: String, name: String) -> void:
	disconnect_net(); pname = name; ws = WebSocketPeer.new()
	var err = ws.connect_to_url(url)
	status = "Bağlanıyor..." if err == OK else "Geçersiz adres"

func disconnect_net() -> void:
	if ws: ws.close(); ws = null
	connected = false; status = "Çevrimdışı"
	for p in peers.values(): p.node.queue_free()
	peers.clear()

func send(d: Dictionary) -> void:
	if ws and ws.get_ready_state() == WebSocketPeer.STATE_OPEN: ws.send_text(JSON.stringify(d))

func chat(text: String) -> void: send({"t": "chat", "text": text.left(200)})

func tick(dt: float) -> void:
	if ws == null: _update_peers(dt); return
	ws.poll()
	var st = ws.get_ready_state()
	if st == WebSocketPeer.STATE_OPEN:
		if not connected:
			connected = true; status = "Çevrimiçi"; send({"t": "join", "name": pname, "char": game.player.id}); game.ui.notify("Sunucuya bağlanıldı", "info")
		while ws.get_available_packet_count() > 0:
			var m = JSON.parse_string(ws.get_packet().get_string_from_utf8())
			if m is Dictionary: _on_msg(m)
		send_t -= dt
		if send_t <= 0:
			send_t = 0.1; var u = game.player
			send({"t": "st", "x": snappedf(u.global_position.x, 0.01), "y": snappedf(u.global_position.y, 0.01), "z": snappedf(u.global_position.z, 0.01), "r": snappedf(u.yaw, 0.01), "s": snappedf(u.speed_now, 0.1), "c": u.id})
	elif st == WebSocketPeer.STATE_CLOSED:
		if connected: game.ui.notify("Sunucu bağlantısı koptu", "warn")
		disconnect_net()
	_update_peers(dt)

func _on_msg(m: Dictionary) -> void:
	match m.get("t", ""):
		"welcome": my_id = int(m.id); online = int(m.count)
		"state":
			var list: Array = m.players; online = list.size()
			for s in list:
				var id = int(s.id)
				if id == my_id: continue
				var p = peers.get(id)
				if p == null or p.char != s.c:
					if p: p.node.queue_free()
					p = _add_peer(id, s)
				p.target = Vector3(s.x, s.y, s.z); p.yaw = float(s.r); p.speed = float(s.s); p.label.text = str(s.n); p.seen = Time.get_ticks_msec()
		"chat": game.ui.chat_message(str(m.name), str(m.text))
		"leave":
			var id = int(m.id)
			if peers.has(id): peers[id].node.queue_free(); peers.erase(id)

func _add_peer(id: int, s: Dictionary) -> Dictionary:
	var c: String = s.c if CharDB.CHARS.has(s.c) else "kael"
	var root = Node3D.new(); game.add_child(root)
	var cv = CharVisual.new(); root.add_child(cv); cv.setup(CharDB.CHARS[c].model, CharDB.CHARS[c].weapon, CharDB.ELEMENTS[CharDB.CHARS[c].element].color)
	var lbl = Label3D.new(); lbl.font_size = 40; lbl.outline_size = 10; lbl.pixel_size = 0.004; lbl.billboard = BaseMaterial3D.BILLBOARD_ENABLED; lbl.position.y = 2.1; lbl.modulate = Color(0.5, 0.95, 1); root.add_child(lbl)
	var p = {"node": root, "vis": cv, "label": lbl, "char": s.c, "target": Vector3(s.x, s.y, s.z), "yaw": 0.0, "speed": 0.0, "seen": Time.get_ticks_msec()}
	root.global_position = p.target; peers[id] = p; return p

func _update_peers(dt: float) -> void:
	for id in peers.keys():
		var p: Dictionary = peers[id]
		if Time.get_ticks_msec() - p.seen > 5000: p.node.queue_free(); peers.erase(id); continue
		p.node.global_position = p.node.global_position.lerp(p.target, 1.0 - exp(-10.0 * dt)); p.node.rotation.y = p.yaw
		p.vis.play("Sprint" if p.speed > 8 else ("Jog_Fwd" if p.speed > 0.5 else "Idle"))
