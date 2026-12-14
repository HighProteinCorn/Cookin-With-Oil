extends Node2D

enum Meat{
	beef,
	chicken,
	egg,
	ghost
}

enum Cook{
	raw,
	rare,
	cook,
	burn
}

@onready var area = $Area2D
@onready var patty_top = $PattyTop
@onready var patty_bot = $PattyBot
@onready var cam = %Camera
@onready var hand = %MouseHandler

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

var held = false
var grabbable = true
var mousepos = position
@onready var target = position
var ang_vel = 0

var flipped = false
var top_cook = 0
var bot_cook = 0
var top_state = Cook.raw
var bot_state = Cook.raw
@export var meat = Meat.beef

var cook_speed = 1.0/(60.0 * 30.0)
var oiled = false

var rare_thresh = 0.25
var cook_thresh = 0.7
var burn_thresh = 1.0

@onready var snd_splat = $splat

func _ready():
	area.input_pickable = true
	set_sprites()

func _process(delta):
	rotation += ang_vel
	mousepos = get_viewport().get_mouse_position() - Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) / 2 + cam.position
	if held == true:
		if rotation >= PI/64 || rotation <= -PI/64:
			ang_vel *= -1
		if position.distance_to(mousepos) > 5:
			target = mousepos
	follow_target()
	pass

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed && !hand.holding:
			clicked_on()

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
	position += position.direction_to(target) * position.distance_to(target) * 0.4

func trash():
	grabbable = false
	var fade = 1.0
	while fade > 0.0:
		fade -= 2.0/60.0
		patty_top.modulate = Color(1, 1, 1, fade/1)
		patty_bot.modulate = Color(1, 1, 1, fade/1)
		await get_tree().create_timer(1.0/60.0).timeout
	get_parent().remove_child(self)

func flip():
	while rotation <= PI/2:
		rotation += PI/16
		await get_tree().create_timer(1.0/60.0).timeout
	rotation = -PI/2
	flipped = !flipped
	set_sprites()
	while rotation < 0:
		rotation += PI/16
		await get_tree().create_timer(1.0/60.0).timeout
	rotation = 0
	if held == true:
		pass

func cook():
	if !flipped:
		bot_cook += cook_speed
		if bot_cook > burn_thresh && !oiled:
			bot_state = Cook.burn
			set_sprites()
		elif bot_cook > cook_thresh:
			bot_state = Cook.cook
			set_sprites()
		elif bot_cook > rare_thresh:
			bot_state = Cook.rare
			set_sprites()
		
	else:
		top_cook += cook_speed
		if top_cook > burn_thresh && !oiled:
			top_state = Cook.burn
			set_sprites()
		elif top_cook > cook_thresh:
			top_state = Cook.cook
			set_sprites()
		elif top_cook > rare_thresh:
			top_state = Cook.rare
			set_sprites()

func set_sprites():
	if !flipped:
		if meat == Meat.egg:
			patty_top.texture = null
		elif top_state == Cook.raw:
			patty_top.texture = spr_b_t_raw
		elif top_state == Cook.rare:
			patty_top.texture = spr_b_t_rare
		elif top_state == Cook.cook:
			patty_top.texture = spr_b_t_cook
		elif top_state == Cook.burn:
			patty_top.texture = spr_b_t_burn
		
		if bot_state == Cook.raw:
			if meat == Meat.beef:
				patty_bot.texture = spr_b_b_raw
			elif meat == Meat.egg:
				patty_bot.texture = spr_e_raw
		elif bot_state == Cook.rare:
			if meat == Meat.beef:
				patty_bot.texture = spr_b_b_rare
			elif meat == Meat.egg:
				patty_bot.texture = spr_e_rare
		elif bot_state == Cook.cook:
			if meat == Meat.beef:
				patty_bot.texture = spr_b_b_cook
			elif meat == Meat.egg:
				patty_bot.texture = spr_e_cook
		elif bot_state == Cook.burn:
			if meat == Meat.beef:
				patty_bot.texture = spr_b_b_burn
			elif meat == Meat.egg:
				patty_bot.texture = spr_e_cook
	else:
		if top_state == Cook.raw:
			patty_top.texture = spr_b_b_raw
		elif top_state == Cook.rare:
			patty_top.texture = spr_b_b_rare
		elif top_state == Cook.cook:
			patty_top.texture = spr_b_b_cook
		elif top_state == Cook.burn:
			patty_top.texture = spr_b_b_burn
		
		if bot_state == Cook.raw:
			patty_bot.texture = spr_b_t_raw
		elif bot_state == Cook.rare:
			patty_bot.texture = spr_b_t_rare
		elif bot_state == Cook.cook:
			patty_bot.texture = spr_b_t_cook
		elif bot_state == Cook.burn:
			patty_bot.texture = spr_b_t_burn

func oil():
	oiled = true
	$Oilfx.visible = true
	cook_speed = 1.0/(60.0 * 7.5)
	
