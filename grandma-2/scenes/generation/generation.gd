extends Node2D

@export var ROOM_SIZE = 7 ## MUST BE ODD NUMBER MINIMUM 7

@export var main: Node2D
@export var player: CharacterBody2D

@export_category("PackedScenes")
@export var room: PackedScene
@export var exit: PackedScene
@export var trap: PackedScene
@export var monster: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(2):
		generate()

func generate():
	var r = room.instantiate()
	
	r.room_size = ROOM_SIZE
	r.room_index = main.room_index
	r.player = player
	
	if main.room_index < 2:
		r.monster_count = 1
		r.trap_count = 1
	elif main.room_index < 4:
		r.monster_count = 1
		r.trap_count = 2
	elif main.room_index < 7:
		r.monster_count = 2
		r.trap_count = 2
	elif main.room_index < 11:
		r.monster_count = 2
		r.trap_count = 3
	elif main.room_index < 15:
		r.monster_count = 3
		r.trap_count = 3
	else:
		r.monster_count = 4
		r.trap_count = 4
	
	add_child(r)
	
	main.room_index += 1
