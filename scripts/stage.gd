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
var _chips: Array = []

func _ready() -> void:
	mouse_filter = MOUSE_FILTER_STOP
	for n in NAMES:
		_art.append(load("res://assets/trees/%s.webp" % n))
	_stump = load("res://assets/trees/stump.webp")
	for n in ["glade", "town"]:
		_back.append(load("res://assets/places/%s.webp" % n))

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
	for b in _chips:
		b.t += delta
		b.v.y += 800.0 * delta
		b.p += b.v * delta
	_chips = _chips.filter(func(b: Dictionary) -> bool: return b.t < 0.8)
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
		for n in 12:
			_chips.append({"p": foot(i) - Vector2(0, 14), "v": Vector2(randf_range(-190, 190), randf_range(-340, -120)), "t": 0.0})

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
	if BT.motion():
		_birds(h)
	for i in game.trees.size():
		_tree(i)
	for b in _chips:
		draw_set_transform(b.p, b.t * 9.0, Vector2.ONE)
		draw_rect(Rect2(-6, -3, 12, 6), Color(0.86, 0.62, 0.34, 1.0 - b.t / 0.8))
	draw_set_transform(Vector2.ZERO)
	# A tired forest looks dry.
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.55, 0.36, 0.12, clampf(0.45 - h, 0.0, 0.45) * 0.75))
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
		# The wind runs through the forest from the left.
		var gust := 0.5 + 0.5 * sin(_time * 0.55 - p.x * 0.004)
		var wind: float = s * WIDE[a] * (0.012 + 0.045 * gust) * sin(_time * 1.9 - p.x * 0.01 + i) if BT.motion() else 0.0
		var z := 1.0 + 0.16 * sin(e * PI) if BT.motion() else 1.0
		var w: float = s * WIDE[a] * z
		BTLively.bend(self, _art[a], Rect2(p - Vector2(w * 0.5, w * 0.95), Vector2(w, w)), func(u: float) -> float: return wind * (1.0 - u) * (1.0 - u))
		if a == LumberGame.GROWN and BT.motion():
			var glint := fmod(_time * 0.6 + i * 0.37, 2.4)
			if glint < 1.0:
				_star(p - Vector2(w * (0.22 * sin(i * 2.1)), w * 0.62), 13.0 * sin(glint * PI), Color(1.0, 0.95, 0.6, sin(glint * PI)))
	for f in _falls:
		if f.i == i:
			var q: float = f.t / 0.7
			_picture(_art[f.a], p, s * WIDE[f.a], f.d * q * q * 1.5, 1.0 - smoothstep(0.65, 1.0, q))

func _star(c: Vector2, r: float, color: Color) -> void:
	draw_line(c - Vector2(r, 0), c + Vector2(r, 0), color, 3.0, true)
	draw_line(c - Vector2(0, r), c + Vector2(0, r), color, 3.0, true)
	draw_circle(c, r * 0.3, color)

## Birds cross the sky, more of them over a healthy forest.
func _birds(h: float) -> void:
	for i in int(h * 6.0):
		var u := fmod(_time * (0.03 + 0.006 * (i % 3)) + i * 0.083, 1.2) - 0.1
		var p := Vector2(u * size.x, size.y * (0.2 + 0.035 * (i % 4)) + sin(_time * 1.1 + i) * 9.0)
		var wing := 9.0 * sin(_time * 9.0 + i * 1.9)
		var span := 13.0 + 3.0 * (i % 3)
		draw_polyline(PackedVector2Array([p + Vector2(-span, -wing), p + Vector2(-span * 0.45, -wing * 0.4 - 3.0), p, p + Vector2(span * 0.45, -wing * 0.4 - 3.0), p + Vector2(span, -wing)]), Color(0.13, 0.18, 0.13, 0.75), 3.0, true)

func _picture(t: Texture2D, p: Vector2, w: float, turn: float, alpha: float) -> void:
	draw_set_transform(p, turn, Vector2.ONE)
	draw_texture_rect(t, Rect2(-w * 0.5, -w * 0.95, w, w), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
