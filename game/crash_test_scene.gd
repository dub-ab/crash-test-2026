# /game/crash_test_scene.gd
extends Control

# ================
# Components
# ================

# Settings Overlay
@onready var settings_overlay: SettingsOverlay = $SettingsOverlay

# Profile Manager Overlay
@onready var profile_manager_overlay: ProfileManagerOverlay = $ProfileManagerOverlay

# Word List Overlay
@onready var word_list_manager_overlay: WordListManagerOverlay = $WordListManagerOverlay

# Audio Manager
@onready var game_audio_manager: GameAudioManager = $GameAudioManager

# ================
# Gameplay
# ================
# Word Content
@onready var current_difficulty: Label = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/WordContent/WordPanel/MarginContainer/VBoxContainer/SettingsDisplayContainer/DifficultyPanel/DifficultySettingsContainer/CurrentDifficulty
@onready var current_category: Label = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/WordContent/WordPanel/MarginContainer/VBoxContainer/SettingsDisplayContainer/CategoryPanel/CategorySettingsContainer/CurrentCategory
@onready var current_word_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/WordContent/WordPanel/MarginContainer/VBoxContainer/CurrentWordLabel


@onready var misses_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/WordContent/WordPanel/MarginContainer/VBoxContainer/MissesLabel
@onready var used_letters_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/WordContent/WordPanel/MarginContainer/VBoxContainer/UsedLettersLabel

# Figure Content
@onready var dummy_anim: AnimatedSprite2D = $GameplayContainer/GameplayMargin/VBoxContainer/HBoxContainer/FigureContent/FigurePanel/DummyRig2d/DummyAnim

# Keyboard Container
@onready var keyboard_container: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer
@onready var alpha_keyboard_panel: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/AlphaKeyboardPanel
@onready var alpha_grid: GridContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/AlphaKeyboardPanel/AlphaGrid

@onready var qwerty_keyboard_panel: CenterContainer = $GameplayContainer/GameplayMargin/VBoxContainer/GameplayVBox/KeyboardContainer/QwertyKeyboardPanel

@onready var status_label: Label = $GameplayContainer/GameplayMargin/VBoxContainer/StatusLabelPanel/StatusLabel
@onready var hint_button: Button = $GameplayContainer/GameplayMargin/VBoxContainer/FooterBar/HintButton

var word_list: Array[String] = []
var max_mistakes: int = 6
var guessed_letters: Array[String] = []
var wrong_letters: Array[String] = []
var selected_word: String = ""
var mistakes: int = 0
var hints_used: int = 0
var max_hints: int = 3
var admin_pin: String = "51423"

# Constants
const HARD_FRAMES: Array[int] = [0, 1, 2, 4, 6]

# Overlays
var admin_unlocked: bool = false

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

var selected_word_list: String = ""
var available_word_lists: Dictionary = {
    "Animals": "res://wordlists/animals.txt",
    "Vegetables": "res://wordlists/vegetables.txt",
    "Minerals": "res://wordlists/minerals.txt",

}


# ================
# Lifecycle
# ================
func _ready() -> void:
    # Poll Initial states
    selected_difficulty = settings_overlay.get_current_difficulty() as Difficulty
    selected_keyboard_layout = settings_overlay.get_current_keyboard_layout() as KeyboardLayout
    selected_word_list = settings_overlay.get_selected_word_list_name()
    

    # Listen for state changes
    settings_overlay.difficulty_changed.connect(
        _on_difficulty_changed
    )
    settings_overlay.keyboard_changed.connect(
        _on_keyboard_changed
    )
    settings_overlay.word_list_changed.connect(
        _on_word_list_changed
    )
    settings_overlay.settings_overlay_close_requested.connect(
        _on_settings_overlay_close_button_pressed
    )

    for button: Button in get_keyboard_buttons():
        button.pressed.connect(
        _on_letter_button_pressed.bind(button)
    )

    if not admin_unlocked:
        settings_overlay.lock_admin()
        profile_manager_overlay.visible = false
        word_list_manager_overlay.visible = false


    load_selected_word_list()
    update_category_label(selected_word_list)
    update_keyboard_layout()
    update_misses_label()
    new_game()


# ================
# Game Rules and Game State
# ================

## Loads the currently selected word list into memory.
## Uses selected_word_list as a dictionary key and populates
## the word_list array with words from the corresponding file.
## Returns without changes if the selected list is unavailable.
func load_selected_word_list() -> void:
    if not available_word_lists.has(selected_word_list):
        return

    var path: String = available_word_lists[selected_word_list]
    word_list = load_words(path)


## Resets gameplay state and starts a fresh round.
## Chooses a random word, clears guesses and mistakes,
## re-enables keyboard input, resets hints, and updates
## all gameplay UI elements.
func new_game() -> void:
    if word_list.is_empty():
        return

    mistakes = 0
    hints_used = 0
    hint_button.disabled = false
    status_label.text = "A survival puzzle game of letter-guessing mechanical safety"
    status_label.add_theme_color_override(
        "font_color",
        Color("171919")
    )
    selected_word = word_list.pick_random()


    for button: Button in get_keyboard_buttons():
        button.disabled = false

    guessed_letters.clear()
    wrong_letters.clear()

    if selected_difficulty == Difficulty.EASY:
        var first_letter := selected_word[0]
        var last_letter := selected_word[selected_word.length() - 1]

        guessed_letters.append(first_letter)

        if first_letter != last_letter:
            guessed_letters.append(last_letter)

    update_hint_button()
    update_word_display()
    update_missed_letters()
    update_misses_label()
    update_figure()
    update_category_label(selected_word_list)
    update_difficulty_label()
    game_audio_manager.play_music()


## Applies rules for the currently selected difficulty.
## Configures gameplay limits such as allowed mistakes
## and available hints, then starts a new game using
## those rules.
func apply_difficulty() -> void:
    match selected_difficulty:
        Difficulty.EASY:
            max_mistakes = 6
            max_hints = 3
        Difficulty.NORMAL:
            max_mistakes = 6
            max_hints = 2
        Difficulty.HARD:
            max_mistakes = 4
            max_hints = 1

    new_game()


## Applies the currently selected keyboard layout.
## Shows the active keyboard and hides inactive layouts.
## Intended to centralize keyboard layout configuration.
func apply_keyboard_layout() -> void:
    pass


## Applies the currently selected word list.
## Intended to load the selected category and refresh
## the game using the new word collection.
func apply_word_list() -> void:
    pass


## Applies all user-configurable settings.
## Intended as a central entry point when multiple
## settings must be refreshed together.
func apply_settings() -> void:
    pass


## Processes an incorrect guess.
## Increases the mistake count, updates gameplay visuals,
## and checks whether the player has exhausted all allowed
## mistakes and should lose the game.
func process_wrong_guess() -> void:
    mistakes += 1
    update_misses_label()
    update_figure()
    update_missed_letters()

    if mistakes >= max_mistakes:
        lose_game()
        return


## Ends the current game with a victory.
## Displays a win message, disables hints and keyboard
## input, and prevents further guessing.
func win_game() -> void:
    status_label.text = "You Win!"
    hint_button.disabled = true
    status_label.add_theme_color_override(
    "font_color",
    Color("7ecf84")
    )
    disable_keyboard()

    game_audio_manager.play_win()


## Ends the current game with a loss.
## Reveals the answer, displays a loss message, disables
## hints, and prevents further guessing.
func lose_game() -> void:
    status_label.text = "You Lose!"
    status_label.add_theme_color_override(
    "font_color",
    Color("cf7e7e")
    )

    current_word_label.text = selected_word
    hint_button.disabled = true
    disable_keyboard()

    game_audio_manager.play_lose()


## Returns true when every letter in the selected word
## has been guessed. Used to determine whether the player
## has completed the puzzle.
func is_word_complete() -> bool:
    for letter: String in selected_word:
        if not should_show_letter(letter):
            return false

    return true


## Determines whether a letter should currently be visible.
## Letters already guessed are always shown. Easy mode also
## reveals the first and last letters of the selected word.
func should_show_letter(letter: String) -> bool:
    # if guessed_letters.has(letter):
    #     return true
    # if selected_difficulty == Difficulty.EASY:
    #     var first_letter := selected_word[0]
    #     var last_letter := selected_word[selected_word.length() - 1]
    #     if letter == first_letter:
    #         return true
    #     if letter == last_letter:
    #         return true
    # print("from should_show_lette() Selected word: ", selected_word)
    # print("from show_show_letter() Guessed letters: ", guessed_letters)
    # return false
    return guessed_letters.has(letter)


# ================
# Gameplay UI Updates
# ================

## Refreshes the misses counter label to show the current
## number of incorrect guesses and the maximum allowed
## mistakes for the active difficulty.
func update_misses_label() -> void:
    misses_label.text = "Misses (%d/%d):" % [
        wrong_letters.size(),
        max_mistakes
    ]


## Updates the hint button text and disabled state to
## reflect the number of remaining hints available to
## the player.
func update_hint_button() -> void:
    hint_button.text = "Hint (%d)" % (max_hints - hints_used)
    hint_button.disabled = hints_used >= max_hints
    

## Rebuilds the displayed word based on the current game
## state. Revealed letters are shown, hidden letters are
## displayed as underscores, and exposed letters have
## their keyboard buttons disabled.
func update_word_display() -> void:
    var display: Array[String] = []

    for i in range(selected_word.length()):
        var letter := selected_word[i]

        if should_show_letter(letter):
            display.append(letter)
            refresh_keyboard_buttons()

        else:
            display.append("_")

    current_word_label.text = " ".join(display)


## Refreshes the list of incorrect letters guessed by the
## player. Letters are displayed alphabetically alongside
## the current misses counter.
func update_missed_letters() -> void:
    var display_letters: Array[String] = wrong_letters.duplicate()
    display_letters.sort()
    misses_label.text = "Misses (%d/%d):" % [
        wrong_letters.size(),
        max_mistakes
    ]
    used_letters_label.text = " ".join(display_letters)


## Updates the crash-test dummy visual to reflect the
## player's current mistake count. Hard mode uses a custom
## frame sequence while other difficulties advance through
## the animation frames normally.
func update_figure() -> void:
    dummy_anim.stop()
    if dummy_anim.sprite_frames == null:
        return

    if selected_difficulty == Difficulty.HARD:
        var index: int = mini(mistakes, HARD_FRAMES.size())
        dummy_anim.frame = HARD_FRAMES[index]
        return

    var anim_name: StringName = &"default"
    var frame_count: int = dummy_anim.sprite_frames.get_frame_count(anim_name)
    if frame_count <= 0:
        return

    var max_frame: int = frame_count - 1
    dummy_anim.frame = clampi(mistakes, 0, max_frame)


## Shows the selected keyboard layout and hides the
## inactive layout. Used when the player changes between
## ABC and QWERTY keyboard modes.
func update_keyboard_layout() -> void:
    var use_qwerty: bool = (selected_keyboard_layout == KeyboardLayout.QWERTY)
    alpha_keyboard_panel.visible = not use_qwerty
    qwerty_keyboard_panel.visible = use_qwerty


## Updates the category label to display the currently
## selected word list.
func update_category_label(new_label: String) -> void:
    current_category.text = new_label


## Refreshes the difficulty indicator to reflect the
## currently active gameplay difficulty.
func update_difficulty_label() -> void:
    match selected_difficulty:
        Difficulty.EASY:
            current_difficulty.text = "Easy"
        Difficulty.NORMAL:
            current_difficulty.text = "Normal"
        Difficulty.HARD:
            current_difficulty.text = "Hard"

# =================
# Keyboard Helpers
# =================

## Returns all letter buttons from every keyboard layout.
## Used when connecting button signals or resetting the
## game state regardless of which keyboard is currently
## visible.
func get_keyboard_buttons() -> Array[Button]:
    var buttons: Array[Button] = []

    for node: Node in keyboard_container.find_children("*", "Button"):
        buttons.append(node as Button)

    return buttons


## Returns the keyboard currently selected by the player.
## Used by helper methods that should operate only on the
## active keyboard layout.
func get_active_keyboard() -> Control:
    if selected_keyboard_layout == KeyboardLayout.ABC:
        return alpha_grid

    return qwerty_keyboard_panel


## Refreshes the active keyboard to match the current game
## state. Previously guessed and incorrect letters are
## disabled so keyboard layout changes preserve gameplay progress.
func refresh_keyboard_buttons() -> void:
    for button: Button in get_keyboard_buttons():
        button.disabled = (
            guessed_letters.has(button.text)
            or wrong_letters.has(button.text)
        )


## Disables all letter buttons to prevent further input.
## Called after the player wins or loses the game.
func disable_keyboard():
    for child: Node in alpha_grid.get_children():
        var button: Button = child as Button

        if button:
            button.disabled = true


#============
# Event Handlers
#============

## Opens the gameplay settings overlay when the settings
## button is pressed by the player.
func _on_gameplay_settings_button_pressed() -> void:
    settings_overlay.visible = true


## Hides the settings overlay after it emits its close
## request signal.
func _on_settings_overlay_close_button_pressed() -> void:
    settings_overlay.visible = false


## Responds to a difficulty change emitted by the
## SettingsOverlay. Updates the selected difficulty and
## applies the corresponding gameplay rules.
func _on_difficulty_changed(index: int) -> void:
    selected_difficulty = index as Difficulty
    apply_difficulty()


## Responds to a keyboard layout change emitted by the
## SettingsOverlay. Switches the active keyboard and
## refreshes the displayed word state.
func _on_keyboard_changed(index: int) -> void:
    selected_keyboard_layout = index as KeyboardLayout
    update_keyboard_layout()
    refresh_keyboard_buttons()
    update_word_display()


## Responds to a word list change emitted by the
## SettingsOverlay. Loads the selected category and
## starts a new game using words from that list.
func _on_word_list_changed(word_list_name: String) -> void:
    selected_word_list = word_list_name
    update_category_label(selected_word_list)
    load_selected_word_list()
    new_game()


## Reveals a random unguessed letter and consumes a hint.
## Updates gameplay UI and checks whether the revealed
## letter completes the word.
func _on_hint_button_pressed() -> void:
    if hints_used >= max_hints:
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
    refresh_keyboard_buttons()

    hints_used += 1
    game_audio_manager.play_hint()

    update_hint_button()
    update_word_display()
    update_missed_letters()

    if is_word_complete():
        win_game()


## Handles a player letter guess from the active keyboard.
## Records correct guesses, processes incorrect guesses,
## updates gameplay UI, and checks win or loss conditions.
func _on_letter_button_pressed(button: Button) -> void:
    var letter: String = button.text.to_upper()

    button.disabled = true

    if selected_word.contains(letter):
        guessed_letters.append(letter)
        game_audio_manager.play_correct()
    else:
        wrong_letters.append(letter)
        game_audio_manager.play_wrong()
        process_wrong_guess()

        if mistakes >= max_mistakes:
            return

    update_word_display()
    update_missed_letters()

    if is_word_complete():
        win_game()


## Starts a fresh game using the currently selected
## settings and loaded word list.
func _on_new_game_button_pressed() -> void:
    new_game()

## Closes the application when the Quit button is pressed.
func _on_quit_button_pressed() -> void:
    get_tree().quit()


#============
# Load Service
#============

## Loads words from a text file and returns them as an
## array of uppercase strings.
##
## Each non-empty line in the file becomes a playable
## word. Missing files return an empty array and log
## an error to the Godot console.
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
