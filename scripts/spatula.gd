extends Node2D

@onready var cam = %Camera
@onready var hand = %MouseHandler
@onready var sprite = $Arm

var mousepos = position
var target = position



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	mousepos = get_viewport().get_mouse_position() - Vector2(get_viewport().get_visible_rect().size.x, get_viewport().get_visible_rect().size.y) / 2 + cam.position
	if cam.cam_zone == cam.Zone.fight:
		target = mousepos
	else:
		target = Vector2(1152, 300)
	follow_target()

func follow_target():
	position += position.direction_to(target) * position.distance_to(target) * 0.2

func _input(event):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			sprite.rotation = PI/8
		else:
			sprite.rotation = 0


func _on_area_2d_area_entered(area: Area2D) -> void:
	if area.is_in_group("GremlinSwipe"):
		if !cam.lose_oil():
			EndscreenData.gremlin_death = true
			cam.lose()
	pass # Replace with function body.
