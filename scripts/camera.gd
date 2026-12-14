extends Camera2D

enum Zone{
	order,
	cook,
	prep,
	fight
}

@onready var order = get_child(0)
@onready var cook = get_child(1)
@onready var prep = get_child(2)
@onready var fight = get_child(3)

var order_pos = Vector2(-1152, -223 - 324)
var cook_pos = Vector2(0, 0)
var prep_pos = Vector2(1152, -223)
var fight_pos = Vector2(1152, -223 - 648 * 2)

var cam_zone = Zone.cook
var target = Vector2(position)
@onready var oils = find_child("Oils")
@onready var oil = load("res://scenes/oil.tscn")

var time = 0
@onready var time_display = $Time
@onready var stopwatch_timer = $Stopwatch

var patties_served = 0
var total_score = 0.0

signal difficulty_up

@onready var game_over = load("res://scenes/game_over.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	order.pressed.connect(move_order)
	cook.pressed.connect(move_cook)
	prep.pressed.connect(move_prep)
	fight.pressed.connect(move_fight)
	increment_time()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if position != target:
		follow_target()

func follow_target():
	position += position.direction_to(target) * position.distance_to(target) * 0.2
	if position.distance_to(target) < 2:
		position = target

func move_order():
	target = order_pos
	cam_zone = Zone.order

func move_cook():
	target = cook_pos
	cam_zone = Zone.cook

func move_prep():
	target = prep_pos
	cam_zone = Zone.prep

func move_fight():
	target = fight_pos
	cam_zone = Zone.fight

func lose_oil() -> bool:
	if oils.get_child_count() == 0:
		return false
	oils.get_child(0).queue_free()
	return true

func gain_oil():
	oils.add_child(oil.instantiate())

func increment_time():
	stopwatch_timer.start()
	await stopwatch_timer.timeout
	time += 1
	time_display.text = str(time)
	increment_time()
	if time % 30 == 0:
		difficulty_up.emit()
		print("difficulty upped")
	
func set_endscreen():
	EndscreenData.time_elapsed = time
	EndscreenData.burgers_served = patties_served
	if patties_served != 0:
		EndscreenData.avg_score = total_score / patties_served
	
func lose():
	set_endscreen()
	get_tree().root.add_child(game_over.instantiate())
	get_node("/root/Kitchen").queue_free()
