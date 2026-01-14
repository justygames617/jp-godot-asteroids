class_name Player extends CharacterBody2D

signal laser_shot(laser)
signal died
@export var accel := 10.0
@export var max_speed := 350.0
@export var rotation_speed := 250.0
@onready var collision = $CollisionShape2D
@onready var muzzle  = $Muzzle
@onready var sprite = $Sprite2D
var laser_scene = preload("res://laser.tscn")
var shoot_cd = false
var firerate = 0.15
var alive = true
func _process(delta):
	if !alive:
		return

	if Input.is_action_pressed("shoot"):
		if !shoot_cd:
			shoot_cd = true
			shoot_laser()
			await get_tree().create_timer(firerate).timeout
			shoot_cd = false
func _physics_process(delta):
	if !alive:
		return

	var input_vector  := Vector2(0, Input.get_axis("move_forward", "move_backwards"))
	velocity += input_vector.rotated(rotation) * accel
	velocity = velocity.limit_length(max_speed)
	if Input.is_action_pressed("rotate_right"):
		rotate(deg_to_rad(rotation_speed*delta))
	if Input.is_action_pressed("rotate_left"):
		rotate(deg_to_rad(-rotation_speed*delta))
	if input_vector.y == 0:
		velocity = velocity.move_toward(Vector2.ZERO, 3)
	
	move_and_slide()
	
	var screen_size = get_viewport_rect().size
	if global_position.y < 0:
		global_position.y = screen_size.y
	elif global_position.y > screen_size.y:
		global_position.y = 0
	if global_position.x < 0:
		global_position.x = screen_size.x
	elif global_position.x > screen_size.x:
		global_position.x = 0
		
func shoot_laser():
	var l = laser_scene.instantiate()
	l.global_position = muzzle.global_position
	l.rotation = rotation
	emit_signal("laser_shot", l)
	
func die():
	if alive:
		alive = false
		emit_signal("died")
		sprite.visible = false
		collision.disabled = true


func respawn(pos):
	if !alive:
		alive = true
		global_position = pos
		velocity = Vector2.ZERO
		visible = true
		sprite.visible = true
		# I-frames
		collision.disabled = true
		await get_tree().create_timer(1.0).timeout
		collision.disabled = false

	
