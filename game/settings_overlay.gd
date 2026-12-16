extends Control
class_name SettingsOverlay

signal difficulty_changed(index: int)
signal keyboard_changed(index: int)
signal word_list_changed(index: int)
signal admin_pin_changed(new_text: String)
signal admin_unlocked()
signal open_profiles_requested()
signal open_word_lists_requested()
signal settings_overlay_close_requested()

@onready var difficulty_options: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/DifficultyRow/DifficultyOptions
@onready var keyboard_layout_option_button: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/KeyboardLayoutRow/KeyboardLayoutOptionButton
@onready var word_list_option_button: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/WordListRow/WordListOptionButton
@onready var admin_pin_line_edit: LineEdit = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/LockedAdminHBox/AdminPinLineEdit
@onready var admin_access_unlock_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/LockedAdminHBox/AdminAccessUnlockButton
@onready var unlocked_admin_hbox: HBoxContainer = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox
@onready var manage_profiles_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox/ManageProfilesButton
@onready var manage_word_lists_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox/ManageWordListsButton
@onready var settings_overlay_close_button: Button = $CenterContainer/PanelContainer/VBoxContainer/SettingsOverlayCloseButton


func lock_admin() -> void:
	admin_pin_line_edit.text = ""
	unlocked_admin_hbox.visible = false


func get_selected_word_list_name() -> String:
	return word_list_option_button.get_item_text(
		word_list_option_button.selected
	)


func _on_difficulty_options_item_selected(index: int) -> void:
	difficulty_changed.emit(index)


func _on_keyboard_layout_option_button_item_selected(index: int) -> void:
	keyboard_changed.emit(index)


func _on_word_list_option_button_item_selected(index: int) -> void:
	word_list_changed.emit(index)


func _on_manage_profiles_button_pressed() -> void:
	open_profiles_requested.emit()


func _on_admin_access_unlock_button_pressed() -> void:
	admin_unlocked.emit()


func _on_settings_overlay_close_button_pressed() -> void:
	settings_overlay_close_requested.emit()


func _on_manage_word_lists_button_pressed() -> void:
	open_word_lists_requested.emit()


func _on_admin_pin_line_edit_text_changed(new_text: String) -> void:
	admin_pin_changed.emit(new_text)
