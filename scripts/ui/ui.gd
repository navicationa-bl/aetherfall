class_name UI
extends CanvasLayer
## All 2D interface: HUD, dialog, menus, build bar, touch controls, overlays.
const ACC := Color(0.95, 0.76, 0.19)
const CYAN := Color(0.31, 0.96, 1.0)
const BG := Color(0.04, 0.05, 0.08, 0.78)
var game
var root: Control
var theme_: Theme
var portraits = {}
var blockers = {}
# hud refs
var q_ch: Label; var q_text: Label; var q_prog: Label; var region_lbl: Label
var party_box: VBoxContainer; var party_rows = []
var hp_bar: ProgressBar; var hp_lbl: Label; var stam_bar: ProgressBar; var name_lbl: Label; var shield_lbl: Label
var sk_btn: Button; var ult_btn: Button; var sk_cd: Label; var ult_lbl: Label
var combo_lbl: Label; var prompt: Label; var notes: VBoxContainer; var loot_box: VBoxContainer
var boss_panel: Control; var boss_name: Label; var boss_bar_: ProgressBar; var boss_st: ProgressBar
var minimap: Control; var map_img: ImageTexture
var ebars: Control
var hud: Control
var dialog_panel: Control; var dlg_name: Label; var dlg_text: RichTextLabel; var dlg_por: TextureRect
var dlg_queue = null; var dlg_i = 0; var dlg_cb: Callable; var dlg_typing = 0.0
var menu_panel: Control; var menu_tabs: HBoxContainer; var menu_body: ScrollContainer; var menu_name = ""
var build_panel: Control; var build_items: HBoxContainer; var build_info: Label
var overlay_rift: ColorRect; var hurt_rect: ColorRect
var chat_panel: Control; var chat_log: RichTextLabel; var chat_in: LineEdit
var touch: Control
var sel_char = ""

func _ready() -> void:
	layer = 10
	theme_ = Theme.new(); theme_.default_font_size = 18
	var sb = StyleBoxFlat.new(); sb.bg_color = BG; sb.border_color = Color(1, 1, 1, 0.12); sb.set_border_width_all(1); sb.set_corner_radius_all(4); sb.set_content_margin_all(10)
	theme_.set_stylebox("panel", "PanelContainer", sb)
	var bn = StyleBoxFlat.new(); bn.bg_color = Color(1, 1, 1, 0.07); bn.border_color = Color(1, 1, 1, 0.18); bn.set_border_width_all(1); bn.set_corner_radius_all(4); bn.set_content_margin_all(8)
	var bh = bn.duplicate(); bh.bg_color = Color(ACC, 0.25); bh.border_color = ACC
	var bp = bh.duplicate(); bp.bg_color = Color(ACC, 0.45)
	var bd = bn.duplicate(); bd.bg_color = Color(0.2, 0.2, 0.2, 0.5)
	theme_.set_stylebox("normal", "Button", bn); theme_.set_stylebox("hover", "Button", bh); theme_.set_stylebox("pressed", "Button", bp); theme_.set_stylebox("disabled", "Button", bd); theme_.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	var pb_bg = StyleBoxFlat.new(); pb_bg.bg_color = Color(0, 0, 0, 0.55); pb_bg.set_corner_radius_all(2)
	theme_.set_stylebox("background", "ProgressBar", pb_bg)
	root = Control.new(); root.set_anchors_preset(Control.PRESET_FULL_RECT); root.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.theme = theme_; add_child(root)

func blocking() -> bool: return not blockers.is_empty()
func block(k: String, on: bool) -> void:
	if on: blockers[k] = true
	else: blockers.erase(k)

func pointer_over_ui() -> bool:
	var h = root.get_viewport().gui_get_hovered_control()
	return h != null and h != root and h.mouse_filter == Control.MOUSE_FILTER_STOP

# ---------- helpers ----------
func _lbl(text: String, size := 18, col := Color.WHITE) -> Label:
	var l = Label.new(); l.text = text; l.add_theme_font_size_override("font_size", size); l.add_theme_color_override("font_color", col)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8)); l.add_theme_constant_override("shadow_offset_y", 2); l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l
func _panel() -> PanelContainer: var p = PanelContainer.new(); p.mouse_filter = Control.MOUSE_FILTER_STOP; return p
func _bar(col: Color, h := 12.0) -> ProgressBar:
	var b = ProgressBar.new(); b.show_percentage = false; b.custom_minimum_size = Vector2(0, h); b.max_value = 1.0; b.step = 0.0
	var f = StyleBoxFlat.new(); f.bg_color = col; f.set_corner_radius_all(2); b.add_theme_stylebox_override("fill", f); b.mouse_filter = Control.MOUSE_FILTER_IGNORE; return b
func _btn(text: String, cb: Callable, size := 18) -> Button:
	var b = Button.new(); b.text = text; b.add_theme_font_size_override("font_size", size); b.pressed.connect(func(): game.audio.sfx("ui"); cb.call()); return b
func _anchor(c: Control, preset: int, off := Vector2.ZERO) -> void:
	c.set_anchors_and_offsets_preset(preset); c.position += off

# ---------- loading / title ----------
var load_root: Control; var load_bar: ProgressBar; var load_lbl: Label; var title_btns: VBoxContainer
func show_loading() -> void:
	load_root = ColorRect.new(); (load_root as ColorRect).color = Color(0.02, 0.025, 0.04); load_root.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(load_root)
	var bg = TextureRect.new(); bg.texture = load("res://icon.png"); bg.modulate = Color(1, 1, 1, 0.06); bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED; bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; bg.set_anchors_preset(Control.PRESET_FULL_RECT); load_root.add_child(bg)
	var v = VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.alignment = BoxContainer.ALIGNMENT_CENTER; v.custom_minimum_size = Vector2(700, 400); v.position -= Vector2(350, 200); load_root.add_child(v)
	var t1 = _lbl("A E T H E R F A L L", 72, Color(0.9, 0.92, 1)); t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t1)
	var t2 = _lbl("S I L V E R   M E R I D I A N", 22, ACC); t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(t2)
	var sp = Control.new(); sp.custom_minimum_size = Vector2(0, 50); v.add_child(sp)
	title_btns = VBoxContainer.new(); title_btns.alignment = BoxContainer.ALIGNMENT_CENTER; title_btns.visible = false; title_btns.add_theme_constant_override("separation", 12); v.add_child(title_btns)
	load_bar = _bar(CYAN, 4); load_bar.custom_minimum_size = Vector2(500, 4); v.add_child(load_bar)
	load_lbl = _lbl("Yükleniyor...", 16, Color(0.6, 0.65, 0.75)); load_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; v.add_child(load_lbl)
	var foot = _lbl("Godot 4 · VRoid (CC0/serbest) · Quaternius & Poly Haven (CC0) · v2.0", 13, Color(0.4, 0.43, 0.5)); _anchor(foot, Control.PRESET_CENTER_BOTTOM, Vector2(-220, -30)); load_root.add_child(foot)

func set_loading(p: float, t: String) -> void: load_bar.value = p; load_lbl.text = t

func show_title(has_save: bool, on_start: Callable) -> void:
	load_bar.visible = false; load_lbl.visible = false; title_btns.visible = true
	if has_save: var b = _btn("Devam Et", func(): on_start.call(false), 24); b.custom_minimum_size = Vector2(320, 54); title_btns.add_child(b)
	var nb = _btn("Yeni Oyun", func(): on_start.call(true), 24); nb.custom_minimum_size = Vector2(320, 54); title_btns.add_child(nb)
	var qb = _btn("Grafik: %s" % {"low": "Düşük", "medium": "Orta", "high": "Yüksek"}.get(game.quality, game.quality), func(): pass, 16); qb.disabled = true; title_btns.add_child(qb)
	var xb = _btn("Çıkış", func(): get_tree().quit(), 18); title_btns.add_child(xb)
	for c in title_btns.get_children(): (c as Control).size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func hide_title() -> void: load_root.queue_free(); build_hud()

# ---------- HUD ----------
func build_hud() -> void:
	hud = Control.new(); hud.set_anchors_preset(Control.PRESET_FULL_RECT); hud.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(hud)
	overlay_rift = ColorRect.new(); overlay_rift.color = Color(0.45, 0.2, 0.9, 0.0); overlay_rift.set_anchors_preset(Control.PRESET_FULL_RECT); overlay_rift.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(overlay_rift)
	hurt_rect = ColorRect.new(); hurt_rect.color = Color(0.8, 0.05, 0.1, 0.0); hurt_rect.set_anchors_preset(Control.PRESET_FULL_RECT); hurt_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(hurt_rect)
	ebars = Control.new(); ebars.set_anchors_preset(Control.PRESET_FULL_RECT); ebars.mouse_filter = Control.MOUSE_FILTER_IGNORE; ebars.draw.connect(_draw_ebars); hud.add_child(ebars)
	# quest
	var qp = _panel(); qp.position = Vector2(20, 20); qp.custom_minimum_size = Vector2(380, 0); hud.add_child(qp)
	var qv = VBoxContainer.new(); qp.add_child(qv)
	q_ch = _lbl("", 13, ACC); qv.add_child(q_ch); q_text = _lbl("", 20); q_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; q_text.custom_minimum_size = Vector2(360, 0); qv.add_child(q_text); q_prog = _lbl("", 14, Color(0.65, 0.7, 0.8)); qv.add_child(q_prog)
	region_lbl = _lbl("", 14, Color(0.75, 0.8, 0.9)); region_lbl.position = Vector2(24, 140); hud.add_child(region_lbl)
	# minimap
	minimap = Control.new(); minimap.custom_minimum_size = Vector2(210, 210); minimap.size = Vector2(210, 210); _anchor(minimap, Control.PRESET_TOP_RIGHT, Vector2(-230, 20)); minimap.draw.connect(_draw_minimap); minimap.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(minimap)
	_make_map_texture()
	# menu buttons
	var hb = HBoxContainer.new(); _anchor(hb, Control.PRESET_TOP_RIGHT, Vector2(-640, 24)); hb.add_theme_constant_override("separation", 6); hud.add_child(hb)
	for b in [["Karakter", "character"], ["Harita", "map"], ["Envanter", "inventory"], ["Hikâye", "story"], ["İnşa", "build"], ["Menü", "settings"]]:
		var bt = _btn(b[0], _hud_btn.bind(b[1]), 15); hb.add_child(bt)
	# party
	party_box = VBoxContainer.new(); _anchor(party_box, Control.PRESET_CENTER_RIGHT, Vector2(-250, -160)); party_box.add_theme_constant_override("separation", 8); hud.add_child(party_box)
	# main bars
	var mb = VBoxContainer.new(); _anchor(mb, Control.PRESET_CENTER_BOTTOM, Vector2(-260, -90)); mb.custom_minimum_size = Vector2(520, 0); hud.add_child(mb)
	name_lbl = _lbl("", 17); name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mb.add_child(name_lbl)
	hp_bar = _bar(Color(0.3, 0.85, 0.5), 14); mb.add_child(hp_bar); hp_lbl = _lbl("", 12); hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; hp_bar.add_child(hp_lbl); hp_lbl.set_anchors_preset(Control.PRESET_FULL_RECT); hp_lbl.position.y = -3
	stam_bar = _bar(ACC, 4); mb.add_child(stam_bar); shield_lbl = _lbl("", 13, Color(0.6, 0.85, 1)); shield_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; mb.add_child(shield_lbl)
	# skills
	var sk = HBoxContainer.new(); _anchor(sk, Control.PRESET_BOTTOM_RIGHT, Vector2(-480, -150)); sk.add_theme_constant_override("separation", 14); hud.add_child(sk)
	sk_btn = _btn("E", func(): game.inp.pressed["skill"] = true, 22); sk_btn.custom_minimum_size = Vector2(96, 96); sk.add_child(sk_btn)
	sk_cd = _lbl("", 26); sk_cd.set_anchors_preset(Control.PRESET_CENTER); sk_cd.position -= Vector2(14, 16); sk_btn.add_child(sk_cd)
	ult_btn = _btn("Q", func(): game.inp.pressed["ult"] = true, 26); ult_btn.custom_minimum_size = Vector2(120, 120); sk.add_child(ult_btn)
	ult_lbl = _lbl("", 14); ult_lbl.position = Vector2(8, 90); ult_btn.add_child(ult_lbl)
	for b in [sk_btn, ult_btn]: b.focus_mode = Control.FOCUS_NONE
	combo_lbl = _lbl("", 54, ACC); _anchor(combo_lbl, Control.PRESET_CENTER_RIGHT, Vector2(-430, -220)); hud.add_child(combo_lbl)
	prompt = _lbl("", 20); _anchor(prompt, Control.PRESET_CENTER, Vector2(120, 80)); hud.add_child(prompt)
	notes = VBoxContainer.new(); _anchor(notes, Control.PRESET_CENTER_TOP, Vector2(-300, 110)); notes.custom_minimum_size = Vector2(600, 0); notes.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(notes)
	loot_box = VBoxContainer.new(); _anchor(loot_box, Control.PRESET_CENTER_LEFT, Vector2(24, -40)); loot_box.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(loot_box)
	# boss
	boss_panel = VBoxContainer.new(); _anchor(boss_panel, Control.PRESET_CENTER_TOP, Vector2(-360, 26)); boss_panel.custom_minimum_size = Vector2(720, 0); boss_panel.visible = false; hud.add_child(boss_panel)
	boss_name = _lbl("", 20, Color(1, 0.8, 0.85)); boss_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; boss_panel.add_child(boss_name)
	boss_bar_ = _bar(Color(1, 0.25, 0.4), 14); boss_panel.add_child(boss_bar_); boss_st = _bar(Color.WHITE, 4); boss_panel.add_child(boss_st)
	# chat
	chat_panel = _panel(); _anchor(chat_panel, Control.PRESET_BOTTOM_LEFT, Vector2(20, -320)); chat_panel.custom_minimum_size = Vector2(380, 180); chat_panel.visible = false; hud.add_child(chat_panel)
	var cv = VBoxContainer.new(); chat_panel.add_child(cv)
	chat_log = RichTextLabel.new(); chat_log.bbcode_enabled = true; chat_log.custom_minimum_size = Vector2(360, 130); chat_log.scroll_following = true; cv.add_child(chat_log)
	chat_in = LineEdit.new(); chat_in.placeholder_text = "Mesaj yaz, Enter..."; cv.add_child(chat_in)
	chat_in.text_submitted.connect(func(t):
		if t.strip_edges() != "":
			if game.net.connected: game.net.chat(t)
			else: chat_message("Sistem", "Çevrimdışısın. Ayarlar > Çevrimiçi bölümünden bir sunucuya bağlan.")
		chat_in.text = ""; chat_in.release_focus(); game.inp.text_focus = false)
	_build_dialog(); _build_menu(); _build_buildbar()
	if game.inp.is_touch: _build_touch()
	build_party_hud()

func _make_map_texture() -> void:
	var S = 256; var img = Image.create(S, S, false, Image.FORMAT_RGB8)
	for j in S:
		for i in S:
			var x = (float(i) / S - 0.5) * Layout.SIZE; var z = (float(j) / S - 0.5) * Layout.SIZE; var h = Terrain.height_at(x, z)
			var c: Color
			if h < 0.0: c = Color(0.08, 0.2, 0.32).lerp(Color(0.04, 0.1, 0.2), clampf(-h / 16.0, 0, 1))
			elif Layout.in_city(x, z): c = Color(0.36, 0.38, 0.45)
			else:
				var t = clampf(h / 120.0, 0, 1); c = Color(0.25, 0.42, 0.22).lerp(Color(0.75, 0.72, 0.68), t)
				var sh = clampf((Terrain.height_at(x + 3, z) - h) * -0.08, -0.12, 0.12); c = c.lightened(sh) if sh > 0 else c.darkened(-sh)
			if Vector2(x - Layout.PALACE.x, z - Layout.PALACE.z).length() < 45: c = Color(0.85, 0.85, 0.92)
			img.set_pixel(i, j, c)
	map_img = ImageTexture.create_from_image(img)

func w2m(x: float, z: float, S: float) -> Vector2: return Vector2((x / Layout.SIZE + 0.5) * S, (z / Layout.SIZE + 0.5) * S)

func _draw_minimap() -> void:
	var W = 210.0; var c = Vector2(W, W) * 0.5; var p: Vector3 = game.player.global_position
	var zoom = 5.0; var S = 256.0 * zoom / 256.0 * Layout.SIZE / Layout.SIZE * 1.0
	var scale_ = 4.2 # pixels per world unit*?
	var ppu = W / 220.0 # minimap shows ~220m
	minimap.draw_circle(c, W * 0.5 + 3, Color(1, 1, 1, 0.35)); minimap.draw_circle(c, W * 0.5, Color(0.06, 0.07, 0.1))
	# texture region
	var tex_ppu = 256.0 / Layout.SIZE
	var src_size = Vector2(220, 220) * tex_ppu
	var src = Rect2(w2m(p.x, p.z, 256.0) - src_size * 0.5, src_size)
	minimap.draw_set_transform(c, game.cam_yaw - PI + PI, Vector2.ONE)
	minimap.draw_texture_rect_region(map_img, Rect2(-Vector2(W, W) * 0.5, Vector2(W, W)), src)
	var dot = func(x: float, z: float, col: Color, r := 4.0):
		var v = (Vector2(x - p.x, z - p.z)) * ppu
		if v.length() < W * 0.5 - 4: minimap.draw_circle(v, r, col)
	for w in game.world.waypoints: dot.call(w.pos.x, w.pos.z, CYAN if game.active_waypoints.has(w.id) else Color(0.4, 0.4, 0.5), 5.0)
	for r in game.world.rifts: if not game.closed_rifts.has(r.id): dot.call(r.pos.x, r.pos.z, Color(0.7, 0.45, 1), 5.0)
	for n in game.npcs: dot.call(n.pos.x, n.pos.z, Color(0.5, 1, 0.6), 3.5)
	for e in game.enemies: if e.alive: dot.call(e.global_position.x, e.global_position.z, Color(1, 0.3, 0.45) if e.is_boss else Color(1, 0.2, 0.3), 6.0 if e.is_boss else 3.0)
	for u in game.party: if u != game.player: dot.call(u.global_position.x, u.global_position.z, Color.WHITE, 3.0)
	for pr in game.net.peers.values(): dot.call(pr.node.global_position.x, pr.node.global_position.z, CYAN, 4.0)
	var tg = game.story.target
	if tg:
		var v = Vector2(tg.x - p.x, tg.z - p.z) * ppu
		if v.length() > W * 0.5 - 8: v = v.normalized() * (W * 0.5 - 8)
		minimap.draw_circle(v, 6, ACC)
	minimap.draw_set_transform(c, 0, Vector2.ONE)
	var a = game.player.rotation.y - game.cam_yaw
	var pts = PackedVector2Array([Vector2(0, -10).rotated(-a), Vector2(7, 7).rotated(-a), Vector2(0, 3).rotated(-a), Vector2(-7, 7).rotated(-a)])
	minimap.draw_colored_polygon(pts, ACC)
	minimap.draw_string(ThemeDB.fallback_font, Vector2(-5, 0) + Vector2(0, -1).rotated(game.cam_yaw) * (W * 0.5 - 12) + Vector2(0, 5), "K", HORIZONTAL_ALIGNMENT_LEFT, -1, 14)

func build_party_hud() -> void:
	if party_box == null: return
	for c in party_box.get_children(): c.queue_free()
	party_rows.clear()
	var i = 0
	for u in game.party:
		var row = _panel(); row.custom_minimum_size = Vector2(230, 0)
		var h = HBoxContainer.new(); row.add_child(h)
		var k = _lbl(str(i + 1), 16, ACC); h.add_child(k)
		var tr = TextureRect.new(); tr.texture = portraits.get(u.id); tr.custom_minimum_size = Vector2(52, 52); tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; h.add_child(tr)
		var v = VBoxContainer.new(); v.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(v)
		v.add_child(_lbl(u.def.name, 14)); v.add_child(_lbl("Sv. %d · %s" % [u.level, CharDB.ELEMENTS[u.element].name], 11, Color(0.65, 0.7, 0.8)))
		var hb = _bar(Color(0.3, 0.85, 0.5), 6); v.add_child(hb); var eb = _bar(CharDB.ELEMENTS[u.element].color, 3); v.add_child(eb)
		row.gui_input.connect((func(e, idx): if e is InputEventMouseButton and e.pressed: game.swap_to(idx)).bind(i))
		party_box.add_child(row); party_rows.append({"row": row, "hp": hb, "en": eb}); i += 1
	on_swap()

func on_swap() -> void:
	var u = game.player; if u == null or name_lbl == null: return
	name_lbl.text = "%s   Sv. %d · %s" % [u.def.name, u.level, u.def.title]
	sk_btn.tooltip_text = u.def.skill.name; ult_lbl.text = u.def.ult.name
	var col: Color = CharDB.ELEMENTS[u.element].color
	for b in [sk_btn, ult_btn]: b.add_theme_color_override("font_color", col)
	for i in party_rows.size():
		var sb = StyleBoxFlat.new(); sb.bg_color = BG if i != game.active_idx else Color(ACC, 0.18); sb.border_color = ACC if i == game.active_idx else Color(1, 1, 1, 0.12); sb.set_border_width_all(2 if i == game.active_idx else 1); sb.set_corner_radius_all(4); sb.set_content_margin_all(6)
		party_rows[i].row.add_theme_stylebox_override("panel", sb)

func tick(dt: float) -> void:
	if hud == null: return
	var u = game.player
	hp_bar.value = u.hp / u.max_hp; hp_lbl.text = "%d / %d" % [int(u.hp), u.max_hp]; stam_bar.value = game.stamina / 100.0
	shield_lbl.text = "Kalkan %d" % int(u.shield) if u.shield > 1 else ""
	sk_cd.text = "%.1f" % u.skill_cd if u.skill_cd > 0 else ""; sk_btn.modulate = Color(0.6, 0.6, 0.6) if u.skill_cd > 0 else Color.WHITE
	ult_btn.text = "Q\n%d%%" % int(u.energy) if u.energy < 100 else "Q\nHAZIR"
	ult_btn.modulate = Color(1.3, 1.2, 0.8) if u.energy >= 100 else Color(0.8, 0.8, 0.8)
	for i in party_rows.size():
		var m = game.party[i]; party_rows[i].hp.value = m.hp / m.max_hp; party_rows[i].en.value = m.energy / 100.0; party_rows[i].row.modulate = Color(1, 1, 1, 1) if m.alive else Color(0.5, 0.5, 0.5, 0.6)
	var names = {"city": Layout.CITY.name, "palace": Layout.PALACE.name, "outpost": Layout.OUTPOST.name, "wilds": "Talvera Vahşi Doğası"}
	region_lbl.text = "%s · %s   %s" % [names.get(game.region, ""), game.world.sky.hour_string(), ("● Çevrimiçi (%d)" % game.net.online) if game.net.connected else ""]
	minimap.queue_redraw(); ebars.queue_redraw()
	var b = game.boss_active
	if b and is_instance_valid(b): boss_bar_.value = maxf(0, b.hp / b.max_hp); boss_st.value = 1.0 if b.broken_t > 0 else b.stagger / b.max_stagger
	overlay_rift.color.a = lerpf(overlay_rift.color.a, 0.16 if (game.rift_t > 0 or game.eclipse_t > 0) else 0.0, 1.0 - exp(-10 * dt))
	hurt_rect.color.a = maxf(game.hurt_flash * 0.25, (0.12 + sin(Time.get_ticks_msec() * 0.005) * 0.05) if u.hp / u.max_hp < 0.3 else 0.0)
	if dlg_queue != null and dlg_typing >= 0:
		dlg_typing += dt * 45.0
		dlg_text.visible_characters = int(dlg_typing)
		if dlg_typing >= dlg_text.get_total_character_count(): dlg_typing = -1.0; dlg_text.visible_characters = -1
	if touch: _touch_tick()

func _draw_ebars() -> void:
	var cam: Camera3D = game.cam
	for e in game.enemies:
		if not e.alive or e.is_boss: continue
		var d: float = e.global_position.distance_to(game.player.global_position)
		if d > 32 or (not e.aggro and e.hp == e.max_hp): continue
		var wp: Vector3 = e.global_position + Vector3(0, e.height * e.T.get("scale", 1.0) * 0.6 + 0.8, 0)
		if cam.is_position_behind(wp): continue
		var sp = cam.unproject_position(wp); var w = 80.0
		ebars.draw_rect(Rect2(sp - Vector2(w * 0.5, 0), Vector2(w, 6)), Color(0, 0, 0, 0.6))
		ebars.draw_rect(Rect2(sp - Vector2(w * 0.5, 0), Vector2(w * maxf(0, e.hp / e.max_hp), 6)), Color(1, 0.25, 0.35))
		ebars.draw_rect(Rect2(sp - Vector2(w * 0.5, -7), Vector2(w * (1.0 if e.broken_t > 0 else e.stagger / e.max_stagger), 2)), Color.WHITE)
		if game.lock_target == e: ebars.draw_rect(Rect2(sp - Vector2(w * 0.5 + 2, 2), Vector2(w + 4, 10)), ACC, false, 2.0)
		var txt = "Sv.%d %s" % [e.level, e.T.name]
		ebars.draw_string(ThemeDB.fallback_font, sp - Vector2(w * 0.5, 6), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(1, 0.85, 0.88))
		if e.aura: ebars.draw_circle(sp + Vector2(w * 0.5 + 8, 3), 5, CharDB.ELEMENTS[e.aura.el].color)

func set_quest(ch: String, t: String, p: String) -> void:
	if q_ch: q_ch.text = ch.to_upper(); q_text.text = t; q_prog.text = p
func show_prompt(t: String) -> void:
	if prompt: prompt.text = ("[F] " if not game.inp.is_touch else "") + t if t != "" else ""
func notify(text: String, kind := "info") -> void:
	if notes == null: return
	var col = {"boss": Color(1, 0.6, 0.7), "victory": ACC, "level": Color(0.6, 1, 0.5), "warn": Color(1, 0.7, 0.42), "join": CYAN}.get(kind, Color.WHITE)
	var size = {"boss": 26, "victory": 40, "join": 24}.get(kind, 20)
	var l = _lbl(text, size, col); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; notes.add_child(l)
	var tw = create_tween(); tw.tween_interval(2.6); tw.tween_property(l, "modulate:a", 0.0, 0.5); tw.tween_callback(l.queue_free)
	while notes.get_child_count() > 4: notes.get_child(0).free()
func loot(items: Dictionary) -> void:
	if loot_box == null: return
	for k in items:
		if int(items[k]) <= 0: continue
		var nm: String = "Kredi" if k == "credits" else Factory.ITEMS.get(k, {"name": k}).name
		var l = _lbl("+%d %s" % [items[k], nm], 15, ACC if k == "credits" else Factory.ITEMS.get(k, {"color": Color.WHITE}).color); loot_box.add_child(l)
		var tw = create_tween(); tw.tween_interval(2.5); tw.tween_property(l, "modulate:a", 0.0, 0.5); tw.tween_callback(l.queue_free)
	while loot_box.get_child_count() > 7: loot_box.get_child(0).free()
func combo_count(n: int) -> void: if combo_lbl: combo_lbl.text = ("%d KOMBO" % n) if n > 2 else ""
func boss_bar(e) -> void:
	if boss_panel == null: return
	boss_panel.visible = e != null
	if e: boss_name.text = "%s · Sv.%d" % [e.T.name, e.level]
func _flash_text(text: String, col: Color, size: int, dur: float) -> void:
	var l = _lbl(text, size, col); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP); l.position = Vector2(root.size.x * 0.5 - 400, root.size.y * 0.28); l.custom_minimum_size = Vector2(800, 0); hud.add_child(l)
	l.modulate.a = 0.0; var tw = create_tween(); tw.tween_property(l, "modulate:a", 1.0, 0.15); tw.tween_interval(dur); tw.tween_property(l, "modulate:a", 0.0, 0.4); tw.tween_callback(l.queue_free)
func perfect_dodge() -> void: _flash_text("YARIK ZAMANI", Color(0.85, 0.7, 1), 56, 1.2)
func chapter_card(title: String) -> void: if hud: _flash_text(title, Color(0.95, 0.95, 1), 46, 2.8)
func tutorial(text: String) -> void:
	if hud == null: return
	var p = _panel(); var l = _lbl(text, 17); l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.custom_minimum_size = Vector2(700, 0); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; p.add_child(l)
	p.position = Vector2(root.size.x * 0.5 - 370, 190); p.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(p)
	var tw = create_tween(); tw.tween_interval(9.0); tw.tween_property(p, "modulate:a", 0.0, 0.6); tw.tween_callback(p.queue_free)
func ult_cutin(u) -> void:
	var col: Color = CharDB.ELEMENTS[u.element].color
	var band = ColorRect.new(); band.color = Color(0, 0, 0, 0.8); band.size = Vector2(root.size.x, 170); band.position = Vector2(-root.size.x, root.size.y * 0.5 - 85); band.mouse_filter = Control.MOUSE_FILTER_IGNORE; hud.add_child(band)
	var tr = TextureRect.new(); tr.texture = portraits.get(u.id); tr.size = Vector2(160, 160); tr.position = Vector2(root.size.x * 0.22, 5); tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; band.add_child(tr)
	var n = _lbl(u.def.name.to_upper(), 20, col); n.position = Vector2(root.size.x * 0.22 + 180, 40); band.add_child(n)
	var s = _lbl(u.def.ult.name, 50); s.position = Vector2(root.size.x * 0.22 + 180, 70); band.add_child(s)
	var line = ColorRect.new(); line.color = col; line.size = Vector2(root.size.x, 3); band.add_child(line)
	var tw = create_tween(); tw.tween_property(band, "position:x", 0.0, 0.18).set_trans(Tween.TRANS_CUBIC); tw.tween_interval(0.55); tw.tween_property(band, "position:x", root.size.x, 0.2); tw.tween_callback(band.queue_free)
func game_over(cb: Callable) -> void:
	block("go", true); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var p = ColorRect.new(); p.color = Color(0.15, 0, 0.05, 0.85); p.set_anchors_preset(Control.PRESET_FULL_RECT); root.add_child(p)
	var v = VBoxContainer.new(); v.set_anchors_and_offsets_preset(Control.PRESET_CENTER); v.position -= Vector2(200, 80); p.add_child(v)
	v.add_child(_lbl("TAKIM YENİLDİ", 48, Color(1, 0.45, 0.55))); v.add_child(_lbl("Pusula seni son ışınlanma noktasına çekiyor...", 18))
	v.add_child(_btn("Yeniden Doğ", func(): p.queue_free(); block("go", false); cb.call(); if not game.inp.is_touch: Input.mouse_mode = Input.MOUSE_MODE_CAPTURED))
func chat_message(n: String, t: String) -> void:
	if chat_panel == null: return
	chat_panel.visible = true; chat_log.append_text("[color=#4ff6ff]%s:[/color] %s\n" % [n.xml_escape(), t.xml_escape()])
func open_chat() -> void: chat_panel.visible = true; chat_in.grab_focus(); game.inp.text_focus = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

# ---------- dialog ----------
func _build_dialog() -> void:
	dialog_panel = Control.new(); dialog_panel.set_anchors_preset(Control.PRESET_FULL_RECT); dialog_panel.visible = false; root.add_child(dialog_panel)
	var shade = ColorRect.new(); shade.color = Color(0, 0, 0, 0.0); shade.set_anchors_preset(Control.PRESET_FULL_RECT); dialog_panel.add_child(shade)
	var grad = TextureRect.new(); var gt = GradientTexture2D.new(); var g = Gradient.new(); g.set_color(0, Color(0, 0, 0, 0)); g.set_color(1, Color(0, 0, 0, 0.9)); gt.gradient = g; gt.fill_from = Vector2(0, 0); gt.fill_to = Vector2(0, 1)
	grad.texture = gt; grad.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); grad.offset_top = -380; grad.mouse_filter = Control.MOUSE_FILTER_IGNORE; dialog_panel.add_child(grad)
	dlg_por = TextureRect.new(); dlg_por.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; dlg_por.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED; dlg_por.size = Vector2(210, 210)
	dlg_por.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); dlg_por.position = Vector2(80, -250); dialog_panel.add_child(dlg_por)
	var box = VBoxContainer.new(); box.set_anchors_preset(Control.PRESET_BOTTOM_LEFT); box.position = Vector2(320, -230); box.custom_minimum_size = Vector2(1100, 200); dialog_panel.add_child(box)
	dlg_name = _lbl("", 26, ACC); box.add_child(dlg_name)
	var sep = ColorRect.new(); sep.color = Color(1, 1, 1, 0.2); sep.custom_minimum_size = Vector2(1000, 1); box.add_child(sep)
	dlg_text = RichTextLabel.new(); dlg_text.fit_content = true; dlg_text.custom_minimum_size = Vector2(1000, 90); dlg_text.add_theme_font_size_override("normal_font_size", 24); dlg_text.mouse_filter = Control.MOUSE_FILTER_IGNORE; box.add_child(dlg_text)
	box.add_child(_lbl("▼ Devam (Tıkla / Boşluk / F)", 14, Color(0.6, 0.65, 0.75)))
	var skip = _btn("Atla ⏭", finish_dialog, 16); skip.set_anchors_preset(Control.PRESET_TOP_RIGHT); skip.position = Vector2(-140, 30); dialog_panel.add_child(skip)
	shade.gui_input.connect(func(e): if (e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT) or (e is InputEventScreenTouch and e.pressed): advance_dialog())

func dialog(lines: Array, cb: Callable) -> void:
	dlg_queue = lines; dlg_i = 0; dlg_cb = cb; block("dialog", true); dialog_panel.visible = true; Input.mouse_mode = Input.MOUSE_MODE_VISIBLE; _show_line()
func _show_line() -> void:
	var l: Array = dlg_queue[dlg_i]; dlg_name.text = l[0]; dlg_text.text = l[1]; dlg_text.visible_characters = 0; dlg_typing = 0.0
	var tex = _portrait_for(l[0]); dlg_por.texture = tex; dlg_por.visible = tex != null
	game.audio.sfx("dialog")
func advance_dialog() -> void:
	if dlg_queue == null: return
	if dlg_typing >= 0: dlg_typing = -1.0; dlg_text.visible_characters = -1; return
	dlg_i += 1
	if dlg_i >= dlg_queue.size(): finish_dialog()
	else: _show_line()
func finish_dialog() -> void:
	if dlg_queue == null: return
	dlg_queue = null; dialog_panel.visible = false; block("dialog", false)
	if not game.inp.is_touch and not blocking(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if dlg_cb.is_valid(): dlg_cb.call()
func _unhandled_key_input(e: InputEvent) -> void:
	if dlg_queue != null and e.is_pressed() and (e as InputEventKey).physical_keycode in [KEY_SPACE, KEY_F, KEY_ENTER]: advance_dialog(); get_viewport().set_input_as_handled()
	if e.is_pressed() and (e as InputEventKey).physical_keycode == KEY_ESCAPE and menu_name != "": close_menu(); get_viewport().set_input_as_handled()
func _portrait_for(name: String):
	for id in CharDB.CHARS: if CharDB.CHARS[id].name == name: return portraits.get(id)
	if name == "Tüccar Pim": return portraits.get("pim")
	return null

# ---------- portraits ----------
func make_portraits() -> void:
	var list = {}
	for id in CharDB.CHARS: list[id] = CharDB.CHARS[id].model
	list["pim"] = "vivi"
	for id in list:
		var vp = SubViewport.new(); vp.size = Vector2i(256, 256); vp.transparent_bg = true; vp.render_target_update_mode = SubViewport.UPDATE_ONCE; vp.own_world_3d = true
		add_child(vp)
		var w = Node3D.new(); vp.add_child(w)
		var cv = CharVisual.new(); w.add_child(cv); cv.setup(list[id], "none", Color.WHITE); cv.rotation.y = 0.35; cv.anim.seek(0.5, true)
		var c = Camera3D.new(); c.fov = 22; w.add_child(c); c.position = Vector3(0.15, 1.42, 1.4); c.look_at(Vector3(0, 1.38, 0))
		var l = DirectionalLight3D.new(); l.rotation_degrees = Vector3(-30, 25, 0); l.light_energy = 1.4; w.add_child(l)
		var env = WorldEnvironment.new(); env.environment = Environment.new(); env.environment.background_mode = Environment.BG_CLEAR_COLOR; env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; env.environment.ambient_light_color = Color(0.9, 0.9, 1.0); env.environment.ambient_light_energy = 0.9; w.add_child(env)
		portraits[id] = vp.get_texture()

# ---------- build bar ----------
func _build_buildbar() -> void:
	build_panel = _panel(); build_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM); build_panel.position = Vector2(-560, -200); build_panel.custom_minimum_size = Vector2(1120, 170); build_panel.visible = false; root.add_child(build_panel)
	var v = VBoxContainer.new(); build_panel.add_child(v)
	build_items = HBoxContainer.new(); build_items.add_theme_constant_override("separation", 6); v.add_child(build_items)
	build_info = _lbl("", 15, Color(0.75, 0.8, 0.9)); v.add_child(build_info)
	var h = HBoxContainer.new(); v.add_child(h)
	h.add_child(_btn("⟳ Döndür (R)", func(): game.factory.rot = (game.factory.rot + 1) % 4, 15))
	h.add_child(_btn("✖ Yıkım (X)", func(): game.factory.demolish = not game.factory.demolish, 15))
	h.add_child(_btn("Çık (B)", func(): game.toggle_build(false), 15))
func build_bar(on: bool) -> void:
	build_panel.visible = on
	if on: _render_build_items()
	for c in [sk_btn, ult_btn]: c.visible = not on
func _cost_text(cost: Dictionary) -> String:
	var parts = []
	for k in cost: parts.append("%d %s" % [cost[k], "Kredi" if k == "credits" else Factory.ITEMS[k].name])
	return " · ".join(parts)
func _render_build_items() -> void:
	for c in build_items.get_children(): c.queue_free()
	for k in Factory.BUILDINGS:
		var B: Dictionary = Factory.BUILDINGS[k]
		var locked: bool = B.unlock > game.story.c
		var b = _btn("%s\n%s" % [B.name, "Bölüm %d" % B.unlock if locked else _cost_text(B.cost)], (func(kk): game.factory.selected = kk; game.factory.demolish = false; _render_build_items()).bind(k), 13)
		b.custom_minimum_size = Vector2(150, 70); b.disabled = locked
		if game.factory.selected == k: b.add_theme_color_override("font_color", ACC)
		build_items.add_child(b)
func build_hover(r) -> void:
	if not build_info: return
	var f = game.factory; var t: String = Factory.BUILDINGS[f.selected].desc
	if r and r.get("occ"):
		var o: Dictionary = r.occ; t = Factory.BUILDINGS[o.type].name
		if Factory.BUILDINGS[o.type].power > 0: t += " · Güçlü" if o.powered else " · GÜÇ YOK! Güç Direği kur"
		if o.type == "assembler": t += " · Tarif: %s (değiştirmek için tıkla)" % Factory.ITEMS[Factory.RECIPES.assembler[o.recipe].out].name
	build_info.text = ("[YIKIM MODU] " if f.demolish else "") + t + "   ·   Kredi: %d" % game.credits

# ---------- menus ----------
func _build_menu() -> void:
	menu_panel = ColorRect.new(); (menu_panel as ColorRect).color = Color(0.03, 0.04, 0.07, 0.96); menu_panel.set_anchors_preset(Control.PRESET_FULL_RECT); menu_panel.visible = false; root.add_child(menu_panel)
	var v = VBoxContainer.new(); v.set_anchors_preset(Control.PRESET_FULL_RECT); v.offset_left = 30; v.offset_right = -30; v.offset_top = 20; v.offset_bottom = -20; menu_panel.add_child(v)
	var top = HBoxContainer.new(); v.add_child(top)
	menu_tabs = HBoxContainer.new(); menu_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL; menu_tabs.add_theme_constant_override("separation", 6); top.add_child(menu_tabs)
	top.add_child(_btn("✕ Kapat", close_menu, 18))
	menu_body = ScrollContainer.new(); menu_body.size_flags_vertical = Control.SIZE_EXPAND_FILL; v.add_child(menu_body)
func _hud_btn(k: String) -> void:
	if k == "build": game.toggle_build(game.mode != "build")
	else: open_menu(k)
func toggle_menu(n: String) -> void:
	if menu_name != "": close_menu()
	else: open_menu(n)
func open_menu(n: String) -> void:
	if dlg_queue != null: return
	menu_name = n; menu_panel.visible = true; block("menu", true); Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for c in menu_tabs.get_children(): c.queue_free()
	var tabs = [["character", "Karakterler"], ["inventory", "Envanter"], ["map", "Harita"], ["story", "Hikâye"], ["factory", "Fabrika"], ["settings", "Ayarlar"]]
	if n == "shop": tabs.push_front(["shop", "Pim'in Dükkânı"])
	for t in tabs:
		var b = _btn(t[1], (func(k): open_menu(k)).bind(t[0]), 18)
		if t[0] == n: b.add_theme_color_override("font_color", ACC)
		menu_tabs.add_child(b)
	for c in menu_body.get_children(): c.queue_free()
	var body = VBoxContainer.new(); body.size_flags_horizontal = Control.SIZE_EXPAND_FILL; body.add_theme_constant_override("separation", 8); menu_body.add_child(body)
	match n:
		"character": _menu_character(body)
		"inventory": _menu_inventory(body)
		"map": _menu_map(body)
		"story": _menu_story(body)
		"factory": _menu_factory(body)
		"settings": _menu_settings(body)
		"shop": _menu_shop(body)
func close_menu() -> void:
	menu_name = ""; menu_panel.visible = false; block("menu", false); game.audio.sfx("ui_back"); game.save_game()
	if not game.inp.is_touch and not blocking(): Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
func _h(text: String) -> Label: return _lbl(text, 16, ACC)

func _menu_character(body: VBoxContainer) -> void:
	if sel_char == "": sel_char = game.player.id
	var h = HBoxContainer.new(); h.add_theme_constant_override("separation", 24); body.add_child(h)
	var list = VBoxContainer.new(); list.custom_minimum_size = Vector2(330, 0); h.add_child(list)
	for id in CharDB.CHARS:
		var c: Dictionary = CharDB.CHARS[id]; var un: bool = game.unlocked.has(id)
		var row = HBoxContainer.new(); list.add_child(row)
		var tr = TextureRect.new(); tr.texture = portraits.get(id); tr.custom_minimum_size = Vector2(56, 56); tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; row.add_child(tr)
		var b = _btn("%s\n%s · %s" % [c.name, "★".repeat(c.rarity), CharDB.ELEMENTS[c.element].name] if un else "%s\n(Kilitli)" % c.name, (func(k): sel_char = k; open_menu("character")).bind(id), 15)
		b.custom_minimum_size = Vector2(210, 56); b.alignment = HORIZONTAL_ALIGNMENT_LEFT; row.add_child(b)
		if id == sel_char: b.add_theme_color_override("font_color", ACC)
		if un:
			var cb = CheckBox.new(); cb.button_pressed = game.team.has(id); cb.tooltip_text = "Takımda"; row.add_child(cb)
			cb.toggled.connect((func(on, k):
				var t: Array = game.team.duplicate()
				if on and not t.has(k):
					if t.size() >= 4: notify("Takım en fazla 4 kişi", "warn"); open_menu("character"); return
					t.append(k)
				elif not on: t.erase(k)
				if t.is_empty(): open_menu("character"); return
				game.set_team(t); build_party_hud(); open_menu("character")).bind(id))
	list.add_child(_lbl("Kutucuk: takım (en fazla 4). Tüm takım sahada birlikte savaşır; 1-4 ile kontrolü değiştirirsin.", 13, Color(0.6, 0.65, 0.75)))
	var c: Dictionary = CharDB.CHARS[sel_char]
	var por = TextureRect.new(); por.texture = portraits.get(sel_char); por.custom_minimum_size = Vector2(360, 360); por.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; h.add_child(por)
	var d = VBoxContainer.new(); d.size_flags_horizontal = Control.SIZE_EXPAND_FILL; h.add_child(d)
	d.add_child(_lbl("%s · %s · %s" % [CharDB.ELEMENTS[c.element].name, c.role, "★".repeat(c.rarity)], 15, CharDB.ELEMENTS[c.element].color))
	d.add_child(_lbl(c.name, 36)); d.add_child(_lbl(c.title, 18, Color(0.65, 0.7, 0.8)))
	var bio = _lbl(c.bio, 16); bio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; bio.custom_minimum_size = Vector2(600, 0); d.add_child(bio)
	var unit = null
	for u in game.party: if u.id == sel_char: unit = u
	if unit:
		d.add_child(_h("SEVİYE %d  (%d / %d XP)" % [unit.level, unit.xp, unit.xp_needed()]))
		var st: Dictionary = unit.stats
		d.add_child(_lbl("Can %d   ·   Saldırı %d   ·   Savunma %d   ·   Kritik %d%%   ·   Kritik Hasar %d%%" % [st.hp, st.atk, st.def, int(st.crit * 100), int(st.crit_dmg * 100)], 17))
	else:
		d.add_child(_lbl("Geliştirmek için takıma ekle." if game.unlocked.has(sel_char) else "Bu karakter hikâyede ilerledikçe katılacak.", 16, Color(0.6, 0.65, 0.75)))
	d.add_child(_h("YETENEKLER"))
	d.add_child(_lbl("[Sol tık] Kombo zinciri", 15))
	var s1 = _lbl("[E] %s — %s (%ds)" % [c.skill.name, c.skill.desc, int(c.skill.cd)], 15); s1.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s1.custom_minimum_size = Vector2(600, 0); d.add_child(s1)
	var s2 = _lbl("[Q] %s — %s" % [c.ult.name, c.ult.desc], 15); s2.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; s2.custom_minimum_size = Vector2(600, 0); d.add_child(s2)
	if unit:
		d.add_child(_h("GELİŞTİRME (FABRİKA MALZEMELERİ)"))
		var g: Dictionary = unit.gear
		var ups = [
			["Hızlı Eğitim", "train", {"credits": 200, "aurite_ingot": 3}, -1],
			["Silah", "weapon", {"credits": 200 * (g.get("weapon", 0) + 1), "ferrium_ingot": 3 * (g.get("weapon", 0) + 1), "component": int((g.get("weapon", 0) + 1) / 2)}, g.get("weapon", 0)],
			["Zırh", "armor", {"credits": 200 * (g.get("armor", 0) + 1), "aurite_ingot": 3 * (g.get("armor", 0) + 1)}, g.get("armor", 0)],
			["Eter Çekirdeği", "core", {"credits": 500 * (g.get("core", 0) + 1), "aether_cell": g.get("core", 0) + 1, "silver_core": int((g.get("core", 0) + 1) / 3)}, g.get("core", 0)],
			["Yetenek Seviyesi", "skill", {"credits": 300 * unit.skill_lv, "component": unit.skill_lv}, unit.skill_lv - 1],
		]
		for up in ups:
			var row = HBoxContainer.new(); d.add_child(row)
			var cost: Dictionary = {}
			for k in up[2]: if up[2][k] > 0: cost[k] = up[2][k]
			row.add_child(_lbl("%s %s" % [up[0], ("+%d" % up[3]) if up[3] >= 0 else ""], 16)); var sp = Control.new(); sp.custom_minimum_size = Vector2(20, 0); row.add_child(sp)
			row.add_child(_lbl(_cost_text(cost), 13, Color(0.65, 0.7, 0.8)))
			var maxed: bool = up[3] >= 10
			var b = _btn("Maks" if maxed else "Geliştir", (func(kind, cst):
				if not game.factory.can_afford(cst): return
				game.factory.pay(cst)
				match kind:
					"train": if unit.add_xp(int(unit.xp_needed() * 0.6)): notify("%s seviye %d!" % [unit.def.name, unit.level], "level")
					"skill": unit.skill_lv += 1
					_: unit.gear[kind] = unit.gear.get(kind, 0) + 1; var r: float = unit.hp / unit.max_hp; unit.recalc(); unit.hp = unit.max_hp * r
				game.audio.sfx("levelup"); build_party_hud(); open_menu("character")).bind(up[1], cost), 15)
			b.disabled = maxed or not game.factory.can_afford(cost); row.add_child(b)

func _menu_inventory(body: VBoxContainer) -> void:
	body.add_child(_h("KAYNAKLAR"))
	var grid = GridContainer.new(); grid.columns = 5; grid.add_theme_constant_override("h_separation", 12); body.add_child(grid)
	var cell = func(n: String, v: int, col: Color):
		var p = _panel(); p.custom_minimum_size = Vector2(220, 70); var vb = VBoxContainer.new(); p.add_child(vb); vb.add_child(_lbl(str(v), 26, col)); vb.add_child(_lbl(n, 13, Color(0.7, 0.75, 0.85))); grid.add_child(p)
	cell.call("Kredi", game.credits, ACC)
	for k in Factory.ITEMS: cell.call(Factory.ITEMS[k].name, int(game.inventory.get(k, 0)), Factory.ITEMS[k].color)
	body.add_child(_h("İSTATİSTİKLER"))
	body.add_child(_lbl("Yenilen düşman: %d   ·   Kusursuz kaçınma: %d   ·   Element reaksiyonu: %d   ·   Kapatılan yarık: %d/%d   ·   Açılan sandık: %d/%d   ·   Fabrika binası: %d" % [game.stats.get("kills", 0), game.stats.get("perfect", 0), game.stats.get("reactions", 0), game.closed_rifts.size(), Layout.RIFTS.size(), game.opened_chests.size(), Layout.CHESTS.size(), game.factory.grid.size()], 16))

func _menu_map(body: VBoxContainer) -> void:
	var S = 760.0
	var mp = Control.new(); mp.custom_minimum_size = Vector2(S, S); body.add_child(mp)
	mp.draw.connect(func():
		mp.draw_texture_rect(map_img, Rect2(Vector2.ZERO, Vector2(S, S)), false)
		for r in [Layout.OUTPOST, Layout.CITY, Layout.PALACE, Layout.WILDS, Layout.LAKE]: mp.draw_string(ThemeDB.fallback_font, w2m(r.x, r.z, S) + Vector2(-50, -18), r.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 16)
		for w in Layout.WAYPOINTS: mp.draw_circle(w2m(w.x, w.z, S), 9, CYAN if game.active_waypoints.has(w.id) else Color(0.4, 0.4, 0.5))
		for r in Layout.RIFTS: if not game.closed_rifts.has(r.id): mp.draw_circle(w2m(r.x, r.z, S), 7, Color(0.7, 0.45, 1))
		if game.story.target: mp.draw_circle(w2m(game.story.target.x, game.story.target.z, S), 10, ACC)
		mp.draw_circle(w2m(game.player.global_position.x, game.player.global_position.z, S), 7, Color.WHITE))
	mp.gui_input.connect(func(e):
		if e is InputEventMouseButton and e.pressed or e is InputEventScreenTouch and e.pressed:
			for w in Layout.WAYPOINTS:
				if w2m(w.x, w.z, S).distance_to(e.position) < 18:
					if not game.active_waypoints.has(w.id): notify("Önce bu noktayı ziyaret edip etkinleştir", "warn"); return
					if game.boss_active: notify("Patron savaşında ışınlanamazsın", "warn"); return
					close_menu(); game.teleport(w.x + 3, w.z + 3); return)
	body.add_child(_lbl("Mavi noktalar: ışınlanma noktaları (tıkla ve ışınlan) · Sarı: görev hedefi · Mor: Eter Yarığı", 14, Color(0.6, 0.65, 0.75)))

func _menu_story(body: VBoxContainer) -> void:
	for i in StoryDB.CHAPTERS.size():
		var ch: Dictionary = StoryDB.CHAPTERS[i]; var st: String = "Tamamlandı ✓" if i < game.story.c else ("Şu an: " + game.story.quest_text() if i == game.story.c else "Kilitli")
		var p = _panel(); var v = VBoxContainer.new(); p.add_child(v); v.add_child(_lbl(ch.title, 20, ACC if i == game.story.c else Color.WHITE)); v.add_child(_lbl(st, 14, Color(0.65, 0.7, 0.8))); body.add_child(p)
	var w = _lbl("Talvera; yarıklarla delik deşik olmuş bir gezegen. Doğuda neon ışıklı Neo-Halcyon anomalilerle boğuşuyor, ortada Meridyen Karakolu sınır kolonisi fabrikalarıyla ayakta kalmaya çalışıyor, batıdaki dağların üstünde ise Argent Sarayı'nın gümüş kanlı hanedanı sırlarını saklıyor. Sen, gökten düşen ve hafızasını yitirmiş \"Yolcu\"sun.", 15, Color(0.75, 0.8, 0.9))
	w.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; w.custom_minimum_size = Vector2(1000, 0); body.add_child(w)

func _menu_factory(body: VBoxContainer) -> void:
	var t = _lbl("1) Karakolun kuzeyindeki fabrika alanına git ve [B] ile inşa modunu aç.  2) Protokol Çekirdeği sadece yakın çevresine güç verir; Güç Direği ile genişlet.  3) Renkli cevher yataklarına Çıkarıcı kur; ok yönü çıkıştır.  4) Konveyörlerle cevheri Eritici'ye, külçeleri Montajcı'ya, sonuçları Depo Girişi'ne taşı. Depoya giren her şey envantere eklenir.  5) Makinelere tıklayarak döndür, Montajcının tarifini değiştir.", 16)
	t.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; t.custom_minimum_size = Vector2(1100, 0); body.add_child(t)
	for kind in ["smelter", "assembler"]:
		body.add_child(_h("ERİTİCİ TARİFLERİ" if kind == "smelter" else "MONTAJCI TARİFLERİ"))
		for r in Factory.RECIPES[kind]:
			var parts = []
			for k in r.in: parts.append("%d× %s" % [r.in[k], Factory.ITEMS[k].name])
			body.add_child(_lbl("%s  →  %s   (%ds)" % [" + ".join(parts), Factory.ITEMS[r.out].name, int(r.time)], 16))
	body.add_child(_h("ÜRETİM"))
	var parts = []
	for k in game.factory.produced: parts.append("%s: %d" % [Factory.ITEMS[k].name, game.factory.produced[k]])
	body.add_child(_lbl(" · ".join(parts) if parts.size() > 0 else "Henüz üretim yok.", 16))

func _menu_shop(body: VBoxContainer) -> void:
	body.add_child(_lbl("\"Her şeyin bir fiyatı var, yolcu. Benim fiyatlarım ise... makul!\"   Kredin: %d" % game.credits, 18, ACC))
	var offers = [["ferrium_ore", 10, 120], ["aurite_ore", 10, 180], ["argentum_ore", 5, 450], ["ferrium_ingot", 5, 260], ["aurite_ingot", 5, 380], ["component", 2, 600]]
	var sells = [["aurite_ingot", 45], ["ferrium_ingot", 35], ["component", 180], ["aether_cell", 500]]
	body.add_child(_h("SATIN AL"))
	for o in offers:
		var row = HBoxContainer.new(); body.add_child(row)
		row.add_child(_lbl("%d× %s — %d Kredi" % [o[1], Factory.ITEMS[o[0]].name, o[2]], 17))
		var b = _btn("Satın Al", (func(oo): if game.credits >= oo[2]: game.credits -= oo[2]; game.add_item(oo[0], oo[1]); game.audio.sfx("loot"); open_menu("shop")).bind(o), 15); b.disabled = game.credits < o[2]; row.add_child(b)
	body.add_child(_h("SAT"))
	for o in sells:
		var row = HBoxContainer.new(); body.add_child(row)
		row.add_child(_lbl("1× %s — %d Kredi (sende: %d)" % [Factory.ITEMS[o[0]].name, o[1], game.inventory.get(o[0], 0)], 17))
		var b = _btn("Sat", (func(oo): if game.inventory.get(oo[0], 0) > 0: game.inventory[oo[0]] -= 1; game.credits += oo[1]; open_menu("shop")).bind(o), 15); b.disabled = game.inventory.get(o[0], 0) < 1; row.add_child(b)

func _menu_settings(body: VBoxContainer) -> void:
	var s: Dictionary = game.settings
	var slider = func(label: String, key: String, mn: float, mx: float, cb := Callable()):
		var row = HBoxContainer.new(); body.add_child(row); var l = _lbl(label, 16); l.custom_minimum_size = Vector2(280, 0); row.add_child(l)
		var hs = HSlider.new(); hs.min_value = mn; hs.max_value = mx; hs.step = 0.05; hs.value = s[key]; hs.custom_minimum_size = Vector2(320, 24); row.add_child(hs)
		hs.value_changed.connect(func(v): s[key] = v; game.save_settings(); if cb.is_valid(): cb.call(v))
	body.add_child(_h("GRAFİK"))
	var qrow = HBoxContainer.new(); body.add_child(qrow); qrow.add_child(_lbl("Kalite (yeniden başlatma gerekir): ", 16))
	for q in [["low", "Düşük"], ["medium", "Orta"], ["high", "Yüksek"], ["auto", "Otomatik"]]:
		var b = _btn(q[1], (func(v): s.quality = v; game.save_settings(); notify("Kalite değişikliği bir sonraki açılışta uygulanacak", "info")).bind(q[0]), 15)
		if s.quality == q[0]: b.add_theme_color_override("font_color", ACC)
		qrow.add_child(b)
	slider.call("Ekran sarsıntısı", "shake", 0.0, 1.5)
	var trow = HBoxContainer.new(); body.add_child(trow); trow.add_child(_lbl("Saat:", 16))
	for h in [6.0, 10.0, 17.5, 21.0]: trow.add_child(_btn("%02d:00" % int(h), (func(v): game.world.sky.set_time(v)).bind(h), 15))
	body.add_child(_h("KONTROL"))
	slider.call("Kamera hassasiyeti", "sensitivity", 0.3, 3.0)
	var inv = CheckBox.new(); inv.text = "Y eksenini ters çevir"; inv.button_pressed = s.invert_y; inv.toggled.connect(func(v): s.invert_y = v; game.save_settings()); body.add_child(inv)
	body.add_child(_h("SES"))
	slider.call("Müzik", "music", 0.0, 1.0, func(v): game.audio.music_vol = v; game.audio.refresh_music_volume())
	slider.call("Efektler", "sfx", 0.0, 1.0, func(v): game.audio.sfx_vol = v)
	body.add_child(_h("ÇEVRİMİÇİ"))
	var nrow = HBoxContainer.new(); body.add_child(nrow); nrow.add_child(_lbl("Oyuncu adı: ", 16))
	var ne = LineEdit.new(); ne.text = s.name; ne.custom_minimum_size = Vector2(240, 0); nrow.add_child(ne)
	var srow = HBoxContainer.new(); body.add_child(srow); srow.add_child(_lbl("Sunucu: ", 16))
	var se = LineEdit.new(); se.text = s.server; se.placeholder_text = "wss://sunucun.com veya ws://localhost:8080"; se.custom_minimum_size = Vector2(420, 0); srow.add_child(se)
	srow.add_child(_btn("Bağlantıyı kes" if game.net.connected else "Bağlan", func():
		s.name = ne.text.strip_edges().left(20); s.server = se.text.strip_edges(); game.save_settings()
		if game.net.connected: game.net.disconnect_net(); s.server = ""
		elif s.server != "": game.net.connect_to(s.server, s.name)
		open_menu("settings"), 15))
	srow.add_child(_lbl("  " + game.net.status, 14, Color(0.6, 0.65, 0.75)))
	body.add_child(_h("TUŞLAR"))
	body.add_child(_lbl("WASD hareket · Fare kamera · Sol tık kombo · E yetenek · Q nihai · Shift/Sağ tık kaçınma (basılı: koşu) · Boşluk zıpla · 1-4 karakter · T/Tab/Orta tık kilit · F etkileşim · B inşa · R/X döndür/yıkım · C/M/I/J menüler · G sohbet · Esc menü. Gamepad desteklenir.", 15, Color(0.75, 0.8, 0.9)))
	body.add_child(_h("KAYIT"))
	var krow = HBoxContainer.new(); body.add_child(krow)
	krow.add_child(_btn("Şimdi kaydet", func(): game.save_game(); notify("Kaydedildi", "info"), 15))
	krow.add_child(_btn("Kaydı sil (yeni oyun)", func(): Game.reset_save(); get_tree().reload_current_scene(), 15))
	krow.add_child(_btn("Oyundan çık", func(): game.save_game(); get_tree().quit(), 15))
	body.add_child(_h("YAPIMCILAR VE LİSANSLAR"))
	var cr = _lbl("Karakterler: VRoid Project örnek modelleri (serbest kullanım). Animasyon, şehir, bilimkurgu, doğa ve eşya kitleri: Quaternius (CC0). Doku, gökyüzü ve kaya modelleri: Poly Haven (CC0). Müzik: Juhani Junkala (CC0) ve OpenGameArt sanatçıları (CC-BY, ayrıntılar CREDITS.md). Motor: Godot Engine (MIT).", 14, Color(0.65, 0.7, 0.8))
	cr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; cr.custom_minimum_size = Vector2(1100, 0); body.add_child(cr)

# ---------- touch ----------
var joy_id = -1; var joy_origin = Vector2.ZERO; var look_id = -1; var look_last = Vector2.ZERO; var joy_knob: Control; var joy_base: Control
func _build_touch() -> void:
	touch = Control.new(); touch.set_anchors_preset(Control.PRESET_FULL_RECT); touch.mouse_filter = Control.MOUSE_FILTER_IGNORE; root.add_child(touch)
	joy_base = Panel.new(); joy_base.size = Vector2(200, 200); joy_base.visible = false; touch.add_child(joy_base)
	var sb = StyleBoxFlat.new(); sb.bg_color = Color(0, 0, 0, 0.25); sb.set_corner_radius_all(100); sb.border_color = Color(1, 1, 1, 0.35); sb.set_border_width_all(2); joy_base.add_theme_stylebox_override("panel", sb)
	joy_knob = Panel.new(); joy_knob.size = Vector2(80, 80); var sk = sb.duplicate(); sk.bg_color = Color(1, 1, 1, 0.45); sk.set_corner_radius_all(40); joy_knob.add_theme_stylebox_override("panel", sk); joy_base.add_child(joy_knob)
	var btns = [["attack", "⚔", Vector2(-180, -200), 150], ["skill", "E", Vector2(-360, -150), 110], ["ult", "Q", Vector2(-180, -380), 110], ["dodge", "⤳", Vector2(-360, -310), 110], ["jump", "⤒", Vector2(-500, -120), 90], ["interact", "F", Vector2(-500, -250), 90], ["lock", "◎", Vector2(-330, -470), 80], ["rotate", "⟳", Vector2(-640, -120), 80]]
	for b in btns:
		var bt = Button.new(); bt.text = b[1]; bt.add_theme_font_size_override("font_size", 40); bt.custom_minimum_size = Vector2(b[3], b[3]); bt.size = Vector2(b[3], b[3])
		bt.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT); bt.position = b[2]; bt.modulate = Color(1, 1, 1, 0.75); bt.focus_mode = Control.FOCUS_NONE
		var a: String = b[0]
		bt.button_down.connect(func(): game.inp.pressed[a] = true; game.inp.touch_held[a] = true; if a == "attack" and game.mode == "build": game.inp.build_click = true)
		bt.button_up.connect(func(): game.inp.touch_held[a] = false)
		touch.add_child(bt)
	if sk_btn: sk_btn.get_parent().visible = false
func _input(e: InputEvent) -> void:
	if touch == null: return
	if e is InputEventScreenTouch:
		if e.pressed:
			var hov = root.get_viewport().gui_get_hovered_control()
			if e.position.x < root.size.x * 0.4 and joy_id == -1 and not blocking(): joy_id = e.index; joy_origin = e.position; joy_base.visible = true; joy_base.position = e.position - Vector2(100, 100); joy_knob.position = Vector2(60, 60)
			elif look_id == -1: look_id = e.index; look_last = e.position
			if game.mode == "build" and e.position.x >= root.size.x * 0.4: game.inp.build_click = true; game.inp.pointer = e.position
		else:
			if e.index == joy_id: joy_id = -1; joy_base.visible = false; game.inp.touch_move = Vector2.ZERO; game.inp.touch_held["sprint"] = false
			if e.index == look_id: look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == joy_id:
			var d: Vector2 = (e.position - joy_origin).limit_length(80.0); joy_knob.position = Vector2(60, 60) + d
			game.inp.touch_move = Vector2(d.x, -d.y) / 80.0; game.inp.touch_held["sprint"] = (e.position - joy_origin).length() > 95
		elif e.index == look_id: game.inp.touch_look += (e.position - look_last) * 1.6; look_last = e.position
func _touch_tick() -> void: pass
