extends BTTest

func test_fell_and_plant() -> void:
	var g := LumberGame.new()
	g.trees[0] = 30.0
	g.trees[1] = 2.0
	ok(g.touch(0), "a grown tree can be cut")
	near(g.wallet.get_amount("logs"), 14.0)
	ok(g.is_stump(0), "leaves a stump")
	ok(not g.fell(1), "a sapling cannot be cut")
	ok(g.touch(0) and not g.is_stump(0), "the stump is planted again")

func test_overcutting_slows_growth() -> void:
	var a := LumberGame.new()
	var b := LumberGame.new()
	for i in a.trees.size():
		a.trees[i] = 100.0
		b.trees[i] = -1.0 if i < 7 else 1.0
	ok(a.growth() > b.growth() * 2.5, "a healthy forest grows far faster")
	ok(a.price("planks") > b.price("planks") * 1.4, "old trees make wood worth more")

func test_mill() -> void:
	var g := LumberGame.new()
	g.wallet.add("logs", 10.0)
	for i in 20:
		g._work(1.0)
	ok(g.wallet.get_amount("coins") > 10.0, "planks are sold")
	ok(g.wallet.get_amount("logs") >= 0.0, "logs never go below zero")
	ok(not g.buy_goods("chair"), "chairs need the workshop")

func test_moving_needs_health() -> void:
	var g := LumberGame.new()
	g.wallet.add("coins", 1e5)
	for i in g.trees.size():
		g.trees[i] = -1.0
	ok(not g.move(), "no move with a bare forest")
	for i in g.trees.size():
		g.trees[i] = 100.0
	ok(g.move(), "a healthy forest can grow")
	eq(g.trees.size(), 12)

func test_foresters_spare_old_trees() -> void:
	var g := LumberGame.new()
	g.upgrades.levels = {"planter": 3, "forester": 3}
	for i in g.trees.size():
		g.trees[i] = 100.0 if i < 4 else 20.0
	for i in 3000:
		g.tick(0.1)
	ok(g.old_trees() >= 4, "old trees are still there")
	ok(g.stats.value("cut") > 20, "and wood keeps coming")

func test_save() -> void:
	var g := LumberGame.new()
	g.wallet.add("coins", 77.0)
	g.place = 2
	g.trees[3] = -1.0
	var h := LumberGame.new()
	h.from_dict(JSON.parse_string(JSON.stringify(g.to_dict())))
	eq(h.place, 2)
	ok(h.is_stump(3), "stump kept")
	eq(h.trees.size(), 12)
	var odd := LumberGame.new()
	odd.from_dict({"place": 99, "parks": -3, "trees": [1e9, -50]})
	eq(odd.place, 4)
	eq(odd.trees.size(), 20)

func _play(greedy: bool, limit: float) -> Array:
	var g := LumberGame.new()
	var marks := []
	var t := 0.0
	var last := 0
	while t < limit and g.parks < 4:
		t += 0.5
		g.tick(0.5)
		var keep := 0 if greedy else g.trees.size() / 4
		var did := false
		for i in g.trees.size():
			if not did and g.is_stump(i):
				did = g.plant(i)
		for i in range(keep, g.trees.size()):
			if not did and not g.is_stump(i) and g.age_of(i) >= (1 if greedy else 2) and g.wallet.get_amount("logs") < 4000.0 * (g.place + 1):
				if greedy or not g.can_move() or g.health() > 0.5 or g.wallet.get_amount("coins") < float(g.cfg.places[g.place + 1].cost) * 0.8:
					did = g.fell(i)
		var goal: float = float(g.cfg.places[g.place + 1].cost) if g.can_move() else float(g.cfg.parks[g.parks].cost)
		for u in g.cfg.upgrades:
			if not g.upgrades.is_maxed(u.id) and g.upgrades.next_cost(u.id) < goal * 0.25:
				g.upgrades.buy(u.id, g.wallet)
		for d in g.cfg.goods:
			if g.known(d.id) and g.goods.next_cost(d.id) < goal * 0.15 and g.wallet.get_amount("logs") > float(d.logs) * 3.0:
				g.buy_goods(d.id)
		g.move() or g.protect()
		if g.place + g.parks > last:
			last = g.place + g.parks
			marks.append(snappedf(t / 60.0, 0.1))
	return marks

func test_pacing() -> void:
	var m := _play(false, 7200.0)
	print("     careful player, places and parks at minutes: ", m)
	eq(m.size(), 8, "reaches the end")
	if m.size() == 8:
		ok(m[0] > 1.0 and m[0] < 7.0, "first step at %.1f" % m[0])
		ok(m[7] > 25.0 and m[7] < 75.0, "end at %.1f" % m[7])
		for i in range(1, 8):
			ok(m[i] - m[i - 1] < 16.0, "no long wait before step %d" % i)
	var greedy := _play(true, 2400.0)
	print("     greedy player in 40 minutes: ", greedy)
	ok(greedy.size() < m.filter(func(x: float) -> bool: return x <= 40.0).size(), "cutting everything is slower")
