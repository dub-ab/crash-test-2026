extends Control
class_name WordListManagerOverlay


signal word_list_selected(index: int)
signal word_selected(index: int)
signal new_word_entered(new_text: String)
signal add_new_word_requested
signal delete_selected_word_requested
signal word_manager_save_requested
signal word_manager_cancel_requested


@onready var word_list_options: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/WordListOptions
@onready var word_item_list: ItemList = $CenterContainer/PanelContainer/VBoxContainer/WordItemList
@onready var new_word_line_edit: LineEdit = $CenterContainer/PanelContainer/VBoxContainer/NewWordLineEdit
@onready var add_word_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ActionHBoxContainer/AddWordButton
@onready var delete_word_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ActionHBoxContainer/DeleteWordButton
@onready var word_list_manager_save_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ButtonRowContainer/WordListManagerSaveButton
@onready var word_list_manager_cancel_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ButtonRowContainer/WordListManagerCancelButton


func _on_word_item_list_item_selected(index: int) -> void:
	word_selected.emit(index)


func _on_word_list_options_item_selected(index: int) -> void:
	word_list_selected.emit(index)


func _on_new_word_line_edit_text_changed(new_text: String) -> void:
	new_word_entered.emit(new_text)


func _on_word_list_manager_cancel_button_pressed() -> void:
	word_manager_cancel_requested.emit()


func _on_word_list_manager_save_button_pressed() -> void:
	word_manager_save_requested.emit()


func _on_delete_word_button_pressed() -> void:
	delete_selected_word_requested.emit()


func _on_add_word_button_pressed() -> void:
	add_new_word_requested.emit()
