extends Node2D

@export var tilemap: TileMapLayer
@export var exit_scene: PackedScene
@export var entrance_scene: PackedScene
@export var trap_scene: PackedScene
@export var monster_scene: PackedScene

const SOURCE_ID = 1
const WALL_COORDS = Vector2i(0, 0)
const FLOOR_COORDS = Vector2i(1, 0)

var room_index := 0

var room_size: int = 7
var monster_count: int = 1
var trap_count: int = 2
@export var line: Line2D
var start_pos := Vector2i(-ceili(room_size / 2.0), -ceili(room_size / 2.0))

enum tiles {SAFE, FLOOR, WALL, TRAP, MONSTER, EXIT, ENTRANCE}
var room: Array[Array]

var player: CharacterBody2D

func _ready() -> void:
	tilemap.add_to_group("wall")
	var room_pixel_height: float = (room_size- 1) * 64
	position = Vector2(0, -room_index * room_pixel_height)
	var mid = room_size / 2
	var highest_point = 1
	var lowest_point = room_size - 2
	
	room = []
	for row in room_size:
		room.append([])
	
	# ADDS WALLS, FLOOR, EXITS AND ENTRANCE TO ARRAY
	for row in room_size:
		if row == 0 or row == room_size - 1:
			for column in room_size:
				if column == mid:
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
	
	# ADDS SAFE PATH TO GUARANTEE SAFE PATH
	room[highest_point][mid] = tiles.SAFE
	room[lowest_point][mid] = tiles.SAFE
	
	var current = Vector2i(mid, lowest_point)
	
	while current.y > highest_point:
		if randf() < 0.7:
			if randf() < 0.5:
				current.x += 1
			else:
				current.x -= 1
			current.x = clamp(current.x, 1, room_size - 2)
		else:
			current.y -= 1
		room[current.y][current.x] = tiles.SAFE
	
	while current.x != mid:
		if current.x < mid:
			current.x += 1
		else:
			current.x -= 1
		room[current.y][current.x] = tiles.SAFE
	
	# GETS ALL FLOOR TILES TO GIVE AN EQUAL RANDOM CHANCE OF SPAWNING STUFF
	var empty_tiles = []
	for y in room_size:
		for x in room_size:
			if room[y][x] == tiles.FLOOR:
				empty_tiles.append(Vector2i(x, y))
	
	# ADDS RANDOM WALLS, TRAPS AND MONSTERS AND STUFF
	empty_tiles.shuffle()
	for i in range(randi_range(int(empty_tiles.size() * 0.15), int(empty_tiles.size() * 0.3))):
		var spot = empty_tiles[i]
		room[spot.y][spot.x] = tiles.WALL
		empty_tiles.erase(empty_tiles[i])
	for i in range(trap_count):
		var spot = empty_tiles[i]
		room[spot.y][spot.x] = tiles.TRAP
		empty_tiles.erase(empty_tiles[i])
	for i in range(monster_count):
		var spot = empty_tiles[i]
		room[spot.y][spot.x] = tiles.MONSTER
		empty_tiles.erase(empty_tiles[i])
	
	print(room)
	# GENERATES ROOM FROM ARRAY
	for y in range(room_size):
		for x in range(room[y].size()):
			if room[y][x] == tiles.WALL:
				tilemap.set_cell(start_pos + Vector2i(x, y), SOURCE_ID, WALL_COORDS)
			elif room[y][x] == tiles.FLOOR:
				pass
			elif room[y][x] == tiles.EXIT:
				var exit_pos = start_pos + Vector2i(mid, 0)
				var exit = exit_scene.instantiate()
				exit.position = to_local(tilemap.to_global(tilemap.map_to_local(exit_pos)))
				exit.body_exited.connect(get_parent().generate.unbind(1).call_deferred)
				exit.body_exited.connect(queue_free.unbind(1).call_deferred)
				add_child.call_deferred(exit)
			elif room[y][x] == tiles.ENTRANCE:
				var entrance_pos = start_pos + Vector2i(mid, room_size - 1)
				var entrance = entrance_scene.instantiate()
				entrance.position = to_local(tilemap.to_global(tilemap.map_to_local(entrance_pos)))
				add_child.call_deferred(entrance)
			elif room[y][x] == tiles.TRAP:
				tilemap.set_cell(start_pos + Vector2i(x, y), SOURCE_ID, FLOOR_COORDS)
				var trap = trap_scene.instantiate()
				trap.position = to_local(tilemap.to_global(tilemap.map_to_local(start_pos + Vector2i(x, y))))
				add_child.call_deferred(trap)
	for y in range(room_size):
		for x in range(room[y].size()):
			if room[y][x] == tiles.MONSTER:
				var monster = monster_scene.instantiate()
				monster.position = to_local(tilemap.to_global(tilemap.map_to_local(start_pos + Vector2i(x, y))))
				monster.tilemap = tilemap
				monster.player = player
				monster.room_index = room_index
				monster.room_size = room_size
				monster.visual_path = line
				add_child.call_deferred(monster)
	
