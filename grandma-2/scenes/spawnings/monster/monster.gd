extends CharacterBody2D

@export var sound: AudioStreamPlayer2D

const TILE_SIZE := 64
const TURNS_TO_MOVE := 2

@export var tilemap: TileMapLayer
@export var player: CharacterBody2D
@export var visual_path: Line2D

var path_grid: AStarGrid2D = AStarGrid2D.new()
var turn_count := 1

var room_index: int
var room_size: int

func _ready() -> void:
	var start_pos = Vector2i(-ceili(room_size / 2.0), -ceili(room_size / 2.0))
	path_grid.region = Rect2i(start_pos, Vector2i(room_size, room_size))
	path_grid.cell_size = Vector2(TILE_SIZE, TILE_SIZE)
	path_grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	path_grid.update()
	
	for cell in tilemap.get_used_cells():
		path_grid.set_point_solid(cell, true)
	
	player.player_moved.connect(_move_ai)
	
	_move_ai()

func _move_ai() -> void:
	var start_cell = tilemap.local_to_map(tilemap.to_local(global_position))
	var player_pos = tilemap.local_to_map(tilemap.to_local(player.global_position))
	
	if not path_grid.is_in_boundsv(start_cell) or not path_grid.is_in_boundsv(player_pos):
		if visual_path != null:
			visual_path.clear_points()
		return
	
	var cell_path := path_grid.get_id_path(start_cell, player_pos, true)
	
	var line_points := PackedVector2Array()
	for cell in cell_path:
		line_points.append(visual_path.to_local(tilemap.to_global(tilemap.map_to_local(cell))))
	visual_path.points = line_points
	
	if turn_count < TURNS_TO_MOVE:
		turn_count += 1
	else:
		if cell_path.size() > 1:
			var next = cell_path.get(1)
			if next == player_pos:
				return
			
			var raycast := RayCast2D.new()
			raycast.set_collision_mask_value(1, false)
			raycast.set_collision_mask_value(3, true)
			add_child(raycast)
			raycast.target_position = raycast.to_local(tilemap.to_global(tilemap.map_to_local(next)))
			raycast.force_raycast_update()
			if raycast.is_colliding():
				raycast.queue_free()
				return
			raycast.queue_free()
			
			global_position = tilemap.to_global(tilemap.map_to_local(next))
			turn_count = 1

func sfx():
	if sound.playing:
		return
	sound.pitch_scale = randf_range(0.8, 1.2)
	sound.play()
