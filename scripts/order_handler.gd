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

var orders = [null, null, null, null, null, null, null, null]
var papers = [null, null, null, null, null, null, null, null]
var order_count = 8

var current = null
var current_order = 1

@onready var prefab_burger = load("res://scenes/burger.tscn")
@onready var prefab_topping = load ("res://scenes/topping.tscn")
@onready var prefab_paper = load("res://scenes/order_paper.tscn")

var random = RandomNumberGenerator.new()

@onready var cam = %Camera
@onready var order_timer = $NewOrderTimer
@onready var time = 60

@onready var snd_chime = $chime

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	new_bun()
	new_order()
	new_order()
	order_timer.start(time)
	cam.difficulty_up.connect(difficulty_up)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func new_order():
	var order_burger = prefab_burger.instantiate()
	var patty_count = random.randi() % 2 + 1
	var cheese_count = random.randi() % 3
	var veggie_count = random.randi() % 4 + 1
	
	for i in patty_count:
		order_burger.toppings.append(new_topping(Topping.beef))
	for i in cheese_count:
		order_burger.toppings.append(new_topping(Topping.cheese))
	for i in veggie_count:
		order_burger.toppings.append(new_veggie())
	order_burger.toppings.append(new_topping(Topping.topbun))
	if !add_order(order_burger):
		cam.lose()
	

func new_topping(topping_type) -> Node2D:
	var topping = prefab_topping.instantiate()
	topping.topping = topping_type
	return topping

func new_veggie() -> Node2D:
	var topping_num = random.randi() % 3
	var topping_type
	match topping_num:
		0:
			topping_type = Topping.lettuce
		1: 
			topping_type = Topping.onion
		2:
			topping_type = Topping.tomato
	var topping = new_topping(topping_type)
	return topping

func check_orders():
	for i in orders:
		if i != null:
			for j in i.toppings:
				print(j.topping)

func add_order(order_burger) -> bool:
	var increment = 0
	for i in orders:
		if i == null:
			orders[increment] = order_burger
			order_burger.timer = get_tree().create_timer(210.0)
			var new_paper = prefab_paper.instantiate()
			add_child(new_paper)
			new_paper.text.text = str(increment + 1)
			new_paper.display_order(order_burger)
			new_paper.position = Vector2(increment * 135 - 490, 0)
			papers[increment] = new_paper
			snd_chime.play()
			return true
		increment += 1
	return false

func new_bun():
	current = prefab_burger.instantiate()
	add_child(current)
	current.position = Vector2(3774, 464)
	while current.position.x > 2274:
		current.position.x -= 20
		await get_tree().create_timer(1.0/60.0).timeout

func remove_order(i):
	orders[i].clear_toppings()
	orders[i].free()
	orders[i] = null
	papers[i].free()
	papers[i] = null

func grade_burger(burger, order) -> float:
	var score = 0.0
	var score_amount = 15.0
	var score_cooked = 20.0
	var score_placement = 20.0
	var score_order = 20.0
	var score_time = 25.0
	
	var difference_topping = order.toppings.size() - burger.toppings.size()
	if difference_topping < 0:
		difference_topping *= -1
	score_amount -= 5.0 * difference_topping
	if score_amount < 0.0:
		score_amount = 0.0
	
	var patties = []
	var cooked_halves = 0.0
	for patty in burger.toppings:
		if patty.topping == Topping.beef:
			patties.append(patty)
	for patty in patties:
		if patty.top_state == patty.Cook.cook:
			cooked_halves += 1.0
		if patty.bot_state == patty.Cook.cook:
			cooked_halves += 1.0
	if patties.size() == 0:
		score_cooked = 0.0
	else:
		score_cooked *= cooked_halves / (patties.size() * 2)
	
	
	var pos_count = 0
	var pos_total = 0.0
	for topping in burger.toppings:
		var difference_position = 0 - topping.position.x
		if difference_position < 0:
			difference_topping *= -1
		difference_position -= 5.0
		if difference_position < 0:
			difference_position = 0
		var position_score = 1.0 - (difference_position / 75)
		if position_score < 0.0:
			position_score = 0.0
		pos_count += 1
		pos_total += position_score
	var pos_avg = pos_total / pos_count
	if pos_count == 0:
		pos_avg = 0
	score_placement *= pos_avg
	
	var order_wrong = false
	if difference_topping != 0:
		order_wrong = true
	else:
		var increment = 0
		for topping in burger.toppings:
			if topping.topping != order.toppings[increment].topping:
				order_wrong = true
				break
			increment += 1
	if order_wrong:
		score_order = 0.0
	
	var timer_score = (order.timer.time_left) / 120.0
	if timer_score > 1.0:
		timer_score = 1.0
	score_time *= timer_score
	
	score = score_amount + score_cooked + score_placement + score_order + score_time
	
	return score

func send_burger():
	if orders[current.target] != null:
		while current.position.x < 3774:
			current.position.x += 20
			await get_tree().create_timer(1.0/60.0).timeout
		cam.patties_served += 1
		cam.total_score += grade_burger(current, orders[current.target])
		remove_order(current.target)
		for topping in current.toppings:
			topping.queue_free()
		current.queue_free()
		new_bun()
		if orders == [null, null, null, null, null, null, null, null]:
			order_timer.start(5)

func difficulty_up():
	print("order difficulty up!")
	if time > 10:
		time -= 5
	pass

func _on_new_order_timer_timeout() -> void:
	new_order()
	order_timer.start(time)
