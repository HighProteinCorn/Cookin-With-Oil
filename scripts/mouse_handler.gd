extends Node2D

var holding = false
var magnets = []
var unmagnets = []
var patties = []
var closest_distance = 10000
var closest_patty = null
var closest_magnet = null
var current = null
var drop = false
var mousepos = Vector2(0, 0)
var prepped = Array()

@onready var cam = %Camera

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if patties != []:
		grab_patty()
	if magnets != []:
		magnetize()
	if unmagnets != []:
		unmagnetize()
	if drop:
		release()
	pass

func _input(event):
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if !event.pressed:
			drop = true
			pass

func grab_patty():
	for patty in patties:
		var dist = mousepos.distance_to(patty.position)
		if dist < closest_distance:
			closest_distance = dist
			closest_patty = patty
	if closest_patty != null:
		closest_patty.grab()
	closest_patty = null
	closest_distance = 10000
	patties = []

func magnetize():
	for magnet in magnets:
		var dist = mousepos.distance_to(magnet.position)
		if dist < closest_distance:
			closest_distance = dist
			closest_magnet = magnet
	if closest_magnet != null:
		closest_magnet.suck()
	closest_magnet = null
	closest_distance = 10000
	magnets = []

func unmagnetize():
	for unmagnet in unmagnets:
		if current == unmagnet.current:
			unmagnet.unsuck()
	unmagnets = []

func release():
	current = null
	drop = false
