extends Node2D

@onready var kitchen = load("res://scenes/kitchen.tscn")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$TimeText.text = "Time Elapsed: " + str(EndscreenData.time_elapsed)
	$ScoreText.text = "Score: " + str(EndscreenData.avg_score).pad_decimals(2)
	if !EndscreenData.gremlin_death:
		$ReasonText.text = "You let too many orders pile up and got overwhelmed!
		Work faster!" 
	$RetryButton.pressed.connect(start)
	$QuitButton.pressed.connect(quit)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start():
	EndscreenData.reset()
	get_tree().root.add_child(kitchen.instantiate())
	get_node("/root/GameOver").queue_free()

func quit():
	get_tree().quit()
