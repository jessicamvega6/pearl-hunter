extends Node
## Autoload: plays the music and sound effects by name, and follows the
## player's Music and Sound Effects settings. Sounds live in assets/audio as
## `<name>.wav` (music as `music_<name>.wav`), so swapping in final audio
## (Phase 5) needs no code changes.
## Spec: features/audio_and_haptics.feature

const SOUND_EFFECTS := ["pearl", "gulp", "whoosh", "ink_splash", "shimmer", "denied", "chomp",
	"level_complete", "game_over"]
const MUSIC := ["title", "shallow", "deep"]
const FOLDER := "res://assets/audio/"
const VOICES := 6  # sound effects that can overlap
## Per-sound volume adjustments in dB (0 = as recorded). Tweak a sound here
## without regenerating it.
const VOLUME_DB := {
	"pearl": -4.0,
	"whoosh": -4.0,  # the boost
}

## A sound effect just played (tests listen to this).
signal played_sound(sound: String)

## The player's settings; Music and Sound Effects switches are read from here.
var settings: GameSettings:
	set(value):
		if settings and settings.changed.is_connected(_on_settings_changed):
			settings.changed.disconnect(_on_settings_changed)
		settings = value
		if settings:
			settings.changed.connect(_on_settings_changed)
		_on_settings_changed()

## The track the game wants ("title", "shallow", "deep"), whether or not Music is on.
var wanted_music := ""
## Every sound effect actually played, in order (tests read this).
var played: Array[String] = []

var _music: AudioStreamPlayer
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _streams := {}


func _ready() -> void:
	_music = AudioStreamPlayer.new()
	add_child(_music)
	for i in VOICES:
		var voice := AudioStreamPlayer.new()
		add_child(voice)
		_voices.append(voice)


## Stop and let go of every sound on the way out, so none is left playing
## (and leaked) when the game quits.
func _exit_tree() -> void:
	for player in [_music] + _voices:
		player.stop()
		player.stream = null
	_streams.clear()


## The track playing now, or "" when none is (for example, Music is off).
func current_music() -> String:
	return wanted_music if _music_on() and wanted_music != "" else ""


func play_music(track: String) -> void:
	assert(MUSIC.has(track), "Unknown music: %s" % track)
	var already_playing := _music != null and _music.playing
	if track == wanted_music and (already_playing or not _music_on()):
		return
	wanted_music = track
	_update_music()


func stop_music() -> void:
	wanted_music = ""
	_update_music()


## Plays a sound effect, unless Sound Effects is off.
func play(sound: String) -> void:
	assert(SOUND_EFFECTS.has(sound), "Unknown sound effect: %s" % sound)
	if settings and not settings.sound_effects:
		return
	played.append(sound)
	played_sound.emit(sound)
	if not is_inside_tree():
		return
	var voice := _voices[_next_voice]
	_next_voice = (_next_voice + 1) % VOICES
	voice.stream = _load(sound, false)
	voice.volume_db = volume_db(sound)
	voice.play()


## How loud `sound` plays, in dB relative to its file.
func volume_db(sound: String) -> float:
	return VOLUME_DB.get(sound, 0.0)


func _music_on() -> bool:
	return settings == null or settings.music


func _on_settings_changed() -> void:
	_update_music()


func _update_music() -> void:
	if not is_node_ready():
		return
	var track := current_music()
	if track == "":
		_music.stop()
		return
	var stream := _load("music_" + track, true)
	if _music.stream != stream or not _music.playing:
		_music.stream = stream
		_music.play()


func _load(file: String, loop: bool) -> AudioStream:
	if not _streams.has(file):
		var stream: AudioStream = load(FOLDER + file + ".wav")
		if loop and stream is AudioStreamWAV:
			var wav := stream as AudioStreamWAV
			wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
			wav.loop_end = int(wav.get_length() * wav.mix_rate)
		_streams[file] = stream
	return _streams[file]
