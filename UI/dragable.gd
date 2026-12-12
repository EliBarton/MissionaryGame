extends Control

var word = ""
var correct = false
var choice: Button

func initialize(text):
	word = text
	custom_minimum_size = Vector2(maxf(80, text.length() * 14), 44)

func _ready():
	$Area2D.visible = false
	choice = Button.new()
	choice.name = "WordButton"
	choice.text = word
	choice.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(choice)
	choice.pressed.connect(select_word)

func select_word():
	if correct:
		return
	if is_instance_valid(Worldwide.selected_draggable):
		Worldwide.selected_draggable.choice.modulate = Color.WHITE
	Worldwide.selected_draggable = self
	choice.modulate = Color.YELLOW
