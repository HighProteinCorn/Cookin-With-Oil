extends Node2D


var spr_up = load("res://sprites/button_send.png")
var spr_down = load("res://sprites/button_send_press.png")
@onready var sprite = $ButtonSend
@onready var order_handler = get_parent()

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			clicked_on()
		else:
			unclicked_on()

func _input(event):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && !event.pressed:
		sprite.texture = spr_up

func clicked_on():
	sprite.texture = spr_down

func unclicked_on():
	order_handler.send_burger()
