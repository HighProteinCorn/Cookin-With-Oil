extends Node

var time_elapsed = 0
var burgers_served = 0
var avg_score = 0.0
var gremlin_death = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func reset():
	time_elapsed = 0
	burgers_served = 0
	avg_score = 0.0
	gremlin_death = false
