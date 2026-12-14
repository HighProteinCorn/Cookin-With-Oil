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
	topbun
}

@onready var cam = %Camera
@onready var hand = %MouseHandler
@onready var fake = $FakeTopping
@onready var toppinggen = load("res://scenes/topping.tscn")
@export var topping: Topping
@export var wall_mount: bool = false

@onready var spr_lettuce = load("res://sprites/lettuce.png")
@onready var spr_onion = load("res://sprites/onion.png")
@onready var spr_tomato = load("res://sprites/tomato.png")
@onready var spr_cheese = load("res://sprites/cheese.png")
@onready var spr_topbun = load("res://sprites/bun_top.png")

var current = null

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_fake()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func new_topping():
	current = toppinggen.instantiate()
	$/root.add_child(current)
	current.position = Vector2(position.x, position.y)
	current.topping = topping
	current.set_sprites()
	current.cam = cam
	current.hand = hand
	hand.patties.append(current)


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && event.pressed:
		if hand.patties == []:
			new_topping()
			drop_fake()
	pass # Replace with function body.

func drop_fake():
	$Area2D.monitoring = false
	fake.position.y -= 600
	while fake.position.y < 0:
		fake.position.y += 20
		await get_tree().create_timer(1.0/60.0).timeout
	fake.position.y = 0
	$Area2D.monitoring = true

func set_fake():
	if topping == Topping.lettuce:
			fake.texture = spr_lettuce
	elif topping == Topping.tomato:
		fake.texture = spr_tomato
	elif topping == Topping.onion:
		fake.texture = spr_onion
	elif topping == Topping.cheese:
		fake.texture = spr_cheese
	elif topping == Topping.topbun:
		fake.texture = spr_topbun
