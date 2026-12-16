# /game/settings_overlay.gd
extends Control
class_name SettingsOverlay

signal difficulty_changed(index: int)
signal keyboard_changed(index: int)
signal word_list_changed(new_name: String)
signal admin_pin_changed(new_text: String)
signal admin_unlocked()
signal open_profiles_requested()
signal open_word_lists_requested()
signal settings_overlay_close_requested()

@onready var difficulty_options: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/DifficultyRow/DifficultyOptions
@onready var keyboard_layout_options: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/KeyboardLayoutRow/KeyboardLayoutOptions
@onready var word_list_options: OptionButton = $CenterContainer/PanelContainer/VBoxContainer/WordListRow/WordListOptions
@onready var admin_pin_line_edit: LineEdit = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/LockedAdminHBox/AdminPinLineEdit
@onready var admin_access_unlock_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/LockedAdminHBox/AdminAccessUnlockButton
@onready var unlocked_admin_hbox: HBoxContainer = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox
@onready var manage_profiles_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox/ManageProfilesButton
@onready var manage_word_lists_button: Button = $CenterContainer/PanelContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox/ManageWordListsButton
@onready var settings_overlay_close_button: Button = $CenterContainer/PanelContainer/VBoxContainer/SettingsOverlayCloseButton

## Resets the administrative controls to their locked
## state. Clears the PIN input and hides administration
## actions until access is granted again.
func lock_admin() -> void:
    admin_pin_line_edit.text = ""
    unlocked_admin_hbox.visible = false


## Returns the currently selected difficulty option.
## Used during startup and settings synchronization.
func get_current_difficulty() -> int:
    return difficulty_options.selected


## Returns the currently selected keyboard layout option.
## Used during startup and settings synchronization.
func get_current_keyboard_layout() -> int:
    return keyboard_layout_options.selected


## Returns the name of the currently selected word list.
## The returned value is used as a key into the
## available_word_lists dictionary.
func get_selected_word_list_name() -> String:
    return word_list_options.get_item_text(
        word_list_options.selected
    )


## Responds to a difficulty selection change and emits
## the selected difficulty index to interested consumers.
func _on_difficulty_options_item_selected(index: int) -> void:
    difficulty_changed.emit(index)


## Responds to a keyboard layout selection change and
## emits the selected layout index to interested consumers.
func _on_keyboard_layout_options_item_selected(index: int) -> void:
    keyboard_changed.emit(index)


## Responds to a word list selection change and emits
## the selected word list name rather than the UI index.
## This allows gameplay systems to work directly with
## dictionary keys and category names.
func _on_word_list_options_item_selected(index: int) -> void:
    var new_name: String = word_list_options.get_item_text(index)
    word_list_changed.emit(new_name)


## Requests that the profile management overlay be opened.
func _on_manage_profiles_button_pressed() -> void:
    open_profiles_requested.emit()


## Requests administrative access to be unlocked.
## Access validation is handled by the consuming system.
func _on_admin_access_unlock_button_pressed() -> void:
    admin_unlocked.emit()


## Requests that the settings overlay be closed.
func _on_settings_overlay_close_button_pressed() -> void:
    settings_overlay_close_requested.emit()


## Requests that the word list management overlay be opened.
func _on_manage_word_lists_button_pressed() -> void:
    open_word_lists_requested.emit()


## Emits updated administrative PIN input whenever the
## user changes the contents of the PIN field.
func _on_admin_pin_line_edit_text_changed(new_text: String) -> void:
    admin_pin_changed.emit(new_text)