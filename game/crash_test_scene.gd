extends Control

# Gameplay
@onready var settings_overlay: Control = $SettingsOverlay
@onready var misses_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/WordContent/WordPanel/MarginContainer/VBoxContainer/MissesLabel
@onready var keyboard_container: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer
@onready var alpha_grid: GridContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/AlphaKeyboardPanel/AlphaGrid
@onready var alpha_keyboard_panel: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/AlphaKeyboardPanel
@onready var qwerty_keyboard_panel: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/QwertyKeyboardPanel
@onready var keyboard_layout_option_button: OptionButton = $SettingsOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/KeyboardLayoutRow/KeyboardLayoutOptionButton
@onready var admin_pin_line_edit: LineEdit = $SettingsOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AdminAccessRow/LockedAdminHBox/AdminPinLineEdit
@onready var unlocked_admin_hbox: HBoxContainer = $SettingsOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/AdminAccessRow/UnlockedAdminHBox
@onready var profile_manager_overlay: Control = $ProfileManagerOverlay
@onready var word_list_manager_overlay: Control = $WordListManagerOverlay
@onready var status_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/StatusLabelPanel/StatusLabel
@onready var hint_button: Button = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/FooterBar/HintButton
@onready var current_word_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/WordContent/WordPanel/MarginContainer/VBoxContainer/CurrentWordLabel
@onready var used_letters_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/WordContent/WordPanel/MarginContainer/VBoxContainer/UsedLettersLabel
@onready var dummy_anim: AnimatedSprite2D = $GameplayContainer/GameplayMargin/VBoxContainer/FigureContent/FigurePanel/DummyRig2d/DummyAnim
@onready var difficulty_options: OptionButton = $SettingsOverlay/CenterContainer/PanelContainer/MarginContainer/VBoxContainer/DifficultyRow/DifficultyOptions


var word_list: Array[String] = []
var max_mistakes: int = 8
var guessed_letters: Array[String] = []
var wrong_letters: Array[String] = []
var selected_word: String = ""
var mistakes: int = 0
var hints_used: int = 0

# Constants
const MAX_HINTS: int = 3
const ADMIN_PIN: String = "54123"

# Overlays
var admin_unlocked: bool = false

var selected_word_list: String = "Animals"
enum Difficulty {
    EASY,
    NORMAL,
    HARD
}
enum KeyboardLayout {
    ABC,
    QWERTY
}
var selected_difficulty: Difficulty = Difficulty.EASY
var selected_keyboard_layout: KeyboardLayout = KeyboardLayout.ABC


# ================
# Lifecycle
# ================
func _ready() -> void:
    selected_keyboard_layout = (
        keyboard_layout_option_button.selected as KeyboardLayout
    )
    selected_difficulty = (
        difficulty_options.selected as Difficulty
    )

    load_selected_word_list()
    update_keyboard_layout()

    for button: Button in get_keyboard_buttons():
        button.pressed.connect(
        _on_letter_button_pressed.bind(button)
    )

    update_misses_label()

    if not admin_unlocked:
        admin_pin_line_edit.text = ""
        unlocked_admin_hbox.visible = false
        profile_manager_overlay.visible = false
        word_list_manager_overlay.visible = false


    new_game()


# ==============
# Game Setup
# ==============
func load_words(path: String) -> Array[String]:
    var words: Array[String] = []

    if not FileAccess.file_exists(path):
        push_error("Word list not found: %s" % path)
        return words

    var file: FileAccess = FileAccess.open(path, FileAccess.READ)

    while not file.eof_reached():
        var word: String = file.get_line().strip_edges()

        if not word.is_empty():
            words.append(word.to_upper())

    return words


func load_selected_word_list() -> void:
    match selected_word_list:
        "Animals":
            word_list = load_words("res://wordlists/animals.txt")
        "Vegetables":
            word_list = load_words("res://wordlists/vegetables.txt")
        "Minerals":
            word_list = load_words("res://wordlists/minerals.txt")


func new_game() -> void:
    if word_list.is_empty():
        return

    status_label.text = ""
    selected_word = word_list.pick_random()

    for button: Button in get_keyboard_buttons():
        button.disabled = false

    guessed_letters.clear()
    wrong_letters.clear()

    mistakes = 0
    hints_used = 0
    hint_button.disabled = false

    update_hint_button()

    update_word_display()
    update_missed_letters()
    update_misses_label()
    update_figure()


# =============================================================================
# Settings Management
# =============================================================================
func apply_difficulty() -> void:
    match selected_difficulty:
        Difficulty.EASY:
            max_mistakes = 6
        Difficulty.NORMAL:
            max_mistakes = 6
        Difficulty.HARD:
            max_mistakes = 4

    update_misses_label()
    

func apply_keyboard_layout() -> void:
    pass


func apply_word_list() -> void:
    pass


func apply_settings() -> void:
    pass


# =============
# UI Updates
# =============
func update_misses_label() -> void:
    misses_label.text = "Misses (%d/%d):" % [
        wrong_letters.size(),
        max_mistakes
    ]


func update_hint_button() -> void:
    hint_button.text = "Hint (%d)" % (MAX_HINTS - hints_used)
    hint_button.disabled = hints_used >= MAX_HINTS
    

func update_word_display() -> void:
    var display: Array[String] = []

    for i in range(selected_word.length()):
        var letter := selected_word[i]

        if should_show_letter(letter):
            display.append(letter)
            disable_letter_button(letter)

        else:
            display.append("_")

    current_word_label.text = " ".join(display)


func update_missed_letters() -> void:
    var display_letters: Array[String] = wrong_letters.duplicate()
    display_letters.sort()
    misses_label.text = "Misses (%d/%d):" % [
        wrong_letters.size(),
        max_mistakes
    ]
    used_letters_label.text = " ".join(display_letters)


func update_figure() -> void:
    dummy_anim.stop()
    if dummy_anim.sprite_frames == null:
        return

    var anim_name: StringName = &"default"
    var frame_count: int = dummy_anim.sprite_frames.get_frame_count(anim_name)
    if frame_count <= 0:
        return

    var max_frame: int = frame_count - 1
    dummy_anim.frame = clampi(mistakes, 0, max_frame)

# =============
# Game State
# =============
func process_wrong_guess() -> void:
    mistakes += 1
    update_misses_label()
    update_figure()
    update_missed_letters()

    if mistakes >= max_mistakes:
        lose_game()
        return
    

func win_game() -> void:
    status_label.text = "You Win!"
    hint_button.disabled = true
    status_label.add_theme_color_override(
    "font_color",
    Color("7ecf84")
    )
    disable_keyboard()
    

func lose_game() -> void:
    status_label.text = "You Lose!"
    status_label.add_theme_color_override(
    "font_color",
    Color("cf7e7e")
    )

    current_word_label.text = selected_word
    hint_button.disabled = true
    disable_keyboard()


func is_word_complete() -> bool:
    for letter: String in selected_word:
        if not guessed_letters.has(letter):
            return false

    return true


func should_show_letter(letter: String) -> bool:
    if guessed_letters.has(letter):
        return true

    if selected_difficulty == Difficulty.EASY:
        var first_letter := selected_word[0]
        var last_letter := selected_word[selected_word.length() - 1]

        if letter == first_letter:
            return true

        if letter == last_letter:
            return true

    return false


# =================
# Keyboard Helpers
# =================
func get_keyboard_buttons() -> Array[Button]:
    var buttons: Array[Button] = []

    for node: Node in keyboard_container.find_children("*", "Button"):
        buttons.append(node as Button)

    return buttons


func get_active_keyboard() -> Control:
    if selected_keyboard_layout == KeyboardLayout.ABC:
        return alpha_grid

    return qwerty_keyboard_panel


func disable_letter_button(letter: String) -> void:
    var keyboard: Control = get_active_keyboard()

    for child: Node in keyboard.get_children():
        var button := child as Button

        if button and button.text == letter:
            button.disabled = true
            return


func disable_keyboard():
    for child: Node in alpha_grid.get_children():
        var button: Button = child as Button

        if button:
            button.disabled = true


func update_keyboard_layout() -> void:
    var use_qwerty: bool = (selected_keyboard_layout == KeyboardLayout.QWERTY)
    alpha_keyboard_panel.visible = not use_qwerty
    qwerty_keyboard_panel.visible = use_qwerty

#============
# Signals
#============
func _on_letter_button_pressed(button: Button) -> void:
    var letter: String = button.text.to_upper()

    button.disabled = true

    if selected_word.contains(letter):
        guessed_letters.append(letter)
    else:
        wrong_letters.append(letter)
        process_wrong_guess()

        if mistakes >= max_mistakes:
            return

    update_word_display()
    update_missed_letters()

    if is_word_complete():
        win_game()


func _on_gameplay_settings_button_pressed() -> void:
    settings_overlay.visible = true


func _on_settings_overlay_close_button_pressed() -> void:
    settings_overlay.visible = false


func _on_keyboard_layout_option_button_item_selected(index: int) -> void:
    selected_keyboard_layout = index as KeyboardLayout
    update_keyboard_layout()
    update_word_display()


func _on_difficulty_options_item_selected(index: int) -> void:
    selected_difficulty = index as Difficulty
    apply_difficulty()


func _on_new_game_button_pressed() -> void:
    new_game()


func _on_quit_button_pressed() -> void:
    get_tree().quit()


func _on_hint_button_pressed() -> void:
    if hints_used >= MAX_HINTS:
        return

    var hidden_letters: Array[String] = []

    for letter: String in selected_word:
        if not guessed_letters.has(letter):
            if not hidden_letters.has(letter):
                hidden_letters.append(letter)

    if hidden_letters.is_empty():
        return

    var hint_letter: String = hidden_letters.pick_random()

    guessed_letters.append(hint_letter)
    disable_letter_button(hint_letter)

    hints_used += 1

    update_hint_button()
    update_word_display()
    update_missed_letters()

    if is_word_complete():
        win_game()
