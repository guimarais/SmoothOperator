extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.selecting = false
	game.plant.phase = game.plant.Phase.HANDOVER
	game.plant.ticks = game.plant.DURATION
	game.plant.sales = 976
	game.plant.cash = 1361
	game.refresh()
	assert(game.order.visible and game.order.position == Vector2(900, 630))
	var profit = game.plant.profit()
	var price = game.plant.fuel_bundle_price()
	game.order.pressed.emit()
	assert(game.plant.cash == 1361 - price and game.plant.profit() == profit)
	assert(not game.plant.make_snapshot().has("follower"))
	assert(not game.plant.make_snapshot().has("linked"))
	game.plant.open_outage()
	game.refresh()
	assert(game.reload_button.visible and game.reload_button.position == Vector2(900, 672))
	game.queue_free()
	print("Handover purchase, outage controls and follower removal checks passed")
	quit()
