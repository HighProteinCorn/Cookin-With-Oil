extends Node2D

@onready var cam = %Camera
@onready var hand = %MouseHandler

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child is Sprite2D: 
			pass
		else:
			child.cam = cam
			child.hand = hand
			child.get_child(0).visible = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
