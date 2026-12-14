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

enum Cook{
	raw,
	rare,
	cook,
	burn
}

@onready var spr_b_t_raw = load("res://sprites/beef_raw_top.png")
@onready var spr_b_t_rare = load("res://sprites/beef_rare_top.png")
@onready var spr_b_t_cook = load("res://sprites/beef_cook_top.png")
@onready var spr_b_t_burn = load("res://sprites/beef_burn_top.png")
@onready var spr_b_b_raw = load("res://sprites/beef_raw_bot.png")
@onready var spr_b_b_rare = load("res://sprites/beef_rare_bot.png")
@onready var spr_b_b_cook = load("res://sprites/beef_cook_bot.png")
@onready var spr_b_b_burn = load("res://sprites/beef_burn_bot.png")

@onready var spr_e_raw = load("res://sprites/egg_raw.png")
@onready var spr_e_rare = load("res://sprites/egg_rare.png")
@onready var spr_e_cook = load("res://sprites/egg_cook.png")
@onready var spr_e_burn = load("res://sprites/egg_burn.png")

@onready var spr_lettuce = load("res://sprites/lettuce.png")
@onready var spr_onion = load("res://sprites/onion.png")
@onready var spr_tomato = load("res://sprites/tomato.png")
@onready var spr_cheese = load("res://sprites/cheese.png")
@onready var spr_topbun = load("res://sprites/bun_top.png")

@onready var cam = %Camera
@onready var hand = %MouseHandler
@onready var area = $Area2D

var held = false
var grabbable = true
var mousepos = position
@onready var target = position
var ang_vel = 0

var falling = false

@onready var topping_top = $ToppingTop
@onready var topping_bot = $ToppingBot
var topping = Topping.lettuce
var top_state = Cook.raw
var bot_state = Cook.raw

@onready var snd_splat = $splat

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


func _process(delta):
	rotation += ang_vel
	mousepos = get_viewport().get_mouse_position() - Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) / 2 + cam.position
	if held == true:
		if rotation >= PI/64 || rotation <= -PI/64:
			ang_vel *= -1
		if position.distance_to(mousepos) > 5:
			target = mousepos
	
	if falling and !held:
		target = position
		position.y += 10
	follow_target()
	pass

func set_sprites():
	if topping == Topping.beef || topping == Topping.egg || topping == Topping.chicken || topping == Topping.ghost:
		if topping == Topping.egg:
			topping_top.texture = null
		elif top_state == Cook.raw:
			topping_top.texture = spr_b_t_raw
		elif top_state == Cook.rare:
			topping_top.texture = spr_b_t_rare
		elif top_state == Cook.cook:
			topping_top.texture = spr_b_t_cook
		elif top_state == Cook.burn:
			topping_top.texture = spr_b_t_burn
		
		if bot_state == Cook.raw:
			if topping == Topping.beef:
				topping_bot.texture = spr_b_b_raw
			elif topping == Topping.egg:
				topping_bot.texture = spr_e_raw
		elif bot_state == Cook.rare:
			if topping == Topping.beef:
				topping_bot.texture = spr_b_b_rare
			elif topping == Topping.egg:
				topping_bot.texture = spr_e_rare
		elif bot_state == Cook.cook:
			if topping == Topping.beef:
				topping_bot.texture = spr_b_b_cook
			elif topping == Topping.egg:
				topping_bot.texture = spr_e_cook
		elif bot_state == Cook.burn:
			if topping == Topping.beef:
				topping_bot.texture = spr_b_b_burn
			elif topping == Topping.egg:
				topping_bot.texture = spr_e_cook
	else:
		topping_top.texture == null
		if topping == Topping.lettuce:
			topping_bot.texture = spr_lettuce
		elif topping == Topping.tomato:
			topping_bot.texture = spr_tomato
		elif topping == Topping.onion:
			topping_bot.texture = spr_onion
		elif topping == Topping.cheese:
			topping_bot.texture = spr_cheese
		elif topping == Topping.topbun:
			topping_bot.texture = spr_topbun
	

func _input(event):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT && held && !event.pressed:
		unclicked_on()

func clicked_on():
	if grabbable:
		hand.patties.append(self)

func grab():
	held = true
	hand.holding = true
	hand.current = self
	ang_vel = PI/256
	snd_splat.play()

func unclicked_on():
	held = false
	hand.holding = false
	ang_vel = 0

func follow_target():
	if !falling || (falling && held):
		position += position.direction_to(target) * position.distance_to(target) * 0.4

func trash():
	grabbable = false
	var fade = 1.0
	while fade > 0.0:
		fade -= 2.0/60.0
		topping_top.modulate = Color(1, 1, 1, fade/1)
		topping_bot.modulate = Color(1, 1, 1, fade/1)
		await get_tree().create_timer(1.0/60.0).timeout
	queue_free()


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed && !hand.holding:
			clicked_on()


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("ToppingFall"):
		falling = true
		grabbable = false

func _on_area_2d_area_exited(area: Area2D) -> void:
	if area.is_in_group("ToppingFall"):
		falling = false
		grabbable = true
