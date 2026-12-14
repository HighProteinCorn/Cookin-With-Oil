extends Node2D

@onready var cam = %Camera
@onready var hand = %MouseHandler

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for child in get_children():
		if child.is_in_group("BurgerMagnet"):
			child.cam = cam
			child.hand = hand
			child.get_child(0).visible = false
			


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func heat():
	if grill_used():
		if cam.lose_oil():
			for child in get_children():
				if child.is_in_group("BurgerMagnet"):
					child.heat_patty()

func grill_used() -> bool:
	for child in get_children():
		if child.is_in_group("BurgerMagnet"):
			if child.current != null:
				return true
	return false
