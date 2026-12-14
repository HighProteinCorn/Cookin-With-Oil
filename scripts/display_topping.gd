extends Sprite2D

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

@onready var spr_b_t_cook = load("res://sprites/beef_cook_top.png")
@onready var spr_b_b_cook = load("res://sprites/beef_cook_bot.png")

@onready var spr_e_cook = load("res://sprites/egg_cook.png")

@onready var spr_lettuce = load("res://sprites/lettuce.png")
@onready var spr_onion = load("res://sprites/onion.png")
@onready var spr_tomato = load("res://sprites/tomato.png")
@onready var spr_cheese = load("res://sprites/cheese.png")
@onready var spr_topbun = load("res://sprites/bun_top.png")
@onready var spr_botbun = load("res://sprites/bun_bot.png")

@onready var patty_top = $PattyTop
var topping = Topping.beef

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func set_sprites():
	if topping == Topping.beef:
		texture = spr_b_b_cook
		patty_top.texture = spr_b_t_cook
	else:
		patty_top.texture == null
		if topping == Topping.lettuce:
			texture = spr_lettuce
		elif topping == Topping.tomato:
			texture = spr_tomato
		elif topping == Topping.onion:
			texture = spr_onion
		elif topping == Topping.cheese:
			texture = spr_cheese
		elif topping == Topping.topbun:
			texture = spr_topbun
		elif topping == Topping.botbun:
			texture = spr_botbun
