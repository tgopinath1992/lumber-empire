extends BTShell
## Screen and controls of Lumber Empire.

const UP_ART := {"axe": "goods/logs", "soil": "trees/sapling", "sales": "goods/crate", "planter": "trees/young", "forester": "trees/stump"}
var game: LumberGame
var view: LumberStage
var _money: PanelContainer
var _coins: Label
var _rate: Label
var _where: PanelContainer
var _logs: Label
var _health: Label
var _bar: ProgressBar
var _note: Label
var _tip_shown := false

func _ready() -> void:
	tabs = ["goods", "forest", "build", "more"]
	tab_icons = {"goods": "goods/chair.webp", "forest": "trees/grown.webp", "build": "goods/cabin.webp", "more": "trees/sapling.webp"}
	save_name = "lumber_empire"
	save_version = LumberGame.SAVE_VERSION
	stage_share = 0.53
	lively = true
	gift_icon = "goods/chair.webp"
	goal_defs = [{"stat": "cut", "step": 4, "growth": 1.35}, {"stat": "planted", "step": 4, "growth": 1.35}, {"stat": "buys", "step": 3, "growth": 1.2}]
	colors.merge({"paper": Color("e9ecd2"), "card": Color("fbfcf0"), "ink": Color("22301a"), "soft": Color("5a6a45"), "line": Color("cbd4a4"), "accent": Color("a5531b"), "good": Color("2f7a35"), "night": Color("14200f")}, true)
	for s in ["chop", "plant", "buy", "good", "no"]:
		BT.audio.register(s, "res://audio/%s.wav" % s)
	BT.audio.register("air", "res://audio/air.wav")
	start()
	BT.audio.music("air")

func _new_game() -> void:
	game = LumberGame.new()
	_tip_shown = false
	game.felled.connect(func(i: int, n: float) -> void:
		view.say(i, "+" + BTNumber.short(n))
		if game.stats.value("cut") < 20 or randf() < 0.3:
			fly_coins(view.foot(i) - Vector2(0, view.cell() * 0.4), 3))
	game.achievement.connect(func(id: String) -> void:
		BT.audio.play("good")
		toast(BT.t("ach." + id)))

func _load_game(d: Dictionary) -> void:
	game.from_dict(d)
	_tip_shown = game.stats.value("cut") > 6

func _save_game() -> Dictionary:
	return game.to_dict()

func _make_stage() -> Control:
	view = LumberStage.new()
	view.game = game
	view.font = heading
	view.touched.connect(_touch)
	return view

func _touch(i: int) -> void:
	if i < 0:
		return
	var age := game.age_of(i)
	if game.plant(i):
		BT.audio.play("plant", randf_range(0.94, 1.08), 0.6)
		BT.haptics.pulse(6)
	elif game.fell(i):
		view.fall(i, age)
		BT.audio.play("chop", randf_range(0.92, 1.06), 0.8)
		BT.haptics.pulse(16)
		if not _tip_shown and game.stats.value("cut") >= 6:
			_tip_shown = true
			later(popup.bind(load("res://assets/trees/old.webp"), "", BT.t("tip.title"), BT.t("tip.info")))
	else:
		view.say(i, BT.t("hud.young"), Color("fff0b0"))

func _worth() -> float:
	return maxf(game.rate(), 1.0)

## Plants first, and fells only while the forest stays healthy.
func _auto() -> void:
	# The next town asks for a healthy forest, so the trees may grow until it is good enough.
	game.keep = maxf(0.5, float(game.cfg.places[game.place + 1].health) / 100.0 + 0.03) if game.can_move() else 0.6
	var i := view.next_job()
	if i >= 0 and (game.is_stump(i) or game.health() > game.keep):
		_touch(i)
	var bought := auto_buy(game.upgrades, 0.3)
	if not bought:
		for d in game.cfg.goods:
			if game.known(d.id) and not game.goods.is_maxed(d.id) and game.goods.next_cost(d.id) <= game.wallet.get_amount("coins") * 0.35:
				bought = game.buy_goods(d.id)
				break
	if bought:
		game.stats.add("buys")

func _big() -> Callable:
	var coins := game.wallet.get_amount("coins")
	if game.can_move():
		return _move if game.healthy_enough() and coins >= float(game.cfg.places[game.place + 1].cost) else Callable()
	return _protect if game.can_protect() and coins >= float(game.cfg.parks[game.parks].cost) else Callable()

func _make_hud() -> void:
	_money = dark_panel()
	hud.add_child(_money)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", -10)
	_money.add_child(v)
	_coins = title("0", 38, Color("ffe08a"))
	v.add_child(_coins)
	_rate = BTUI.label("", 20, Color("dfe8c4"))
	v.add_child(_rate)
	_where = dark_panel()
	hud.add_child(_where)
	var w := VBoxContainer.new()
	w.add_theme_constant_override("separation", 0)
	_where.add_child(w)
	_logs = title("", 28, Color.WHITE)
	_logs.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_logs)
	_health = BTUI.label("", 20, Color("dfe8c4"))
	_health.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	w.add_child(_health)
	_bar = ProgressBar.new()
	_bar.show_percentage = false
	_bar.custom_minimum_size = Vector2(220, 14)
	_bar.add_theme_stylebox_override("background", BTUI.box(Color(1, 1, 1, 0.2), 7, 0))
	w.add_child(_bar)
	_note = title("", 25, Color("fff2b8"))
	_note.add_theme_color_override("font_outline_color", col("night"))
	_note.add_theme_constant_override("outline_size", 12)
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_child(_note)

func _layout_hud(inset: float) -> void:
	_money.position = Vector2(14, 14 + inset)
	_where.position = Vector2(hud.size.x - _where.size.x - 14, 14 + inset)
	_note.position = Vector2(20, 128 + inset)
	_note.size = Vector2(hud.size.x - 40, 40)

func _tick(delta: float) -> void:
	if not auto:
		game.keep = 0.45
	game.tick(delta)

func _update() -> void:
	air.kind = "leaves" if game.health() > 0.6 else "motes"
	air.color = Color("b7dc4c") if game.health() > 0.6 else Color("e8c98a")
	air.rays = 0.5 * game.health()
	var own := game.wallet.get_amount("coins")
	_coins.text = BTNumber.short(own)
	_rate.text = BT.t("hud.rate", {"n": BTNumber.short(game.rate())})
	_money.reset_size()
	_logs.text = BT.t("hud.logs", {"n": BTNumber.short(game.wallet.get_amount("logs"))})
	var h := game.health() * 100.0
	_health.text = BT.t("hud.health", {"n": roundi(h)})
	_bar.value = h
	_bar.add_theme_stylebox_override("fill", BTUI.box(Color("e0562e") if h < 35 else (Color("f0b429") if h < 55 else Color("6cc24a")), 7, 0))
	_where.reset_size()
	_where.position.x = hud.size.x - _where.size.x - 14
	var old := game.old_trees()
	if game.stats.value("cut") < 3:
		_note.text = BT.t("hud.hint")
	else:
		_note.text = BT.t("hud.old", {"n": old, "p": roundi(float(game.cfg.old_bonus) * old * 100)}) if old > 0 else ""
	badge("goods", game.cfg.goods.any(func(g: Dictionary) -> bool: return game.known(g.id) and own >= game.goods.next_cost(g.id)))
	badge("forest", game.cfg.upgrades.any(func(u: Dictionary) -> bool: return not game.upgrades.is_maxed(u.id) and own >= game.upgrades.next_cost(u.id)))
	badge("build", (game.healthy_enough() and own >= float(game.cfg.places[game.place + 1].cost)) or (game.can_protect() and own >= float(game.cfg.parks[game.parks].cost)))

func _fill_tab(id: String) -> void:
	match id:
		"goods": _tab_goods()
		"forest": _tab_forest()
		"build": _tab_build()
		"more": _tab_more()

func _art(path: String) -> Texture2D:
	return load("res://assets/%s.webp" % path)

func _tab_goods() -> void:
	for i in range(game.cfg.goods.size() - 1, -1, -1):
		var g: Dictionary = game.cfg.goods[i]
		var id: String = g.id
		if not game.known(id):
			continue
		var h := card()
		h.add_child(BTUI.icon(_art("goods/" + id), 88))
		var w := words(h, "")
		var b := side_button(h, "", col("accent"), func() -> void: pass)
		b.pressed.connect(func() -> void:
			var first := game.goods.level(id) == 0
			if game.buy_goods(id):
				BT.audio.play("buy")
				bounce(b)
				if first:
					popup(_art("goods/" + id), "", BT.t("good." + id), BT.t("good.%s.fact" % id)))
		live.append(func() -> void:
			var n := game.goods.level(id)
			w[0].text = "%s · %s" % [BT.t("good." + id), BT.t("ui.level", {"n": n})]
			w[1].text = BT.t("goods.info.one" if int(g.logs) == 1 else "goods.info", {"l": int(g.logs), "p": BTNumber.short(game.price(id))})
			if n > 0:
				w[1].text += "\n" + BT.t("goods.rate", {"n": str(snappedf(game.speed(g), 0.01))}) + (" · " + BT.t("goods.idle") if game.wallet.get_amount("logs") < 1.0 else "")
			b.text = BTNumber.short(game.goods.next_cost(id))
			b.disabled = game.wallet.get_amount("coins") < game.goods.next_cost(id))
	if game.can_move():
		var p: Dictionary = game.cfg.places[game.place + 1]
		var h := card()
		var ic := BTUI.icon(_art("goods/" + p.goods[0]), 88)
		ic.modulate = Color(0.1, 0.15, 0.05, 0.35)
		h.add_child(ic)
		words(h, "?", BT.t("goods.locked", {"n": BT.t("place." + p.id).to_lower()}))

func _tab_forest() -> void:
	for u in game.cfg.upgrades:
		var id: String = u.id
		var h := card()
		h.add_child(BTUI.icon(_art(UP_ART[id]), 80))
		var w := words(h, "")
		var b := side_button(h, "", col("accent"), func() -> void: pass)
		b.pressed.connect(func() -> void:
			if game.upgrades.buy(id, game.wallet):
				BT.audio.play("buy")
				bounce(b))
		live.append(func() -> void:
			var n := game.upgrades.level(id)
			var full := game.upgrades.is_maxed(id)
			w[0].text = "%s · %s" % [BT.t("up." + id), BT.t("ui.level", {"n": n})]
			var v: float = {"axe": n * 25.0, "soil": n * 12.0, "sales": n * 20.0}.get(id, game.staff_delay(id) if n > 0 else 0.0)
			w[1].text = BT.t("up.%s.none" % id) if id in ["planter", "forester"] and n == 0 else BT.t("up.%s.info" % id, {"n": str(snappedf(v, 0.1)).trim_suffix(".0")})
			b.text = BT.t("ui.max") if full else BTNumber.short(game.upgrades.next_cost(id))
			b.disabled = full or game.wallet.get_amount("coins") < game.upgrades.next_cost(id))

func _tab_build() -> void:
	list.add_child(title(BT.t("build.now", {"n": BT.t("place." + game.cfg.places[game.place].id)}), 27, col("ink")))
	if game.can_move():
		var p: Dictionary = game.cfg.places[game.place + 1]
		var h := card()
		h.add_child(BTUI.icon(_art("goods/" + p.goods[0]), 92))
		var names: Array = p.goods.map(func(g: String) -> String: return BT.t("good." + g).to_lower())
		var w := words(h, BT.t("build.next", {"n": BT.t("place." + p.id)}))
		var b := side_button(h, BTNumber.short(p.cost), col("good"), _move)
		live.append(func() -> void:
			w[1].text = BT.t("build.next.info", {"p": int(p.plots), "g": ", ".join(names), "h": int(p.health)})
			if not game.healthy_enough():
				w[1].text += "\n" + BT.t("build.health")
			b.disabled = not game.healthy_enough() or game.wallet.get_amount("coins") < float(p.cost))
	list.add_child(title("%s  %d/%d" % [BT.t("park.title"), game.parks, game.cfg.parks.size()], 26, col("ink")))
	if game.can_move():
		list.add_child(BTUI.label(BT.t("park.locked"), 22, col("soft"), true))
		return
	for i in mini(game.parks + 1, game.cfg.parks.size()):
		var c: Dictionary = game.cfg.parks[i]
		var done := i < game.parks
		var h := card()
		h.add_child(BTUI.icon(_art("trees/old"), 84))
		words(h, BT.t("park." + c.id), BT.t("park.%s.fact" % c.id) if done else BT.t("park.info"))
		if not done:
			var b := side_button(h, BTNumber.short(c.cost), col("good"), _protect)
			live.append(func() -> void: b.disabled = game.wallet.get_amount("coins") < float(c.cost))

func _move() -> void:
	if game.move():
		BT.audio.play("good", 0.8)
		BT.haptics.pulse(50)
		store()
		open_tab("build")
		var p: Dictionary = game.cfg.places[game.place]
		popup(_art("goods/" + p.goods[0]), "", BT.t("build.moved", {"n": BT.t("place." + p.id)}), BT.t("good.%s.fact" % p.goods[0]))

func _protect() -> void:
	if game.protect():
		var id: String = game.cfg.parks[game.parks - 1].id
		BT.audio.play("good")
		store()
		open_tab("build")
		popup(_art("trees/old"), "", BT.t("park." + id), BT.t("park.%s.fact" % id))
		if game.parks == game.cfg.parks.size():
			later(popup.bind(_art("goods/tower"), "", BT.t("win.title"), BT.t("win.info")))

func _tab_more() -> void:
	list.add_child(title("%s  %d/%d" % [BT.t("more.achievements"), game.achievements.count(), game.cfg.achievements.size()], 26, col("ink")))
	var flow := HFlowContainer.new()
	flow.mouse_filter = MOUSE_FILTER_PASS
	list.add_child(flow)
	for a in game.cfg.achievements:
		var got := game.achievements.done.has(a.id)
		var p := PanelContainer.new()
		p.mouse_filter = MOUSE_FILTER_PASS
		p.add_theme_stylebox_override("panel", BTUI.box(col("good") if got else Color(col("line"), 0.6), 22, 12))
		p.add_child(BTUI.label(BT.t("ach." + a.id), 20, Color.WHITE if got else col("soft")))
		flow.add_child(p)
	fill_settings()

func _came_back(seconds: float) -> void:
	var v := game.apply_offline(seconds)
	if v > 0.0:
		later(popup.bind(_art("trees/grown"), "", BT.t("offline.title"), BT.t("offline.info", {"t": BTNumber.duration(seconds), "n": BTNumber.short(v)})))

func _key(code: Key) -> void:
	if code == KEY_SPACE:
		_touch(view.next_job())
