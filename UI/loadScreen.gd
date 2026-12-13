extends Control

var gamesavebutton = preload("res://UI/gamesavebutton.tscn")

var selected_save = null

var buttons = []

func _ready():
	load_saves()
	$LoadButton.disabled = true

func load_saves():
	if not DirAccess.get_directories_at("user://").has("saves"):
		DirAccess.make_dir_absolute("user://saves/")
	for file in DirAccess.get_files_at("user://saves/"):
		if file.ends_with(".save"):
			var newgamesave = gamesavebutton.instantiate()
			$ScrollContainer/VBoxContainer.add_child(newgamesave)
			newgamesave.name = file
			newgamesave.set_text(file.left(-5))
			newgamesave.connect("selected", save_selected)
			buttons.append(newgamesave)

func save_selected(button):
	$LoadButton.disabled = false
	for i in buttons:
		i.disabled = false
	button.disabled = true
	selected_save = button.text + ".save"
	var data = Worldwide.read_save("user://saves/" + selected_save)
	if data.is_empty():
		$LoadButton.disabled = true
		$VBoxContainer/DayLabel.set_text("Invalid or unsupported save")
	else:
		$VBoxContainer/DayLabel.set_text("Day " + str(int(data.game.day)))


func _on_load_button_pressed():
	Worldwide.save_file = selected_save
	Worldwide.load_from_save = true
	get_tree().change_scene_to_file("res://game_master.tscn")
