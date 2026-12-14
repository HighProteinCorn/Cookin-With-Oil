extends Node2D

enum Topping{
	beef,
	chicken,
	egg,
	ghost,
	lettuce,
	onion,
	tomato,
	cheese,
	topbun,
	botbun
}

@onready var topping_prefab = load("res://scenes/display_topping.tscn")
@onready var text = $Label

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func display_order(burger):
	var display_pos = Vector2(0, 565 - 325)
	var new_topping = new_display(Topping.botbun)
	add_child(new_topping)
	new_topping.position = display_pos
	display_pos.y -= 56
	new_topping.set_sprites()
	for topping in burger.toppings:
		new_topping = new_display(topping.topping)
		add_child(new_topping)
		new_topping.position = display_pos
		display_pos.y -= 56
		new_topping.set_sprites()

func new_display(topping) -> Node2D:
	var new_topping = topping_prefab.instantiate()
	new_topping.topping = topping
	return new_topping
