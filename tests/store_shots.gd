extends Node
## Real gameplay pictures for the website and stores. Needs a window:
## BT_GALLERY=out_folder godot --path . res://tests/store_shots.tscn
const POPUPS := [4]
var main: BTShell

func _ready() -> void:
	var out := OS.get_environment("BT_GALLERY")
	seed(8)
	for s in [["desktop", Vector2i(1600, 1000)], ["phone", Vector2i(720, 1480)]]:
		DisplayServer.window_set_size(s[1])
		for i in 6:
			if main:
				main.queue_free()
				await get_tree().process_frame
			main = load("res://scenes/main.tscn").instantiate()
			add_child(main)
			await get_tree().process_frame
			await scene(i)
			if "achievements" in main.game:
				main._tick(0.001)
			if not (i in POPUPS):
				main._queue.clear()
				main.close_popup()
			for c in main.hud.get_children():
				if c.get_meta("toast", false):
					c.free()
			await get_tree().create_timer(0.5).timeout
			RenderingServer.force_draw(false)
			get_viewport().get_texture().get_image().save_png("%s/screen-%s%s.png" % [out, s[0], "" if i == 0 else "-%d" % (i + 1)])
	get_tree().quit()

func scene(i: int) -> void:
	var g: LumberGame = main.game
	g.place = [1, 2, 4, 3, 2, 0][i]
	g.trees.clear()
	g._set_plots(30.0)
	for k in g.trees.size():
		var v: int = (k * 7 + i * 3) % 10
		g.trees[k] = [-1.0, 3.0, 14.0, 14.0, 40.0, 40.0, 40.0, 120.0, 120.0, 40.0][v] if i < 5 else [30.0, 30.0, 12.0][k % 3]
	if i == 2:
		for k in g.trees.size():
			g.trees[k] = maxf(g.trees[k], 40.0) if k % 4 else 130.0
	for id in ["planks", "crate", "chair", "table", "cabin", "tower"]:
		if g.known(id) and i < 5:
			g.goods.levels[id] = 14 - g.place
	if i < 5:
		g.upgrades.levels = {"axe": 2 + i, "soil": 2, "sales": 3, "planter": 2, "forester": 1}
		g.stats.values["cut"] = 220
	g.parks = 2 if i == 2 else 0
	g.wallet.add("coins", [4200.0, 61000.0, 3.1e7, 4.8e5, 12000.0, 0.0][i])
	g.wallet.add("logs", [84.0, 212.0, 2600.0, 640.0, 90.0, 0.0][i])
	g._rate = [31.0, 420.0, 91000.0, 5200.0, 300.0, 0.0][i]
	main._tip_shown = true
	main.open_tab(["goods", "forest", "build", "build", "goods", "goods"][i])
	if i == 4:
		main.popup(load("res://assets/trees/old.webp"), "", BT.t("tip.title"), BT.t("tip.info"))
