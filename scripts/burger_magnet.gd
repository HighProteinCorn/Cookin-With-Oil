extends Node2D

enum Use{
	blank,
	grill,
	trash,
	prep
}


@onready var area = $Area2D
@onready var cam = %Camera
@onready var hand = %MouseHandler

var current = null

@export var magnet_use: Use = Use.blank

@onready var snd_sizzle = $sizzle

# Called when the node enters the scene tree for the first time.
func _ready():
	area.input_pickable = true
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	match magnet_use:
		Use.blank:
			pass
		Use.grill:
			cook()
		Use.trash:
			trash()
		Use.prep:
			prep()
	pass

func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if !event.pressed && current == null:
			hand.magnets.append(self)

func _input(event):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			hand.unmagnets.append(self)
		pass

func suck():
	if hand.current != null:
		current = hand.current
		current.target = position + get_parent().position
		if magnet_use == Use.grill:
			snd_sizzle.play()

func unsuck():
	if magnet_use == Use.grill:
		if current != null:
			snd_sizzle.stop()
			if current.is_in_group("PattyGen"):
				if current.meat != current.Meat.egg:
					current.flip()
	current = null

func cook():
	if current != null:
		if current.is_in_group("PattyGen"):
			
			current.cook()

func trash():
	if current != null:
		current.trash()
		unsuck()
	
func prep():
	if current != null:
		hand.prepped.append(current)
		trash()
	
func heat_patty():
	if current != null:
		if current.is_in_group("PattyGen"):
			current.oil()
		
