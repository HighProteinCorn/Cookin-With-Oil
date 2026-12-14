extends Node2D

enum Topping{
	beef,
	chicken,
	egg,
	ghost,
	lettuce,
	onion,
	tomato,
	cheese
}

enum Cook{
	raw,
	rare,
	cook,
	burn
}

var toppings = []
var topping_count = 0
var target = 0
var timer

@onready var text = $TabletLabel
@onready var forward_button = $ForwardButton
@onready var back_button = $BackButton



@onready var detector = $Area2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	forward_button.pressed.connect(forward)
	back_button.pressed.connect(back)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("Topping"):
		if !area.get_parent().held && !toppings.has(area.get_parent()):
			var new_topping = area.get_parent()
			toppings.append(new_topping)
			new_topping.area.monitoring = false
			new_topping.area.monitorable = false
			new_topping.falling = false
			new_topping.grabbable = false
			new_topping.reparent(self)
			new_topping.target = new_topping.position
			topping_count += 1
			new_topping.z_index = topping_count
			detector.position.y -= 10
		
		

func forward():
	target += 1
	if target > 7:
		target = 0
	set_text()

func back():
	target -= 1
	if target < 0:
		target = 7
	set_text()

func set_text():
	text.text = str(target + 1)

func clear_toppings():
	for i in toppings:
		i.free()
