extends SceneTree

# Developer-only driver. It exercises scene transitions and normal controls.
func _initialize():
	call_deferred("run")

func wait(seconds: float):
	await create_timer(seconds, true, false, true).timeout

func click_at(pos: Vector2, ui_action := false):
	Input.warp_mouse(pos)
	var motion = InputEventMouseMotion.new()
	motion.position = pos
	motion.global_position = pos
	if ui_action:
		Input.parse_input_event(motion)
	else:
		root.push_input(motion, true)
	await wait(0.1)
	var event = InputEventMouseButton.new()
	event.position = pos
	event.global_position = pos
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = true
	if ui_action:
		Input.parse_input_event(event)
	else:
		root.push_input(event, true)
	await wait(0.1)
	event = event.duplicate()
	event.pressed = false
	if ui_action:
		Input.parse_input_event(event)
	else:
		root.push_input(event, true)
	await process_frame

func check(condition: bool, message: String):
	if not condition:
		printerr("FAIL: " + message)
		quit(1)
		return false
	print("PASS: " + message)
	return true

func run():
	change_scene_to_file("res://UI/main_menu.tscn")
	await wait(0.5)
	var menu = current_scene
	menu.get_node("Main/newGame").pressed.emit()
	await wait(2)
	menu.get_node("newScreen/Label/LineEdit").text = "Test"
	menu.get_node("newScreen/Label/LineEdit").text_changed.emit("Test")
	menu.get_node("newScreen/Label2/LineEdit2").text = "Companion"
	menu.get_node("newScreen/Label2/LineEdit2").text_changed.emit("Companion")
	await wait(0.3)
	print("TRACE: picked=", menu.is_name_picked, " paused=", paused, " disabled=", menu.get_node("newScreen/startButton").disabled)
	if not check(not menu.get_node("newScreen/startButton").disabled, "two names enable Start"): return
	menu.get_node("newScreen/startButton").pressed.emit()
	await wait(3)
	if not check(current_scene.name == "Tutorial", "main menu enters tutorial"): return
	print("TRACE: tutorial loaded")
	await wait(0.7)
	await click_at(Vector2(900, 900), true)
	await wait(0.6)
	await click_at(Vector2(900, 900), true)
	await wait(0.6)
	var tutorial = current_scene
	if not check(tutorial.phase == 2, "tutorial asks for movement"): return
	var player = tutorial.get_node("Missionary")
	var start = player.global_position
	var target_screen = player.get_canvas_transform() * (start + Vector2(120, 0))
	print("TRACE: click target ", target_screen, " player ", start)
	await click_at(target_screen)
	await wait(3)
	print("TRACE: player ", player.global_position, " phase ", tutorial.phase, " mouse ", player.get_global_mouse_position(), " target ", player.tutorial_target, " camera ", player.get_node("Camera").mouse_position)
	if not check(tutorial.phase == 3, "click moves player and advances tutorial"): return
	await wait(0.6)
	await click_at(Vector2(900, 900), true)
	await wait(0.7)
	if not check(tutorial.phase == 4, "tutorial asks to click companion"): return
	var companion = tutorial.get_node("Missionary2")
	var companion_screen = companion.get_canvas_transform() * companion.global_position
	await click_at(companion_screen)
	await wait(0.7)
	if not check(tutorial.phase == 5, "companion click starts final instruction"): return
	await click_at(Vector2(900, 900), true)
	await wait(0.6)
	await click_at(Vector2(900, 900), true)
	await wait(0.6)
	if not check(tutorial.phase == 6, "tutorial enables plane"): return
	var plane = tutorial.get_node("Plane")
	await click_at(plane.get_canvas_transform() * plane.global_position)
	await wait(12)
	if not check(current_scene.name == "Game Master", "plane enters field"): return
	print("TRACE: field entered")
	await wait(4)
	var game = current_scene
	var field = game.get_node("SubViewportContainer/SubViewport/Level")
	var person = field.get_node("Man14")
	var player2 = field.get_node("Missionary")
	var press = InputEventMouseButton.new()
	press.button_index = MOUSE_BUTTON_LEFT
	press.pressed = true
	seed(20261212) # Reproducible random stream; outcomes still use game rules.
	person.get_node("Hitbox").input_event.emit(field.get_viewport(), press, 0)
	for attempt in range(30):
		if not person.approaching:
			break
		await wait(1)
	print("TRACE: encounter ", person.first_name, " ", person.last_name, " distance=", player2.global_position.distance_to(person.global_position), " record=", person.person_record != null, " dialog=", game.get_node("UI").get_child_count())
	# Dialogue is advanced through the same shoot action as a player click.
	for i in range(6):
		await click_at(Vector2(900, 900), true)
		await wait(0.6)
	print("TRACE: after conversation record=", person.person_record != null)
	if not check(person.person_record != null, "encounter creates a named record"): return
	person.get_node("Hitbox").input_event.emit(field.get_viewport(), press, 0)
	await wait(1)
	var teaching = game.get_node("UI/TeachingScreen")
	if not check(teaching.visible, "revisit opens teaching"): return
	teaching.get_node("DragandDrop/LessonToTeach/ButtonContainer/Restoration").pressed.emit()
	await wait(1)
	print("TRACE: scripture ", teaching.get_node("DragandDrop/Reference").text, " blanks=", teaching.dropables.size())
	if not check(teaching.dropables.size() > 0, "scripture puzzle created"): return
	for blank in teaching.dropables:
		var found = false
		for word in teaching.dragables:
			if not word.correct and word.word == blank.correct_word:
				word.choice.pressed.emit()
				blank.choice.pressed.emit()
				found = true
				break
		if not check(found and blank.occupied, "matched a scripture word"): return
	await wait(0.5)
	if not check(teaching.get_node("DragandDrop/Invitation").visible, "completed puzzle reveals invitation"): return
	teaching.get_node("DragandDrop/Invitation/ButtonContainer/pamphlet").pressed.emit()
	await wait(0.5)
	if not check(person.pamphletInvite == 1, "pamphlet invitation recorded for " + person.first_name + " " + person.last_name): return
	print("TRACE: taught ", person.first_name, " ", person.last_name, "; pamphlet pending")
	if "--save-check" in OS.get_cmdline_user_args():
		await test_save_resume()
		return
	Engine.time_scale = 4.0 # Speeds animations and timers, never changes game outcomes.
	var book = game.get_node("UI/Areabook")
	for target_day in range(2, 8):
		book.get_node("ColorRect/Buttons/ButtonMenu").pressed.emit()
		book.get_node("ColorRect/Menu/goHomeButton").pressed.emit()
		await wait(1.5)
		var skills = game.get_node("UI/SkillScreen")
		if skills.visible:
			skills.get_node("LeftSide/Diligence/diligenceButton").pressed.emit()
			skills.get_node("continueButton").pressed.emit()
		await wait(2.5)
		if not check(game.day == target_day, "advanced to day " + str(target_day)): return
		if target_day == 2:
			if not check(person.pamphletInvite in [2, 3], "next-day pamphlet outcome resolved"): return
			if not check(person.person_record.pamphletInvite == person.pamphletInvite, "record matches follow-up outcome"): return
			print("TRACE: pamphlet result=", person.pamphletInvite)
	var church = game.get_node_or_null("ChurchScreen")
	if not check(church != null, "Sunday church screen appears"): return
	church.get_node("Church/continueButton").pressed.emit()
	await wait(0.5)
	if not check(church.get_node("Accounting").visible, "Sunday accounting is shown"): return
	print("TRACE: SUNDAY people=", church.get_node("Accounting/VBoxContainer/NewPeeps/Number").text, " at church=", church.get_node("Accounting/VBoxContainer/AtChurch/Number").text)
	church.get_node("Accounting/ContinueButton").pressed.emit()
	await wait(1)
	if not check(current_scene.name != "Game Master", "ending returns to main menu"): return
	print("PASS: full week complete")
	quit(0)

func reload_from_menu():
	change_scene_to_file("res://UI/main_menu.tscn")
	await wait(0.5)
	var menu = current_scene
	menu.get_node("Main/loadGame").pressed.emit()
	await wait(2)
	var load_screen = menu.get_node("loadScreen")
	var button = null
	for candidate in load_screen.get_node("ScrollContainer/VBoxContainer").get_children():
		if candidate.text == "Test_Companion":
			button = candidate
			break
	if not check(button != null, "save appears in main-menu load list"): return null
	button.pressed.emit()
	if not check(not load_screen.get_node("LoadButton").disabled, "valid save is selectable"): return null
	load_screen.get_node("LoadButton").pressed.emit()
	await wait(1)
	return current_scene

func test_save_resume():
	var worldwide = root.get_node("Worldwide")
	var game = await reload_from_menu()
	if game == null: return
	var person = game.get_node("SubViewportContainer/SubViewport/Level/Man14")
	if not check(worldwide.missionary1name == "Test" and worldwide.missionary2name == "Companion", "reload restores names"): return
	if not check(game.day == 1 and person.person_record != null and person.pamphletInvite == 1, "reload restores day, person and pending invitation"): return
	await wait(4)
	var book = game.get_node("UI/Areabook")
	book.get_node("ColorRect/Buttons/ButtonMenu").pressed.emit()
	book.get_node("ColorRect/Menu/goHomeButton").pressed.emit()
	await wait(8)
	var outcome = person.pamphletInvite
	if not check(outcome in [2, 3], "pending invitation resolves after reload"): return
	game = await reload_from_menu()
	if game == null: return
	person = game.get_node("SubViewportContainer/SubViewport/Level/Man14")
	if not check(game.day == 2 and person.pamphletInvite == outcome and person.person_record.pamphletInvite == outcome, "second reload preserves resolved outcome"): return
	if not check(game.person_records.size() == 1, "reload creates exactly one person record"): return
	if not check(worldwide.read_save("user://saves/missing.save").is_empty(), "missing save rejected"): return
	var file = FileAccess.open("user://saves/bad.save", FileAccess.WRITE)
	file.store_string("not json")
	file.close()
	if not check(worldwide.read_save("user://saves/bad.save").is_empty(), "malformed save rejected"): return
	print("PASS: save/resume slice complete; outcome=", outcome)
	quit(0)
