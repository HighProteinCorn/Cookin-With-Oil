extends Node2D



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$StartButton.pressed.connect(start)
	$QuitButton.pressed.connect(quit)
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func start():
	EndscreenData.reset()
	get_tree().change_scene_to_file("res://scenes/kitchen.tscn")

func quit():
	get_tree().quit()
