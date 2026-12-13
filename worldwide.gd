extends Node

var missionary1name = ""
var missionary2name = ""
var is_dragging = false
var selected_draggable = null
var numwrong = 0
var cardio = 0
var getout = 0
var diligence = 0
var load_from_save = false
var save_file = null
var autosave = false

func start_session():
	if load_from_save:
		var data = read_save("user://saves/" + str(save_file))
		if data.is_empty():
			push_error("Unable to load save: invalid or missing file")
			return
		missionary1name = data.names[0]
		missionary2name = data.names[1]
		cardio = int(data.skills[0])
		getout = int(data.skills[1])
		diligence = int(data.skills[2])
		var game = get_node("/root/Game Master")
		for key in ["day", "level", "xp", "xp_total", "newpeeps", "atchurch", "ondate", "baptized"]:
			game.set(key, int(data.game[key]) if key in ["day", "level", "newpeeps", "atchurch", "ondate", "baptized"] else data.game[key])
		var field = game.get_node("SubViewportContainer/SubViewport/Level")
		for id in data.people:
			var person = field.get_node_or_null(NodePath(id))
			if person == null or not person.is_in_group("gentiles"):
				continue
			var saved = data.people[id]
			for key in ["level", "xp", "xp_total", "acceptance_factor", "last_taught_day", "kept_last_commitment", "pamphletInvite", "bomInvite", "churchInvite", "baptismInvite", "new_person"]:
				person.set(key, int(saved[key]) if key in ["level", "xp", "xp_total", "last_taught_day", "pamphletInvite", "bomInvite", "churchInvite", "baptismInvite"] else saved[key])
			if saved.has_record:
				person.create_new_person_record()
				person.state = person.STATE_FRIEND
				person.get_node("Name").set_text(person.first_name + " " + person.last_name)
				game.update_commitments.connect(person.new_day)
				person.update_record()
		autosave = true
		load_from_save = false

func save_game():
	var game = get_node_or_null("/root/Game Master")
	if game == null or missionary1name.is_empty() or missionary2name.is_empty():
		return false
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("user://saves"))
	var data = {"version": 1, "names": [missionary1name, missionary2name], "skills": [cardio, getout, diligence], "game": {}, "people": {}}
	for key in ["day", "level", "xp", "xp_total", "newpeeps", "atchurch", "ondate", "baptized"]:
		data.game[key] = game.get(key)
	var field = game.get_node("SubViewportContainer/SubViewport/Level")
	for person in field.get_children():
		if not person.is_in_group("gentiles"):
			continue
		var saved = {"has_record": person.person_record != null}
		for key in ["level", "xp", "xp_total", "acceptance_factor", "last_taught_day", "kept_last_commitment", "pamphletInvite", "bomInvite", "churchInvite", "baptismInvite", "new_person"]:
			saved[key] = person.get(key)
		data.people[str(person.name)] = saved
	var safe_name = (missionary1name + "_" + missionary2name).validate_filename()
	var target = "user://saves/" + safe_name + ".save"
	var tmp = target + ".tmp"
	var file = FileAccess.open(tmp, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(data))
	file.close()
	return DirAccess.rename_absolute(ProjectSettings.globalize_path(tmp), ProjectSettings.globalize_path(target)) == OK

func read_save(path):
	var file = FileAccess.open(path, FileAccess.READ)
	if file == null:
		return {}
	var parser = JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		return {}
	var data = parser.data
	if not data is Dictionary or data.get("version") != 1 or not data.get("names") is Array or data.names.size() != 2 or not data.get("skills") is Array or data.skills.size() != 3 or not data.get("game") is Dictionary or not data.get("people") is Dictionary:
		return {}
	for key in ["day", "level", "xp", "xp_total", "newpeeps", "atchurch", "ondate", "baptized"]:
		if not data.game.has(key) or not (data.game[key] is int or data.game[key] is float):
			return {}
	for person in data.people.values():
		if not person is Dictionary:
			return {}
		for key in ["has_record", "level", "xp", "xp_total", "acceptance_factor", "last_taught_day", "kept_last_commitment", "pamphletInvite", "bomInvite", "churchInvite", "baptismInvite", "new_person"]:
			if not person.has(key):
				return {}
	return data

func hit_stop():
	Engine.time_scale = 0
	await get_tree().create_timer(0.2, true, false, true).timeout
	Engine.time_scale = 1

func reset_session():
	missionary1name = ""
	missionary2name = ""
	cardio = 0
	getout = 0
	diligence = 0
	load_from_save = false
	save_file = null
	autosave = false
	numwrong = 0
