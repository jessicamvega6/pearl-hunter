extends GdUnitTestSuite
## Per-sound volume adjustments in the Audio service.

const AudioScript := preload("res://src/services/audio.gd")


func test_the_pearl_sound_is_a_little_quieter() -> void:
	var audio: Node = auto_free(AudioScript.new())

	assert_float(audio.volume_db("pearl")).is_equal(-4.0)


func test_the_boost_whoosh_is_a_little_quieter() -> void:
	var audio: Node = auto_free(AudioScript.new())

	assert_float(audio.volume_db("whoosh")).is_equal(-4.0)


func test_other_sounds_play_as_recorded() -> void:
	var audio: Node = auto_free(AudioScript.new())

	for sound in AudioScript.SOUND_EFFECTS:
		if sound not in ["pearl", "whoosh"]:
			assert_float(audio.volume_db(sound)).is_equal(0.0)


func test_the_volume_is_applied_when_the_sound_plays() -> void:
	var audio: Node = AudioScript.new()
	add_child(audio)

	audio.play("pearl")

	var voices := audio.find_children("*", "AudioStreamPlayer", false, false)
	var used := voices.filter(func(v: AudioStreamPlayer) -> bool: return v.stream != null)
	assert_int(used.size()).is_equal(1)
	assert_float(used[0].volume_db).is_equal(-4.0)
	audio.queue_free()
