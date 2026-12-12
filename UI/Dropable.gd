extends StaticBody2D

var occupied = false
var correct_word = ""
var choice: Button

func _ready():
	$ColorRect.visible = false
	choice = Button.new()
	choice.name = "BlankButton"
	choice.text = "?"
	choice.position = Vector2(-18, -18)
	choice.size = Vector2(36, 36)
	add_child(choice)
	choice.pressed.connect(place_word)

func place_word():
	var selected = Worldwide.selected_draggable
	if occupied or not is_instance_valid(selected):
		return
	if selected.word != correct_word:
		choice.modulate = Color(1, 0.5, 0.5)
		return
	occupied = true
	selected.correct = true
	selected.choice.disabled = true
	selected.choice.modulate = Color.WHITE
	choice.text = selected.word
	choice.size.x = maxf(36, correct_word.length() * 12)
	choice.modulate = Color(0.6, 1, 0.6)
	Worldwide.selected_draggable = null
	Worldwide.numwrong -= 1
