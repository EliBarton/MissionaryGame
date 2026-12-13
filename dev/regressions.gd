extends SceneTree

func _initialize():
	call_deferred("run")

func verify(ok: bool, description: String) -> bool:
	if not ok:
		printerr("FAIL: ", description)
		quit(1)
		return false
	print("PASS: ", description)
	return true

func run():
	root.get_node("Worldwide").missionary1name = "Test"
	root.get_node("Worldwide").missionary2name = "Companion"
	change_scene_to_file("res://game_master.tscn")
	await create_timer(0.5).timeout
	var game = current_scene
	var person = game.get_node("SubViewportContainer/SubViewport/Level/Man14")
	person.create_new_person_record()
	game.person_being_taught(person)
	var lesson = game.get_node("UI/TeachingScreen")
	lesson.get_node("DragandDrop/LessonToTeach/ButtonContainer/Restoration").pressed.emit()
	await process_frame
	lesson.get_node("backButton").pressed.emit()
	if not verify(not lesson.visible and person.pamphletInvite == 0 and game.lessons == 0, "cancelled lesson records no invitation or lesson"): return
	if not verify(root.get_node("Worldwide").numwrong == 0, "cancel resets unfinished puzzle"): return
	# A low level and a seeded normal level force the two branches of the real random rule.
	person.level = 0
	person.pamphletInvite = 1
	seed(12)
	person.new_day()
	if not verify(person.pamphletInvite == 3 and person.person_record.pamphletInvite == 3 and not person.kept_last_commitment, "not-kept result reaches record"): return
	person.level = 10
	person.pamphletInvite = 1
	seed(20261212)
	person.new_day()
	if not verify(person.pamphletInvite == 2 and person.person_record.pamphletInvite == 2 and person.kept_last_commitment, "kept result reaches record"): return
	print("PASS: focused regressions")
	quit(0)
