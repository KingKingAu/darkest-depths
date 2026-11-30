extends CharacterBody2D

signal player_moved

@export var sound: AudioStreamPlayer2D

@export_category("Nodes")
@export var main: Node2D
@export var generator: Node2D

@export_category("RayCasts")
@export var ray_left: RayCast2D
@export var up_wall: RayCast2D
@export var up_monster: RayCast2D
@export var up_trap: RayCast2D
@export var ray_right: RayCast2D

var max_health := 3
var health = max_health

var surroundings := [null, null, null]

var listening: bool

func _ready() -> void:
	health = max_health
	# idk why doing this makes the player position able to relative to room size???
	# for some reason it works so i'm leaving it like this
	position.x = (9 - generator.ROOM_SIZE) / 2 * -64 + 64
	position.y = generator.ROOM_SIZE / 2 * 64 + (9 - generator.ROOM_SIZE) / 2 * -64 + 64

func _process(delta: float) -> void:
	var did_something := false
	if Input.is_action_just_pressed("right"):
		rotation_degrees += 90
		did_something = true
	elif Input.is_action_just_pressed("left"):
		rotation_degrees -= 90
		did_something = true
	elif Input.is_action_just_pressed("up"):
		if !up_wall.is_colliding():
			if up_monster.is_colliding():
				take_damage(1, 1)
			else:
				position += transform.y * -64
				player_moved.emit()
				sound.pitch_scale = randf_range(0.8, 1.2)
				sound.play()
			did_something = true
		else:
			$hit_wall.pitch_scale = randf_range(0.4, 0.6)
			$hit_wall.play()
				
	surroundings[0] = ray_left.get_collider()
	if up_monster.is_colliding():
		surroundings[1] = up_monster.get_collider()
	elif up_trap.is_colliding():
		surroundings[1] = up_trap.get_collider()
	elif up_wall.is_colliding():
		surroundings[1] = up_wall.get_collider()
	else:
		surroundings[1] = null
	surroundings[2] = ray_right.get_collider()
	
	if Input.is_action_just_pressed("listen") or did_something and !listening:
		listen()

func take_damage(type, value): ##type 0 = trap, 1 = monster
	health -= value
	
	if health <= 0:
		main.finish()

func listen():
	listening = true
	for s in surroundings:
		await get_tree().create_timer(0.1).timeout
		if s:
			if s is Area2D or s is CharacterBody2D and s is not TileMapLayer:
				s.sfx()
			elif s is TileMapLayer:
				$hit_wall.pitch_scale = randf_range(0.4, 0.6)
				$hit_wall.play()
		await get_tree().create_timer(0.5).timeout
	listening = false
