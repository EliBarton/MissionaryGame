extends Node2D

var dialog_box = preload("res://UI/dialog_box.tscn")
var phase = 1
var movement_start: Vector2

func _ready():
	create_dialog_box("tutorial1")

func on_dialog_finished():
	match phase:
		1:
			$Missionary/Camera.zoom = Vector2(2, 2)
			movement_start = $Missionary.global_position
			phase = 2
		3:
			phase = 4
		5:
			phase = 6

func _process(_delta):
	if phase == 2 and $Missionary.global_position.distance_to(movement_start) > 40:
		phase = 3
		create_dialog_box("tutorial2")

func _unhandled_input(event):
	if phase == 4 and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if (get_canvas_transform().affine_inverse() * event.position).distance_to($Missionary2.global_position) < 45:
			phase = 5
			create_dialog_box("tutorial4")
			get_viewport().set_input_as_handled()

func _on_plane_body_entered(body):
	if phase == 6 and body == $Missionary:
		get_tree().call_deferred("change_scene_to_file", "res://game_master.tscn")

func _on_timer_timeout():
	pass

func create_dialog_box(text_code):
	var new_dialog = dialog_box.instantiate()
	$UI.add_child(new_dialog)
	new_dialog.connect("finished", on_dialog_finished)
	new_dialog.initialize(text_code, true)
