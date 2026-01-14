extends Node2D
@onready var lasers = $Lasers
@onready var player = $player
@onready var asteroids = $Asteroids
@onready var hud = $UI/HUD
@onready var game_over_screen = $UI/GameOverScreen
@onready var spawnpoint = $PlayerSpawnPos
var asteroid_scene = preload("res://asteroid.tscn")

var score := 0:
	set(value):
		score = value
		hud.score = score
		
var lives = 3:
	set(value):
		lives = value
		hud.init_lives(lives)
func _ready():
	game_over_screen.visible = false
	score = 0
	lives = 3
	player.connect("laser_shot", _on_player_laser_shot)
	player.connect("died", _on_player_died)
	for asteroid in asteroids.get_children():
		asteroid.connect("exploded", _on_asteroid_exploded)
func _process(delta):
	if Input.is_action_just_pressed("reset"):
		get_tree().reload_current_scene()
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _on_player_laser_shot(laser):
	lasers.add_child(laser)
func _on_asteroid_exploded(pos, size, points):
	score += points
	for i in range(2):
		match size:
			Asteroid.AsteroidSize.LARGE:
				spawn_asteroid(pos, Asteroid.AsteroidSize.MEDIUM)
			Asteroid.AsteroidSize.MEDIUM:
				spawn_asteroid(pos, Asteroid.AsteroidSize.SMALL)
			Asteroid.AsteroidSize.SMALL:
				pass

			
	
func spawn_asteroid(pos, size):
	var a = asteroid_scene.instantiate()
	a.global_position = pos
	a.size = size
	a.connect("exploded", _on_asteroid_exploded)
	asteroids.call_deferred("add_child", a)

func _on_player_died():
	lives -= 1
	print(lives)
	if lives <= 0:
		game_over_screen.visible = true
	else:
		player.respawn(spawnpoint.global_position)
