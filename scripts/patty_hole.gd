extends Node2D

@onready var cam = %Camera
@onready var hand = %MouseHandler

var current = null
var toppinggen = load("res://scenes/topping.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if current == null && hand.prepped != []:
		if hand.prepped[0] != null:
			new_patty_topping()
	if current != null:
		if current.held:
			current = null

func new_patty_topping():
	var patty_data = hand.prepped.pop_front()
	var new_patty = toppinggen.instantiate()
	$/root.add_child(new_patty)
	current = new_patty
	new_patty.position = Vector2(position.x, position.y)
	new_patty.cam = cam
	new_patty.hand = hand
	new_patty.position = position
	new_patty.target = position
	if patty_data.is_in_group("PattyGen"):
		match patty_data.meat:
			patty_data.Meat.beef:
				new_patty.topping = new_patty.Topping.beef
			patty_data.Meat.chicken:
				new_patty.topping = new_patty.Topping.chicken
			patty_data.Meat.egg:
				new_patty.topping = new_patty.Topping.egg
			patty_data.Meat.ghost:
				new_patty.topping = new_patty.Topping.ghost
	else:
		new_patty.topping = patty_data.topping
		
	new_patty.top_state = patty_data.top_state
	new_patty.bot_state = patty_data.bot_state
	new_patty.set_sprites()
	patty_data.free()
