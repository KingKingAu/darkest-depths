extends Node2D

@export var tilemap: TileMapLayer
@export var exit_scene: PackedScene
@export var entrance_scene: PackedScene

const SOURCE_ID = 1
const WALL_COORDS = Vector2i(0, 0)

var room_index := 0

var room_size: int = 7
var monster_count: int
var trap_count: int

var start_pos := Vector2i(-4, -4)

enum tiles {FLOOR, WALL, TRAP, MONSTER, EXIT, ENTRANCE}
var room: Array[Array]

func _ready() -> void:
	
	var room_pixel_height: float = (room_size- 1) * 64
	position = Vector2(0, -room_index * room_pixel_height)
	
	room = []
	for row in room_size:
		room.append([])
	for row in room_size:
		if row == 0 or row == room_size - 1:
			for column in room_size:
				if column == room_size / 2:
					if row == 0:
						room[row].append(tiles.EXIT)
					else:
						room[row].append(tiles.ENTRANCE)
				else:
					room[row].append(tiles.WALL)
		else:
			for column in room_size:
				if column == 0 or column == room_size - 1:
					room[row].append(tiles.WALL)
				else:
					room[row].append(tiles.FLOOR)
	
	for i in range(room_size):
		tilemap.set_cell(start_pos + Vector2i(i, 0), SOURCE_ID, WALL_COORDS)
		tilemap.set_cell(start_pos + Vector2i(i, room_size - 1), SOURCE_ID, WALL_COORDS)
		
		tilemap.set_cell(start_pos + Vector2i(0, i), SOURCE_ID, WALL_COORDS)
		tilemap.set_cell(start_pos + Vector2i(room_size - 1, i), SOURCE_ID, WALL_COORDS)
	
	print(room)
	
	var mid = room_size / 2
	var exit_pos = start_pos + Vector2i(mid, 0)
	var entrance_pos = start_pos + Vector2i(mid, room_size - 1)
	tilemap.erase_cell(exit_pos)
	tilemap.erase_cell(entrance_pos)
	
	var exit = exit_scene.instantiate()
	exit.position = to_local(tilemap.to_global(tilemap.map_to_local(exit_pos)))
	add_child(exit)
	exit.body_exited.connect(queue_free.unbind(1))
	
	var entrance = entrance_scene.instantiate()
	entrance.position = to_local(tilemap.to_global(tilemap.map_to_local(entrance_pos)))
	add_child(entrance)
