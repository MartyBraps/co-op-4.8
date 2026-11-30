extends Control
class_name Main_Menu

@onready var host: Button = $MarginContainer/CenterContainer/LobbyList/HostButton
@onready var join: Button = $MarginContainer/CenterContainer/LobbyList/JoinButton
@onready var line_edit: LineEdit = $MarginContainer/CenterContainer/LobbyList/LineEdit
@onready var lobby_list: VBoxContainer = $MarginContainer/CenterContainer/LobbyList

signal host_button
signal join_button

var lobby_id_input

func mm_host_button_pressed() -> void:
	host_button.emit()
	capture_mouse()

func mm_join_button_pressed() -> void:
	join_button.emit(line_edit.text)
	capture_mouse()

func capture_mouse() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _on_line_edit_text_changed(new_text: String) -> void:
	if new_text.length() == 0:
		join.disabled = true
	else: join.disabled = false
	
	lobby_id_input = new_text
