Feature: Audio and haptic feedback
  As a player
  I want sound and vibration feedback
  So that the game feels responsive

  Rule: Music

    Scenario: Title music plays
      Given "Music" is on
      When the title screen is shown
      Then the title music plays

    Scenario: Level music plays
      Given "Music" is on
      When a level starts
      Then the level music plays

    Scenario Outline: The music turns tense as the squid goes deeper
      When level <level> starts
      Then the <mood> level music plays

      Examples:
        | level | mood    |
        | 1     | playful |
        | 4     | playful |
        | 5     | tense   |
        | 10    | tense   |

    Scenario: No music when music is off
      Given "Music" is off
      When a level starts
      Then no music plays

  Rule: Sound effects

    Scenario Outline: Sound effects play for game events
      Given "Sound Effects" is on
      When <event>
      Then the <sound> sound effect plays

      Examples:
        | event                                              | sound          |
        | the squid collects a pearl                         | pearl          |
        | the squid eats a fish                              | gulp           |
        | the squid starts boosting                          | whoosh         |
        | ink is deployed                                    | ink splash     |
        | camouflage is deployed                             | shimmer        |
        | the player taps the defense button during cooldown | denied         |
        | the squid is eaten                                 | chomp          |
        | the squid enters the cave                          | level complete |
        | the chomp of being eaten has finished              | game over      |

    Scenario: The music stops for the game over sound
      # Caught in the fishing net there's no chomp: the music stops when the
      # squid is caught, and the game over sound plays when Game Over appears.
      Given "Music" is on
      And the level music is playing
      When the squid is eaten
      Then the level music stops just before the chomp
      And the game over sound effect plays right after the chomp

    Scenario: The music stops for the cave
      Given "Music" is on
      And the level music is playing
      When the squid touches the cave
      Then the level music stops just before the level complete sound
      And the squid's loop into the cave plays without music
      And the music starts again when the next level starts

    Scenario: Sound effects still play when only music is off
      Given "Music" is off
      And "Sound Effects" is on
      When the squid collects a pearl
      Then the pearl sound effect plays

    Scenario: No sound effects when sound effects are off
      Given "Sound Effects" is off
      When the squid collects a pearl
      Then no sound effect plays

    Scenario: Music still plays when only sound effects are off
      Given "Music" is on
      And "Sound Effects" is off
      When a level starts
      Then the level music plays

  Rule: Haptic feedback

    Scenario Outline: The device vibrates for key events
      Given "Haptics" is on
      When <event>
      Then the device gives a <pattern> vibration

      Examples:
        | event                                              | pattern      |
        | a defense is deployed                              | light        |
        | the player taps the defense button during cooldown | double pulse |
        | the squid is eaten                                 | heavy        |
        | the squid enters the cave                          | success      |

    Scenario: No vibration when haptics are off
      Given "Haptics" is off
      When the squid is eaten
      Then the device does not vibrate
