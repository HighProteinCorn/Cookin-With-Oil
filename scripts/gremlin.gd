extends Node2D

enum State{
	start,
	ready,
	front,
	back,
	walk,
	swipe,
	dead,
	jump
}

@export var fakepos = Vector3(0, 0, 1)

@onready var spr_idle = load("res://sprites/gremlin_idle.png")
@onready var spr_run = load("res://sprites/gremlin_run.png")
@onready var spr_run_flip = load("res://sprites/gremlin_run_flip.png")
@onready var spr_windup = load("res://sprites/gremlin_windup.png")
@onready var spr_swipe = load("res://sprites/gremlin_swipe.png")
@onready var spr_jump = load("res://sprites/gremlin_jump.png")
@onready var spr_dead = load("res://sprites/gremlin_hurt.png")

@onready var sprite = $GremlinSprite
@onready var fx = $SwipeFx
@onready var swipe_area = $Swipe

@export var approach_timer: Timer
@export var firstjump_timer: Timer
@export var attack_timer: Timer
@export var jump_timer: Timer

var gremlin_state = State.start
var standing = true

@onready var cam

var health = 100
var gravity = 0.1
var velocityY = 0

@onready var snd_giggle = $giggle
@onready var snd_yah = $yah
@onready var snd_aueugh = $aueugh
@onready var snd_hit = $hit

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	start()
	#approach()
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if cam == null:
		cam = get_parent().cam
	run_gravity()
	realpos()
	
	match gremlin_state:
		State.start:
			start_state()
		State.front:
			front_state()
		State.back:
			back_state()
		State.swipe:
			swipe_state()
		State.ready:
			ready_state()
		
	
	pass

func realpos():
	position = Vector2(fakepos.x * fakepos.z, fakepos.y * fakepos.z)
	scale = Vector2(fakepos.z, fakepos.z)

func approach():
	run_anim()
	while fakepos.z < 1.75:
		fakepos.z += 0.0075
		await get_tree().create_timer(1.0/60.0).timeout
	if dead():
		return
	gremlin_state = State.front
	z_index = 3

func run_anim():
	sprite.texture = spr_run
	await get_tree().create_timer(25.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_run_flip
	await get_tree().create_timer(25.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_run
	await get_tree().create_timer(25.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_run_flip
	await get_tree().create_timer(25.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_idle

func swipe():
	gremlin_state = State.swipe
	sprite.texture = spr_windup
	await get_tree().create_timer(75.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_swipe
	swipe_area.position.x = 0
	#fx.visible = true
	snd_yah.play()
	await get_tree().create_timer(15.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_idle
	#fx.visible = false
	swipe_area.position.x = 10000
	await get_tree().create_timer(30.0/60.0).timeout
	if dead():
		return
	if cam.cam_zone == cam.Zone.fight:
		retreat()
	else:
		gremlin_state = State.front

func retreat():
	velocityY = -5.0
	gremlin_state = State.back
	sprite.texture = spr_jump
	while fakepos.z > 1:
		fakepos.z -= 0.0075
		await get_tree().create_timer(1.0/60.0).timeout
	if dead():
		return
	sprite.texture = spr_idle
	z_index = 1
	
	await get_tree().create_timer(30.0/60.0).timeout
	#if cam.cam_zone == cam.Zone.fight:
	approach()

func run_gravity():
	fakepos.y += velocityY
	if standing && fakepos.y > 50:
		fakepos.y = 50
	if fakepos.y < 50:
		velocityY += gravity

func start():
	z_index = 1
	fakepos.y = -300
	gremlin_state = State.start
	await get_tree().create_timer(2.5).timeout
	snd_giggle.play()
	approach_timer.start()
	await approach_timer.timeout
	approach()
	firstjump_timer.start()
	await firstjump_timer.timeout
	gremlin_state = State.ready

func start_state():
	if !firstjump_timer.is_stopped():
		firstjump_timer.stop()
	if cam.cam_zone == cam.Zone.fight && !approach_timer.is_stopped():
		approach_timer.stop()
		approach()
	pass

func front_state():
	if cam.cam_zone != cam.Zone.fight && jump_timer.is_stopped():
		jump_timer.start()
		await jump_timer.timeout
		if cam.cam_zone != cam.Zone.fight:
			gremlin_state = State.ready
	if cam.cam_zone == cam.Zone.fight && attack_timer.is_stopped():
		attack_timer.start()
		await attack_timer.timeout
		if cam.cam_zone == cam.Zone.fight && gremlin_state == State.front:
			swipe()
		if dead():
			return
	elif cam.cam_zone != cam.Zone.fight:
		attack_timer.stop()

func back_state():
	pass

func swipe_state():
	pass

func ready_state():
	if cam.cam_zone == cam.Zone.prep || cam.cam_zone == cam.Zone.fight:
		jump()

func _on_hitbox_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton && event.button_index == MOUSE_BUTTON_LEFT:
		if !event.pressed && !dead():
			take_dmg()

func take_dmg():
	snd_hit.play()
	var damage = 10
	match gremlin_state:
		State.back:
			damage = 5
		State.swipe:
			damage = 7
		State.ready:
			damage = 15
	health -= damage
	if health <= 0:
		die()
	sprite.modulate = Color(1, 0.2, 0.2, 1)
	await get_tree().create_timer(0.2).timeout
	sprite.modulate = Color(1, 1, 1, 1)

func die():
	sprite.texture = spr_dead
	standing = false
	velocityY = -20.0
	gravity = 1
	gremlin_state = State.dead
	snd_aueugh.play()
	await get_tree().create_timer(2.0).timeout
	queue_free()

func dead() -> bool:
	if gremlin_state == State.dead:
		return true
	return false

func jump():
	sprite.texture = spr_jump
	standing = false
	velocityY = -20.0
	gravity = 1.5
	gremlin_state = State.jump
	await get_tree().create_timer(1.0).timeout
	$JumpArea.position.x = 0
	await get_tree().create_timer(3.0).timeout
	queue_free()
