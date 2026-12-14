extends Node2D

@onready var area = $Area2D
@onready var cam = %Camera
@onready var hand = %MouseHandler

var patty = load("res://scenes/pattygen.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	area.input_pickable = true
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
		if hand.patties == []:
			var new_patty = patty.instantiate()
			$/root.add_child(new_patty)
			new_patty.position = Vector2(position.x, position.y - 30)
			new_patty.cam = cam
			new_patty.hand = hand
			new_patty.meat = new_patty.Meat.beef
			hand.patties.append(new_patty)
	pass # Replace with function body.
