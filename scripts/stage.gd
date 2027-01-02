class_name LumberStage
extends BTStage3D
## The forest in 3D: trees that grow, are felled and planted again, the animals who do the work,
## and the works behind, which get one more building with each step of the company.

signal touched(plot: int)

const NAMES := ["sapling", "young", "grown", "old"]
const TALL := [0.45, 1.1, 2.0, 2.7]
const WIDE := 2.1
const GOODS := ["planks", "crate", "chair", "table", "cabin", "tower"]
const WORKS := [["camp", -2.6], ["mill", 0.2], ["shop", 3.2], ["factory", -5.6], ["office", 6.0]]
var game: LumberGame
var _pop: Array = []
var _age: Array = []
var _falls: Array = []
var _logs: Array = []
var _team: Array = []
var _herd: Array = []
var _built := ""
var _green := 0.6
var _made := 0.0

func _ready() -> void:
	super()
	models("res://assets/models.bin")
	idle_turn = 0.0
	idle_swing = 0.3
	yaw = 0.4
	pitch = 0.72
	pitch_min = 0.16
	pitch_max = 1.2
	turn_hint_at = 0.93
	for i in 5:
		_herd.append({"p": Vector3(randf_range(-5, 5), 0, randf_range(-3, 4)), "to": Vector3.ZERO, "wait": randf() * 3.0, "a": randf() * TAU})
	_build()

func _kind(i: int) -> int:
	return -1 if game.is_stump(i) else game.age_of(i)

func columns() -> int:
	return ceili(game.trees.size() / (3.0 if game.trees.size() < 16 else 4.0))

func _rows() -> int:
	return ceili(game.trees.size() / float(columns()))

## Where the roots of a tree are.
func foot(i: int) -> Vector3:
	var c := columns()
	@warning_ignore("integer_division")
	var row := i / c
	return Vector3((i % c - (c - 1) * 0.5) * WIDE + (0.3 if row % 2 == 1 else -0.3) + 0.14 * sin(i * 2.3), 0, _front() + row * 1.95 + 0.14 * cos(i * 1.7))

func _front() -> float:
	return -1.0

func top_of(i: int) -> Vector3:
	var a := _kind(i)
	return foot(i) + Vector3(0, TALL[a] * 0.75 if a >= 0 else 0.5, 0)

func tell(i: int, text: String, color := Color.WHITE) -> void:
	say(top_of(i), text, color, 34)

func fall(i: int, age: int) -> void:
	var p := foot(i)
	_logs.append({"p": p, "t": -0.7, "k": i})
	if BT.motion():
		_falls.append({"i": i, "a": age, "t": 0.0, "d": randf_range(0.6, 2.4) * (1.0 if i % 2 == 0 else -1.0)})
		burst(p + Vector3(0, 0.3, 0), Color("e2b47a"), 12, 2.4, 7.0)
		burst(p + Vector3(0, TALL[age] * 0.7, 0), Color("8fd058"), 14, 1.6, 2.4)

func _tap(at: Vector2) -> void:
	var i := tree_at(at)
	if i >= 0:
		touched.emit(i)

func tree_at(at: Vector2) -> int:
	var best := -1
	var near := INF
	for i in game.trees.size():
		var a := _kind(i)
		for h in [0.1, 0.45, 0.8]:
			var p := foot(i) + Vector3(0, TALL[a] * h if a >= 0 else h * 0.4, 0)
			var d := at.distance_to(spot(p)) / maxf(scale_at(p), 1.0)
			# The tree that is nearer to the player wins a little.
			d -= 0.05 * (p - target).dot(cam.basis.z) / 4.0
			if d < near:
				near = d
				best = i
	return best if near < 1.1 else -1

## Keyboard play: plant a stump, or fell a grown tree.
func next_job() -> int:
	for want in [-1, LumberGame.GROWN]:
		for i in game.trees.size():
			if _kind(i) == want:
				return i
	return -1

func _build() -> void:
	var key := "%d %d %d" % [game.place, game.trees.size(), game.parks]
	if key == _built:
		return
	_built = key
	var w := columns() * WIDE
	var d := _rows() * 1.95
	fit = Vector2(w + 2.2, d * 0.8 + 4.3)
	target = Vector3(0, 0.85, _front() + d * 0.5 - 1.3)
	clear_still()
	var z := _front() - 1.6
	# The road, the works and everything that stands.
	slab(Vector3(0, 0.02, z), Vector3(60, 0.3, 1.1), Color("c79a62"))
	for k in game.place + 1:
		still(WORKS[k][0], Vector3(WORKS[k][1], 0, z - 1.75 - (0.5 if k > 2 else 0.0)), [0.3, 0.0, -0.1, 0.15, -0.3][k], 1.15)
	still("belt", Vector3(0.3, 0, z - 0.72), 0.0, 1.0)
	for i in 22:
		var a := i * TAU / 22.0
		var far := 15.0 + (i * 7 % 5) * 1.6
		still("hill", Vector3(sin(a) * far * 1.5, -0.6, cos(a) * far * 1.5), a, 4.5 + i % 3)
	for i in 8:
		var a := i * TAU / 8.0 + 0.3
		still("mount", Vector3(sin(a) * 46.0, -3.0, cos(a) * 46.0), a * 3.0, 8.0 + i * 3 % 5)
	for i in 90:
		var a := i * 2.399
		var far := 6.5 + 0.17 * i
		var p := Vector3(sin(a) * far * 1.15, 0, cos(a) * far + 0.8)
		if absf(p.x) < w * 0.5 + 0.9 and p.z > z - 0.9 and p.z < _front() + d + 3.4:
			continue
		if absf(p.z - z) < 1.1 or (p.z < z and p.z > z - 4.0 and absf(p.x) < 8.0) or (game.parks > 1 and absf(p.x - w * 0.5 - 2.6) < 1.5):
			continue
		var what: String = ["pine", "grown", "bush", "pine", "flower", "rock", "pine", "berries", "grass", "flower2"][i % 10]
		still(what, p, a * 2.0, {"pine": 1.5 + 0.1 * (i % 7), "grown": 1.0, "rock": 0.9}.get(what, 1.0))
	for i in 26:
		var p := Vector3(sin(i * 1.9) * (w * 0.5 + 0.4), 0, _front() - 0.6 + fmod(i * 1.37, d + 0.4))
		still(["grass", "flower", "grass", "flower2"][i % 4], p, i, 0.55)
	if game.parks > 1:
		slab(Vector3(w * 0.5 + 2.6, 0.03, 0), Vector3(1.5, 0.3, 70), Color("4fb4ea"))
		still("bridge", Vector3(w * 0.5 + 2.6, 0, z), 0.0, 1.5)
	if game.parks > 2:
		for i in 3:
			still("hive", Vector3(-w * 0.5 - 1.3, 0, _front() + 0.2 + i * 1.1), 0.9, 0.9)
	keep()

func _process(delta: float) -> void:
	_pop.resize(game.trees.size())
	while _age.size() < game.trees.size():
		_age.append(_kind(_age.size()))
	_age.resize(game.trees.size())
	super(delta)

func _ready_team() -> void:
	# At least one of each, who help the player. More are hired.
	var want := [["rabbit", "goat", "rabbit", "goat", "rabbit"].slice(0, clampi(game.upgrades.level("planter"), 1, 5)), ["bear", "otter", "fox", "bear", "otter"].slice(0, clampi(game.upgrades.level("forester"), 1, 5))]
	var n: int = want[0].size() + want[1].size()
	if _team.size() != n:
		_team.clear()
		for side in 2:
			for k in want[side].size():
				_team.append({"who": want[side][k], "side": side, "k": k, "p": Vector3(k * 1.1 - 2.0 + side * 2.5, 0, _front() - 0.9), "look": 0.0, "work": 0.0})

func _scene(real: float) -> void:
	var calm := 1.0 if BT.motion() else 0.0
	_build()
	_ready_team()
	_green = lerpf(_green, game.health(), minf(real * 2.0, 1.0))
	# A tired forest looks dry.
	var dry := clampf((0.55 - _green) * 1.9, 0.0, 1.0)
	put_t("slab", Transform3D(Basis.from_scale(Vector3(220, 1, 220)), Vector3(0, -0.02, 0)), Color(0, 0, 0, 0), Color("6c9f45").lerp(Color("a88c4c"), dry))
	air(Color("3f92de").lerp(Color("9a9a80"), dry * 0.6), Color("d4efff").lerp(Color("f2dca8"), dry), Color("6c9f45").lerp(Color("a88c4c"), dry))
	for i in game.trees.size():
		_tree(i, real, calm)
	for f in _falls:
		f.t += real
		var q := clampf(f.t / 0.75, 0.0, 1.0)
		var b := Basis(Vector3(cos(f.d), 0, sin(f.d)), q * q * 1.45) * Basis.from_scale(Vector3.ONE * (1.0 if f.t < 0.8 else maxf(1.0 - (f.t - 0.8) * 4.0, 0.01)))
		put_t(NAMES[f.a], Transform3D(b, foot(f.i)))
	_falls = _falls.filter(func(f: Dictionary) -> bool: return f.t < 1.04 and f.i < game.trees.size())
	# Each log flies to the saw.
	var mill := Vector3(-1.3, 0.55, _front() - 2.3)
	for l in _logs:
		l.t += real
		if l.t > 0.0:
			var u := clampf(l.t / 0.9, 0.0, 1.0)
			put("log", (l.p as Vector3).lerp(mill, u) + Vector3(0, 0.2 + sin(u * PI) * 1.8, 0), u * 7.0 * calm, 1.0)
	_logs = _logs.filter(func(l: Dictionary) -> bool: return l.t < 0.9)
	_works(real, calm)
	for t in _team:
		_worker(t, real * minf(Engine.time_scale, 2.0), calm)
	_animals(real, calm)

func _tree(i: int, real: float, calm: float) -> void:
	_pop[i] = minf((_pop[i] if _pop[i] != null else 1.0) + real * 3.0, 1.0)
	var a := _kind(i)
	if a != _age[i]:
		_age[i] = a
		_pop[i] = 0.0
		if a >= LumberGame.GROWN:
			burst(top_of(i), Color("ffe36a"), 10, 1.5, 1.0)
	var p := foot(i)
	var bounce := 1.0 + 0.22 * sin(_pop[i] * PI) * calm
	if a < 0:
		put("stump", p, i, bounce)
		return
	var from := float(game.cfg.ages[a])
	var to := float(game.cfg.ages[a + 1]) if a < 3 else from + 60.0
	var u := clampf((game.trees[i] - from) / (to - from), 0.0, 1.0)
	var big: float = lerpf([0.7, 0.72, 0.78, 0.88][a], [1.5, 1.05, 0.95, 0.98][a], u) * bounce
	var wind := 0.02 * sin(_clock * 1.3 - p.x * 0.5) * calm
	put(NAMES[a], p, i * 1.9, big, Color(i * 1.3, 0, 0.0, wind))
	if a == LumberGame.GROWN:
		var glint := fmod(_clock * 0.6 + i * 0.37, 2.4)
		if glint < 1.0:
			put("star", p + Vector3(0.5 * sin(i * 2.1), 1.9 * big, 0.5), yaw, 0.32 * sin(glint * PI), Color(0, 0, 0.5, 0))

func _works(real: float, calm: float) -> void:
	var z := _front() - 1.6
	var busy := game.wallet.get_amount("logs") > 0.5 or game.rate() > 0.0
	if busy:
		_made += real * calm
	# The pile of logs grows with the store.
	var n := clampi(int(3.0 * log(1.0 + game.wallet.get_amount("logs")) / log(2.0)), 0, 21)
	for i in n:
		var r := 0 if i < 6 else (1 if i < 11 else (2 if i < 15 else (3 if i < 18 else (4 if i < 20 else 5))))
		var s: int = [0, 6, 11, 15, 18, 20][r]
		put("log", Vector3(-3.9 + (i - s - (5 - r) * 0.5) * 0.31, 0.15 + r * 0.26, z - 0.75), PI * 0.5, 1.0)
	# What was made rides on the belt.
	var made := GOODS.filter(func(g: String) -> bool: return game.goods.level(g) > 0)
	if busy:
		for i in 6:
			var u := fmod(_made * 0.16 + i / 6.0, 1.0)
			put("g_" + made[int(_made * 0.16 + i / 6.0 + i) % made.size()], Vector3(-1.3 + u * 3.2, 0.4, z - 0.72), 0.4, 0.95 * minf(minf(u, 1.0 - u) * 8.0, 1.0))
	# The truck comes, waits and drives away.
	var c := fmod(_clock * 0.085 * calm + 0.45, 1.0)
	var x := lerpf(-22.0, 2.6, _ease(c / 0.4)) if c < 0.4 else (2.6 if c < 0.6 else lerpf(2.6, 24.0, pow((c - 0.6) / 0.4, 2.0)))
	var move := 0.0 if c > 0.38 and c < 0.62 else 1.0
	put("truck", Vector3(x, 0.03 + 0.02 * absf(sin(_clock * 14.0)) * move, z), 0.0, 1.05)
	for i in 4:
		if c > 0.42 + i * 0.04:
			put("g_" + made[i % made.size()], Vector3(x - 0.75 + (i % 2) * 0.5, 0.5, z - 0.2 + (i / 2) * 0.4), i, 0.85)
	if game.place > 0:
		put("dog", Vector3(2.2, 0, z - 1.0), 0.2, 0.85, Color(_clock * 6.0, 0.6 * calm, 0, 0))
	for i in 3 if game.place > 2 else 0:
		var q := fmod(_clock * 0.25 + i / 3.0, 1.0)
		put("cloud", Vector3(-6.4 + q * 0.5, 2.9 + q * 2.0, z - 2.8), i, 0.25 + 0.4 * q * (1.0 - q) * 4.0, Color(0, 0, 0.1, 0))

static func _ease(u: float) -> float:
	return 1.0 - pow(1.0 - clampf(u, 0.0, 1.0), 3.0)

func _worker(t: Dictionary, dt: float, calm: float) -> void:
	# A planter goes to stumps and saplings, a forester to grown trees.
	var aim := Vector3(t.k * 1.1 - 2.0 + t.side * 2.5, 0, _front() - 0.95)
	var seen := 0
	for i in game.trees.size():
		var a := _kind(i)
		if (a < 1 and t.side == 0) or (a == LumberGame.GROWN and t.side == 1):
			if seen == t.k:
				aim = foot(i) + Vector3(0.62 if t.side else -0.5, 0, 0.42)
				break
			seen += 1
	var d: Vector3 = aim - t.p
	var walks := d.length() > 0.08
	if walks:
		t.p = (t.p as Vector3).move_toward(aim, dt * 1.7)
	var at_tree := not walks and aim.z > _front() - 0.5
	var want: float = atan2(d.x, d.z) if walks else ((-2.1 if t.side else 2.2) if at_tree else 0.0)
	t.look = lerp_angle(t.look, want, minf(dt * 9.0, 1.0))
	var go := 0.8 if walks else (1.1 if at_tree else 0.1)
	var beat: float = _clock * (8.0 if walks else (6.0 if at_tree else 1.6)) + t.k
	if at_tree and t.side and sin(beat) > 0.97 and randf() < 0.3:
		burst(t.p + Vector3(-0.4, 0.5, -0.3), Color("e2b47a"), 2, 1.5, 6.0)
	put(t.who, t.p + Vector3(0, absf(sin(beat)) * 0.05 * go * calm, 0), t.look, 0.85, Color(beat, go * calm, 0, 0.06 * sin(beat) * calm if at_tree else 0.0))

func _animals(real: float, calm: float) -> void:
	var w := columns() * WIDE * 0.5
	for k in _herd.size():
		# More animals come back to a healthy forest.
		if _green * 6.0 < k + 1.5:
			continue
		var h: Dictionary = _herd[k]
		h.wait -= real
		if h.wait < 0.0:
			h.wait = randf_range(3.0, 8.0)
			var s := 1.0 if randf() < 0.5 else -1.0
			h.to = Vector3(s * (w + randf_range(0.5, 2.4)), 0, randf_range(_front(), _front() + 6.0)) if k % 2 == 0 else Vector3(randf_range(-w, w), 0, _front() + _rows() * 1.95 + randf_range(-0.3, 1.0))
		var d: Vector3 = h.to - h.p
		var walks := d.length() > 0.1
		if walks:
			h.p += d.normalized() * minf(real * (1.0 if k % 2 == 0 else 1.5), d.length()) * calm
			h.a = lerp_angle(h.a, atan2(d.x, d.z), minf(real * 4.0, 1.0))
		put("deer" if k % 2 == 0 else "squirrel", h.p + Vector3(0, absf(sin(_clock * 7.0)) * (0.12 if k % 2 and walks else 0.0) * calm, 0), h.a, 0.95, Color(_clock * 7.0 + k, (0.7 if walks else 0.0) * calm, 0, 0))
	for i in int(_green * 6.0) + (5 if game.parks > 0 else 0):
		var a := _clock * (0.22 + 0.03 * (i % 3)) + i * 1.9
		var r := 4.5 + i % 4
		var p := target + Vector3(sin(a) * r, 2.9 + 0.35 * (i % 4) + 0.2 * sin(_clock + i), cos(a) * r)
		if not hides(p):
			put("bird", p, a + PI * 0.5, 1.3, Color(_clock * 5.0 + i, calm, 0, 0), [Color.WHITE, Color("ffb0a0"), Color("fff0a0")][i % 3])
	if game.parks > 2:
		for i in 12:
			var a := _clock * 1.7 + i * 2.1
			put("bee", Vector3(-w - 1.2 + sin(a) * 1.1, 0.9 + 0.4 * sin(a * 1.7), _front() + 1.2 + cos(a * 0.8) * 1.6), a + PI * 0.5, 1.2, Color(_clock * 22.0, calm, 0, 0))
	if game.parks > 3:
		for i in 2:
			var u := fmod(_clock * 0.02 * calm + i * 0.5, 1.0)
			put("elephant", Vector3(w + 4.8 + i * 0.6, 0, lerpf(-9.0, 12.0, u)), 0.0, 1.0, Color(_clock * 3.0 + i, 0.5 * calm, 0, 0))
	if game.parks > 1:
		for i in 9:
			put_t("disc", Transform3D(Basis.from_scale(Vector3(0.3, 0.05, 0.05)), Vector3(w + 2.6 + 0.45 * sin(i * 2.0), 0.05, fmod(_clock * 1.1 * calm + i * 2.3, 20.0) - 9.0)), Color(0, 0, 0.5, 0), Color("dff4ff"))
	for i in 7:
		var a := i * 0.9 + _clock * 0.01 * calm
		var p := Vector3(sin(a) * 26.0, 8.0 + i % 3 * 1.5, cos(a) * 26.0)
		if not hides(p):
			put("cloud", p, a, 2.6 + i % 2)
	for i in 14:
		var q := fmod(_clock * 0.09 + i * 0.137, 1.0)
		put_t("leaf", Transform3D(Basis.from_euler(Vector3(_clock * 2.0 + i, i, _clock)), Vector3(sin(i * 2.4 + q) * (w + 1.0), 3.6 * (1.0 - q), _front() + fmod(i * 1.7, 6.0))), Color(0, 0, 0.1, 0), Color.WHITE.lerp(Color("ffb04a"), dryness()) if calm > 0.0 else Color.WHITE)

func dryness() -> float:
	return clampf((0.7 - _green) * 2.0, 0.0, 1.0)
