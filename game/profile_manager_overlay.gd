extends Control
class_name ProfileManagerOverlay


signal profile_selected(index: int)
signal delete_profile_pressed
signal new_profile_name(new_text: String)
signal create_profile
signal profiles_management_close_requested

@onready var profile_item_list: ItemList = $CenterContainer/PanelContainer/VBoxContainer/ProfileItemList
@onready var delete_profile_button: Button = $CenterContainer/PanelContainer/VBoxContainer/DeleteProfileButton
@onready var create_profile_button: Button = $CenterContainer/PanelContainer/VBoxContainer/CreateProfileButton
@onready var profiles_management_close_button: Button = $CenterContainer/PanelContainer/VBoxContainer/ProfilesManagementCloseButton


## Responds to profile selection changes and emits the
## selected profile index to the game controller.
func _on_profile_item_list_item_selected(index: int) -> void:
	profile_selected.emit(index)


## Emits a request to delete the currently selected
## profile from the profile list.
func _on_delete_profile_button_pressed() -> void:
	delete_profile_pressed.emit()


## Emits updated profile name input as the user types.
## Used by external consumers to track pending profile
## creation state.
func _on_new_profile_line_edit_text_changed(new_text: String) -> void:
	new_profile_name.emit(new_text)


## Requests that the profile management overlay be
## closed and control returned to the settings menu.
func _on_profiles_management_close_button_pressed() -> void:
	profiles_management_close_requested.emit()


## Requests creation of a new profile using the current
## profile name entered in the input field.
func _on_create_profile_button_pressed() -> void:
	create_profile.emit()
