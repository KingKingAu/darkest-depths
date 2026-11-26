extends Node2D

@export var tilemap: TileMapLayer
@export var exit_scene: PackedScene

const SOURCE_ID = 1
const WALL_COORDS = Vector2i(0, 0)

var room_size: int = 7
var monster_count: int
var trap_count: int

var start_pos := Vector2i(-4, -4)

func _ready() -> void:
	for i in range(room_size):
		tilemap.set_cell(start_pos + Vector2i(i, 0), SOURCE_ID, WALL_COORDS)
		tilemap.set_cell(start_pos + Vector2i(i, room_size - 1), SOURCE_ID, WALL_COORDS)
		
		tilemap.set_cell(start_pos + Vector2i(0, i), SOURCE_ID, WALL_COORDS)
		tilemap.set_cell(start_pos + Vector2i(room_size - 1, i), SOURCE_ID, WALL_COORDS)

	var mid = room_size / 2
	var exit_pos = start_pos + Vector2i(mid, 0)
	tilemap.erase_cell(exit_pos)
	tilemap.erase_cell(start_pos + Vector2i(mid, room_size - 1))
	
	var exit = exit_scene.instantiate()
	exit.position = to_local(tilemap.to_global(tilemap.map_to_local(exit_pos)))
	add_child(exit)
	
	exit.body_exited.connect(queue_free.unbind(1))
