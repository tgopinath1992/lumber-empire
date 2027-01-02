extends Node
## Opens the real game without a screen and uses every tab and pop-up.
func _ready() -> void:
	var main: BTShell = load("res://scenes/main.tscn").instantiate()
	add_child(main)
	await get_tree().process_frame
	for i in 9:
		main.game.trees[i] = 40.0
	main._touch(main.view.next_job())
	main._touch(main.view.next_job())
	for i in range(1, 7):
		main._touch(i)
	var ok: bool = main.game.stats.value("cut") >= 6
	main.close_popup()
	main.game.wallet.add("coins", 1e12)
	for step in 8:
		for i in main.game.trees.size():
			main.game.trees[i] = 120.0
		main._move()
		main._protect()
		main.close_popup()
	ok = ok and main.game.parks == 4
	for i in 30:
		main._process(0.1)
	for t in main.tabs:
		main.open_tab(t)
		main._update()
		await get_tree().process_frame
		ok = ok and main.list.get_child_count() > 0
	main._came_back(4000.0)
	main.ask_reset()
	await get_tree().process_frame
	main.close_popup()
	BT.settings.set_value("high_contrast", true)
	BT.settings.set_value("large_text", true)
	await get_tree().process_frame
	await get_tree().process_frame
	main.open_tab("more")
	ok = ok and main.list.get_child_count() > 4
	print("SMOKE ", "ok" if ok else "FAILED")
	get_tree().quit(0 if ok else 1)
