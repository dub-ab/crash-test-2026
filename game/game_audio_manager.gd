# /game/game_audio_manager.gd
extends Node
class_name GameAudioManager

## Manages gameplay sound effects and background music.
## CrashTestScene determines when sounds should play;
## this component handles audio resources and playback.


# =================
# Audio Players
# =================

@onready var music_player: AudioStreamPlayer = $MusicPlayer
@onready var correct_player: AudioStreamPlayer = $CorrectPlayer
@onready var wrong_player: AudioStreamPlayer = $WrongPlayer
@onready var hint_player: AudioStreamPlayer = $HintPlayer
@onready var win_player: AudioStreamPlayer = $WinPlayer
@onready var lose_player: AudioStreamPlayer = $LosePlayer


# =================
# Audio Resources
# =================

const CORRECT_SFX: AudioStream = preload(
    "res://assets/audio/correct-letter.mp3"
)

const WRONG_SFX: AudioStream = preload(
    "res://assets/audio/wronganswer.mp3"
)

const HINT_SFX: AudioStream = preload(
    "res://assets/audio/hint-button.mp3"
)

const WIN_SFX: AudioStream = preload(
    "res://assets/audio/game-over-win.mp3"
)

const LOSE_SFX: AudioStream = preload(
    "res://assets/audio/game-over-lose.mp3"
)

const MUSIC: AudioStream = preload(
    "res://assets/audio/quiz-thinking-timer-loop.mp3"
)


# =================
# Lifecycle
# =================

## Assigns audio resources to their corresponding players.
## Configures background music to loop continuously.
func _ready() -> void:
    correct_player.stream = CORRECT_SFX
    wrong_player.stream = WRONG_SFX
    hint_player.stream = HINT_SFX
    win_player.stream = WIN_SFX
    lose_player.stream = LOSE_SFX

    # Duplicate the resource before changing loop settings.
    var music_stream: AudioStreamMP3 = MUSIC.duplicate() as AudioStreamMP3
    music_stream.loop = true

    music_player.stream = music_stream

    # Initial volume balance.
    music_player.volume_db = -18.0

    correct_player.volume_db = -6.0
    wrong_player.volume_db = -6.0
    hint_player.volume_db = -6.0
    win_player.volume_db = -3.0
    lose_player.volume_db = -3.0


# =================
# Background Music
# =================

## Starts the gameplay music when it is not already playing.
## Used when beginning a new round.
func play_music() -> void:
    if not music_player.playing:
        music_player.play()


## Stops background music.
## Used when a game ends or music must be interrupted.
func stop_music() -> void:
    music_player.stop()


# =================
# Gameplay Sound Effects
# =================

## Plays the positive feedback sound for a correct guess.
func play_correct() -> void:
    correct_player.play()


## Plays the negative feedback sound for an incorrect guess.
func play_wrong() -> void:
    wrong_player.play()


## Plays the reward sound when the player uses a hint.
func play_hint() -> void:
    hint_player.play()


## Stops gameplay music and plays the victory sound.
func play_win() -> void:
    stop_music()
    win_player.play()


## Stops gameplay music and plays the defeat sound.
func play_lose() -> void:
    stop_music()
    lose_player.play()