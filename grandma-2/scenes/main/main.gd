extends Node2D

var room_index := -1

var game_over = false

var voices = DisplayServer.tts_get_voices_for_language("en")
var voice_id = voices[0]

func _ready() -> void:
	game_over = false
	
	$Camera2D/ColorRect.visible = !Autoload.see
	

func _process(delta: float) -> void:
	$Camera2D.position.y = $test.position.y
	$Camera2D/MarginContainer/VBoxContainer/room.text = "CURRENT ROOM: " + str(room_index - 1)
	$Camera2D/MarginContainer/VBoxContainer/hp.text = "HEALTH: " + str($test.health)
	

func finish():
	if game_over:
		return
	game_over = true
	
	DisplayServer.tts_speak("GAME OVER.", voice_id)
	await get_tree().create_timer(1).timeout
	DisplayServer.tts_speak("Rooms completed," + str(clampi(room_index - 2, 0, 2^999)), voice_id)
	while DisplayServer.tts_is_speaking():
		await get_tree().process_frame
	DisplayServer.tts_speak("Press enter to return to main menu,", voice_id)
	while !Input.is_key_pressed(KEY_ENTER):
		await get_tree().process_frame
	get_tree().change_scene_to_file("res://scenes/ui/control.tscn")
	
