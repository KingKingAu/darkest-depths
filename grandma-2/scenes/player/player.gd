extends CharacterBody2D

@export_category("Nodes")
@export var generator: Node2D

@export_category("RayCasts")
@export var ray_left: RayCast2D
@export var ray_up_body: RayCast2D
@export var ray_up_area: RayCast2D
@export var ray_right: RayCast2D

var max_health := 3
var health = max_health

func _ready() -> void:
	health = max_health
	# idk why doing this makes the player position able to relative to room size???
	# for some reason it works so i'm leaving it like this
	position.x = (9 - generator.ROOM_SIZE) / 2 * -64 + 64
	position.y = generator.ROOM_SIZE / 2 * 64 + (9 - generator.ROOM_SIZE) / 2 * -64 + 64

func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("right"):
		rotation_degrees += 90
	elif Input.is_action_just_pressed("left"):
		rotation_degrees -= 90
	elif Input.is_action_just_pressed("up"):
		if !ray_up_body.is_colliding():
			position += transform.y * -64
	
	move_and_slide()
