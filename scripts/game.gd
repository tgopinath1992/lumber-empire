class_name LumberGame
## All rules of Lumber Empire. No drawing and no input here, so tests can play it.

signal felled(plot: int, logs: float)
signal achievement(id: String)

const SAVE_VERSION := 1
enum { SAPLING, YOUNG, GROWN, OLD }
var cfg: Dictionary
var wallet := BTWallet.new()
var goods: BTLevels
var upgrades: BTLevels
var stats := BTStats.new()
var achievements: BTAchievements
var place := 0
## The foresters stop below this health.
var keep := 0.45
var parks := 0
## Seconds of growth of each tree, or -1 for a stump.
var trees: Array = []
var _plant_wait := 0.0
var _fell_wait := 0.0
var _earned := 0.0
var _rate := 0.0

func _init() -> void:
	cfg = JSON.parse_string(FileAccess.get_file_as_string("res://configurations/game.json"))
	goods = BTLevels.new(cfg.goods)
	upgrades = BTLevels.new(cfg.upgrades)
	achievements = BTAchievements.new(cfg.achievements)
	achievements.unlocked.connect(func(id: String) -> void: achievement.emit(id))
	goods.levels["planks"] = 1
	_set_plots(30.0)

func _set_plots(age: float) -> void:
	while trees.size() < int(cfg.places[place].plots):
		trees.append(age - trees.size() % 3 * 9.0)

func age_of(i: int) -> int:
	var a := 0
	for k in 4:
		if trees[i] >= float(cfg.ages[k]):
			a = k
	return a

func is_stump(i: int) -> bool:
	return trees[i] < 0.0

func old_trees() -> int:
	var n := 0
	for i in trees.size():
		n += 1 if age_of(i) == OLD else 0
	return n

## 0 to 1. Stumps and saplings pull it down, tall and old trees lift it.
func health() -> float:
	var sum := 0.0
	for i in trees.size():
		if not is_stump(i):
			sum += float(cfg.value[age_of(i)])
	return sum / trees.size()

func growth() -> float:
	return (0.35 + 1.05 * health()) * (1.0 + 0.12 * upgrades.level("soil"))

func logs_from(i: int) -> float:
	return float(cfg["yield"][age_of(i)]) * (1.0 + 0.25 * upgrades.level("axe")) if not is_stump(i) else 0.0

func fell(i: int) -> bool:
	if is_stump(i) or age_of(i) == SAPLING:
		return false
	var n := logs_from(i)
	wallet.add("logs", n)
	trees[i] = -1.0
	stats.add("cut")
	felled.emit(i, n)
	return true

func plant(i: int) -> bool:
	if not is_stump(i):
		return false
	trees[i] = 0.0
	stats.add("planted")
	return true

func touch(i: int) -> bool:
	return plant(i) or fell(i)

func known(id: String) -> bool:
	for k in place + 1:
		if cfg.places[k].goods.has(id):
			return true
	return false

func bonus() -> float:
	return (1.0 + float(cfg.old_bonus) * old_trees()) * (1.0 + 0.2 * upgrades.level("sales")) * (1.0 + 0.25 * parks)

func price(id: String) -> float:
	for g in cfg.goods:
		if g.id == id:
			return float(g.price) * bonus()
	return 0.0

func speed(g: Dictionary) -> float:
	return float(g.rate) * goods.level(g.id) * BTEconomy.milestone_multiplier(goods.level(g.id), [10, 25, 50])

func staff_delay(id: String) -> float:
	var n := upgrades.level(id)
	return (4.0 if id == "planter" else 5.0) * pow(0.62, n - 1) if n > 0 else INF

func rate() -> float:
	return _rate

func tick(delta: float) -> void:
	var g := growth() * delta
	for i in trees.size():
		if trees[i] >= 0.0:
			trees[i] += g
	_plant_wait += delta
	if _plant_wait >= staff_delay("planter"):
		_plant_wait = 0.0
		for i in trees.size():
			if plant(i):
				break
	_fell_wait += delta
	if _fell_wait >= staff_delay("forester") and health() > keep:
		_fell_wait = 0.0
		for i in trees.size():
			if not is_stump(i) and age_of(i) == GROWN:
				fell(i)
				break
	var made := _work(delta)
	_rate = lerpf(_rate, made / delta, minf(delta * 0.5, 1.0)) if delta > 0.0 else _rate
	stats.raise_to("old", old_trees())
	stats.raise_to("health", health() * 100.0)
	achievements.check(stats)

## The dearest goods get the logs first.
func _work(delta: float) -> float:
	var sum := 0.0
	for k in range(cfg.goods.size() - 1, -1, -1):
		var d: Dictionary = cfg.goods[k]
		if goods.level(d.id) == 0:
			continue
		var n := minf(speed(d) * delta, wallet.get_amount("logs") / float(d.logs))
		if n <= 0.0:
			continue
		wallet.add("logs", -n * float(d.logs))
		sum += n * price(d.id)
		if d.id == "tower":
			stats.add("towers", n)
	wallet.add("coins", sum)
	return sum

func buy_goods(id: String) -> bool:
	return known(id) and goods.buy(id, wallet)

func can_move() -> bool:
	return place + 1 < cfg.places.size()

func healthy_enough() -> bool:
	return can_move() and health() * 100.0 >= float(cfg.places[place + 1].health)

func move() -> bool:
	if not healthy_enough() or not wallet.spend({"coins": float(cfg.places[place + 1].cost)}):
		return false
	place += 1
	stats.raise_to("place", place)
	_set_plots(9.0)
	return true

func can_protect() -> bool:
	return place == cfg.places.size() - 1 and parks < cfg.parks.size()

func protect() -> bool:
	if not can_protect() or not wallet.spend({"coins": float(cfg.parks[parks].cost)}):
		return false
	parks += 1
	stats.raise_to("parks", parks)
	return true

## Away from the game the staff keep a steady, careful pace.
func apply_offline(seconds: float) -> float:
	for i in trees.size():
		if trees[i] >= 0.0:
			trees[i] = minf(trees[i] + seconds * growth(), 200.0)
	if upgrades.level("planter") == 0 or upgrades.level("forester") == 0:
		return 0.0
	var v := _rate * seconds * 0.5
	wallet.add("coins", v)
	return v

func to_dict() -> Dictionary:
	return {"wallet": wallet.to_dict(), "goods": goods.to_dict(), "upgrades": upgrades.to_dict(), "stats": stats.values.duplicate(), "done": achievements.done.duplicate(), "trees": trees.duplicate(), "place": place, "parks": parks, "rate": _rate}

func from_dict(d: Dictionary) -> void:
	wallet.from_dict(d.get("wallet", {}))
	goods.from_dict(d.get("goods", {"planks": 1}))
	upgrades.from_dict(d.get("upgrades", {}))
	for k in d.get("stats", {}):
		stats.values[k] = float(d.stats[k])
	achievements.from_dict(d.get("done", {}))
	place = clampi(int(d.get("place", 0)), 0, cfg.places.size() - 1)
	parks = clampi(int(d.get("parks", 0)), 0, cfg.parks.size())
	trees = []
	for t in d.get("trees", []):
		if trees.size() < int(cfg.places[place].plots):
			trees.append(clampf(float(t), -1.0, 1e6))
	_set_plots(9.0)
	_rate = maxf(float(d.get("rate", 0.0)), 0.0)
