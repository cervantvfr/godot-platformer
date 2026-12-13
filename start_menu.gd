extends CenterContainer

@onready var start_game_button: Button = %StartGameButton
@onready var quit_game_button: Button = %QuitGameButton

func _ready():
	start_game_button.grab_focus()
	pass

func _on_start_game_button_pressed() -> void:
	get_tree().change_scene_to_file("res://level_one.tscn")
	LevelTransition.fade_from_black()

func _on_quit_game_button_pressed() -> void:
	get_tree().quit()
