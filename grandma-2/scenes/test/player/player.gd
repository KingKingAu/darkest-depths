extends CharacterBody2D

signal player_moved
@export_group("Sound")
@export var sfx_library: Dictionary[String, AudioStream] = {
	"turn": null,
	"hit_wall": null,
	"footstep": null,
	"attack": null,
	"dismantle": null,
	"monster_sound": null,
	"trap_sound": null,
	"hurt": null
}
@export var action: AudioStreamPlayer2D
@export var left: AudioStreamPlayer2D
@export var up: AudioStreamPlayer2D
@export var right: AudioStreamPlayer2D
@export var bg: AudioStreamPlayer2D
@export var heartbeat: AudioStreamPlayer2D

@export_category("Nodes")
@export var main: Node2D
@export var generator: Node2D

@export_category("RayCasts")
@export var ray_left: RayCast2D
@export var ray_up: RayCast2D
@export var ray_right: RayCast2D

var max_health := 3
var health = max_health

var surroundings := [null, null, null]
enum surrounding_types {AIR, WALL, MONSTER, TRAP}

var listening: bool
var something_done := false

var voices = DisplayServer.tts_get_voices_for_language("en")
var voice_id = voices[0]

func _ready() -> void:
	health = max_health
	listening = false
	# idk why doing this makes the player position able to relative to room size???
	# for some reason it works so i'm leaving it like this
	position.x = (9 - generator.ROOM_SIZE) / 2 * -64 + 64
	position.y = generator.ROOM_SIZE / 2 * 64 + (9 - generator.ROOM_SIZE) / 2 * -64 + 64

func _process(delta: float) -> void:
	
	if main.game_over:
		return
	
	something_done = false
	if Input.is_action_just_pressed("right"):
		rotation_degrees += 90
		play_sfx(action, "turn")
	elif Input.is_action_just_pressed("left"):
		rotation_degrees -= 90
		play_sfx(action, "turn")
	elif Input.is_action_just_pressed("up"):
		if ray_up.is_colliding():
			if ray_up.get_collider().is_in_group("monster"):
				take_damage(1, 1)
			elif ray_up.get_collider().is_in_group("trap"):
				position += transform.y * -64
				player_moved.emit()
				play_sfx(action, "footstep")
				something_done = true
			else:
				play_sfx(action, "hit_wall")
		else:
			position += transform.y * -64
			player_moved.emit()
			play_sfx(action, "footstep")
			something_done = true
	elif Input.is_action_just_pressed("action"):
		if ray_up.is_colliding():
			if ray_up.get_collider().is_in_group("monster"):
				play_sfx(action, "attack")
				ray_up.get_collider().free()
			elif ray_up.get_collider().is_in_group("trap"):
				if !ray_up.get_collider().inactive:
					play_sfx(action, "dismantle")
					ray_up.get_collider().inactive = true
			else:
				play_sfx(action, "hit_wall")
	
	if Input.is_action_just_pressed("listen") or something_done:
		listen()
	
	if Input.is_action_just_pressed("info"):
		if !DisplayServer.tts_is_speaking():
			DisplayServer.tts_speak("Health, " + str(health) + ",, room,,," + str(main.room_index - 1), voice_id)
	
	heartbeat.pitch_scale = 0.75/(float(health)/max_health)
	print(heartbeat.pitch_scale)
	

func take_damage(type: int, value: int): ##type 0 = trap, 1 = monster
	play_sfx(action, "hurt")
	health -= value
	
	if health <= 0:
		main.finish()
		heartbeat.stop()
	

func play_sfx(node: AudioStreamPlayer2D, sound: String):
	if node:
		if sfx_library.has(sound):
			node.stream = sfx_library[sound]
			node.pitch_scale = randf_range(0.8, 1.2)
			node.play()
	

func listen():
	
	await get_tree().process_frame
	
	ray_left.force_raycast_update()
	ray_up.force_raycast_update()
	ray_right.force_raycast_update()
	
	surroundings[0] = ray_left.get_collider()
	surroundings[1] = ray_up.get_collider()
	surroundings[2] = ray_right.get_collider()
	
	if listening:
		return
	listening = true
	
	var surrounding_types_list := []
	
	for s in surroundings:
		if !s:
			surrounding_types_list.append(surrounding_types.AIR)
		elif s.is_in_group("monster"):
			surrounding_types_list.append(surrounding_types.MONSTER)
		elif s.is_in_group("trap"):
			surrounding_types_list.append(surrounding_types.TRAP)
		elif s.is_in_group("wall"):
			surrounding_types_list.append(surrounding_types.WALL)
	
	var i = 0
	var audios = [left, up, right]
	for s in surrounding_types_list:
		match s:
			surrounding_types.AIR:
				play_sfx(audios[i], "empty")
			surrounding_types.WALL:
				play_sfx(audios[i], "hit_wall")
			surrounding_types.MONSTER:
				play_sfx(audios[i], "monster_sound")
			surrounding_types.TRAP:
				play_sfx(audios[i], "trap_sound")
		i += 1
		await get_tree().create_timer(0.5).timeout
	
	
	listening = false
