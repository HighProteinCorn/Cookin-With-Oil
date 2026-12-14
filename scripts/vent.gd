extends Node2D

@onready var cam = %Camera
@onready var gremlin = load("res://scenes/gremlin.tscn")
@onready var gremlin_timer = $GremlinTimer

var min_time = 40.0
var gremlin_hp = 100

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cam.difficulty_up.connect(difficulty_up)
	gremlin_timer.start(randi() % 20 + min_time)
	await gremlin_timer.timeout
	spawn_gremlin()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func spawn_gremlin():
	var new_gremlin = gremlin.instantiate()
	add_child(new_gremlin)
	new_gremlin.health = gremlin_hp
	new_gremlin.fakepos.x = randi() % 300 - 150
	gremlin_timer.start(randi() % 15 + min_time)
	await gremlin_timer.timeout
	spawn_gremlin()
	
func difficulty_up():
	print("vent difficulty up!")
	if min_time > 5:
		min_time *= 0.875
	gremlin_hp += 10
