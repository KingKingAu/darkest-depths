extends CharacterBody2D

@export var ray_left: RayCast2D
@export var ray_up: RayCast2D
@export var ray_right: RayCast2D


func _physics_process(delta: float) -> void:
	
	if Input.is_action_just_pressed("right"):
		rotation_degrees += 90
	elif Input.is_action_just_pressed("left"):
		rotation_degrees -= 90
	elif Input.is_action_just_pressed("up"):
		if !ray_up.is_colliding():
			position += transform.y * -64
	
	move_and_slide()
