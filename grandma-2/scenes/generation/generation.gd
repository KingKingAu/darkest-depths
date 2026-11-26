extends Node2D

@export var main: Node2D

@export_category("Scenes")
@export var room: PackedScene
@export var exit: PackedScene
@export var trap: PackedScene
@export var monster: PackedScene

@export_category("Nodes")
@export var rooms: Node2D
@export var entities: Node2D

const ROOM_SIZE = 7

enum tiles {
	WALL,
	FLOOR,
	TRAP,
	MONSTER
}

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate()

func generate():
	var r = room.instantiate()
	
	r.room_size = ROOM_SIZE
	rooms.add_child(r)
