class_name LumberStage
extends Control
## The glade: trees in rows, which grow, are felled and are planted again.

signal touched(plot: int)

const NAMES := ["sapling", "young", "grown", "old"]
## Width of each age as a share of its space, and how far its roots sit below the line.
const WIDE := [0.42, 0.66, 1.05, 1.36]
var game: LumberGame
var font: Font
var _art: Array = []
var _stump: Texture2D
var _back: Array = []
var _time := 0.0
var _pop: Array = []
var _age: Array = []
var _falls: Array = []
var _float: Array = []
var _leaves: Array = []

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	for n in NAMES:
		_art.append(load("res://assets/trees/%s.webp" % n))
	_stump = load("res://assets/trees/stump.webp")
	for n in ["glade", "town"]:
		_back.append(load("res://assets/places/%s.webp" % n))
	for i in 16:
		_leaves.append([randf(), randf(), randf_range(0.02, 0.05), randf() * TAU])

func _process(delta: float) -> void:
	_time += delta
	while _pop.size() < game.trees.size():
		_pop.append(1.0)
		_age.append(_kind(_age.size()))
	_pop.resize(game.trees.size())
	_age.resize(game.trees.size())
	for i in _pop.size():
		_pop[i] = minf(_pop[i] + delta * 4.0, 1.0)
		if _kind(i) != _age[i]:
			_age[i] = _kind(i)
			_pop[i] = 0.0
	for f in _float + _falls:
		f.t += delta
	_float = _float.filter(func(f: Dictionary) -> bool: return f.t < 1.1)
	_falls = _falls.filter(func(f: Dictionary) -> bool: return f.t < 0.7)
	queue_redraw()

func _kind(i: int) -> int:
	return -1 if game.is_stump(i) else game.age_of(i)

## Trees in each row. Wide screens get fewer rows.
func columns() -> int:
	var n := game.trees.size()
	return ceili(n / (3.0 if size.x > size.y * 1.25 or n <= 12 else 4.0))

func _rows() -> int:
	return ceili(game.trees.size() / float(columns()))

func cell() -> float:
	return minf(size.x * 0.94 / columns(), size.y * 0.62 / _rows() * 1.55)

## Where the roots of a tree are.
func foot(i: int) -> Vector2:
	var c := columns()
	@warning_ignore("integer_division")
	var row := i / c
	var deep := row / maxf(_rows() - 1, 1.0)
	var near := lerpf(0.86, 1.0, deep)
	var x := (i % c - (c - 1) * 0.5 + (0.16 if row % 2 == 1 else -0.16)) * cell() * near
	return Vector2(size.x * 0.5 + x, lerpf(size.y * 0.5, size.y - 62.0, deep))

func _scale(i: int) -> float:
	@warning_ignore("integer_division")
	return lerpf(0.8, 1.0, (i / columns()) / maxf(_rows() - 1, 1.0))

func say(i: int, text: String, color := Color.WHITE) -> void:
	_float.append({"p": foot(i) - Vector2(0, cell() * 0.5), "text": text, "c": color, "t": 0.0})

func fall(i: int, age: int) -> void:
	if BT.motion():
		_falls.append({"i": i, "a": age, "t": 0.0, "d": 1.0 if i % 2 == 0 else -1.0})

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var i := tree_at(event.position)
		if i >= 0:
			touched.emit(i)

func tree_at(p: Vector2) -> int:
	var best := -1
	var near := INF
	for i in game.trees.size():
		var d := p - (foot(i) - Vector2(0, cell() * 0.28 * _scale(i)))
		var v := Vector2(d.x, d.y * 0.85).length()
		if v < near:
			near = v
			best = i
	return best if near < cell() * 0.62 else -1

## Keyboard play: plant a stump, or fell a grown tree.
func next_job() -> int:
	for want in [-1, LumberGame.GROWN]:
		for i in game.trees.size():
			if _kind(i) == want:
				return i
	return -1

func _draw() -> void:
	var t: Texture2D = _back[1 if game.place == game.cfg.places.size() - 1 else 0]
	var k := maxf(size.x / t.get_width(), size.y / t.get_height())
	var ts := t.get_size() * k
	draw_texture_rect(t, Rect2(Vector2((size.x - ts.x) * 0.5, size.y - ts.y), ts), false)
	var h := game.health()
	for i in game.trees.size():
		_tree(i)
	# A tired forest looks dry, a healthy one has leaves in the air.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.36, 0.12, clampf(0.45 - h, 0.0, 0.45) * 0.75))
	if h > 0.6 and BT.motion():
		for l in _leaves:
			var y := fmod(l[1] + _time * l[2], 1.0)
			var p := Vector2((l[0] + 0.03 * sin(_time + l[3])) * size.x, y * size.y)
			draw_set_transform(p, _time + l[3], Vector2(1.0, 0.5))
			draw_circle(Vector2.ZERO, 6.0, Color(0.72, 0.86, 0.3, 0.75 * sin(y * PI)))
		draw_set_transform(Vector2.ZERO)
	for f in _float:
		var a: float = 1.0 - smoothstep(0.6, 1.1, f.t)
		var w := font.get_string_size(f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x
		var p: Vector2 = f.p - Vector2(w * 0.5, f.t * 80.0)
		p.x = clampf(p.x, 10.0, size.x - w - 10.0)
		draw_string_outline(font, p, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, 12, Color(0.07, 0.14, 0.05, a))
		draw_string(font, p, f.text, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(f.c, a))

func _tree(i: int) -> void:
	var p := foot(i)
	var s := cell() * _scale(i)
	var a := _kind(i)
	var e: float = _pop[i] if i < _pop.size() else 1.0
	draw_set_transform(p, 0.0, Vector2(1.0, 0.32))
	draw_circle(Vector2.ZERO, s * (0.24 if a < 1 else 0.34), Color(0.08, 0.12, 0.02, 0.28))
	if a < 0:
		draw_set_transform(Vector2.ZERO)
		_picture(_stump, p, s * 0.56, 0.0, 1.0)
	else:
		draw_set_transform(Vector2.ZERO)
		var sway := 0.014 * sin(_time * 1.3 + i * 1.7) if BT.motion() else 0.0
		var z := 1.0 + 0.16 * sin(e * PI) if BT.motion() else 1.0
		_picture(_art[a], p, s * WIDE[a] * z, sway, 1.0)
	for f in _falls:
		if f.i == i:
			var q: float = f.t / 0.7
			_picture(_art[f.a], p, s * WIDE[f.a], f.d * q * q * 1.5, 1.0 - smoothstep(0.65, 1.0, q))

func _picture(t: Texture2D, p: Vector2, w: float, turn: float, alpha: float) -> void:
	draw_set_transform(p, turn, Vector2.ONE)
	draw_texture_rect(t, Rect2(-w * 0.5, -w * 0.95, w, w), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
