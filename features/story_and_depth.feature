Feature: Story intro and ocean depth
  As a player
  I want to see why my squid is on the run and feel it going deeper
  So that the 10 levels feel like one journey from the surface to the deep

  Rule: The intro teaches the controls while the squid escapes a fishing net

    Scenario: The intro starts with the squid caught in a net
      Given the title screen is shown
      When the player taps "Play"
      Then the squid is shown caught in a fishing boat's net at the ocean surface
      And a prompt says "Swipe up and down to wriggle"

    Scenario: The intro waits for the player to try each control
      Given the intro is showing a prompt
      When the player has not done what the prompt says
      Then the intro does not move on to the next step

    Scenario Outline: Each control loosens the net
      Given the intro is showing the prompt "<prompt>"
      When the player <gesture>
      Then the squid <animation>
      And the intro moves on to <next step>

      Examples:
        | prompt                              | gesture                  | animation                           | next step                                  |
        | Swipe up and down to wriggle        | swipes up and swipes down | wriggles and the net loosens       | the prompt "Hold to push forward"          |
        | Hold to push forward                | holds the screen         | pushes against the net and it tears | the prompt "Double tap to squirt ink"      |
        | Double tap to squirt ink            | double taps              | squirts ink and breaks free         | level 1                                    |

    Scenario: The intro shows mouse and keyboard prompts on desktop
      Given the game is running in a desktop web browser
      When the intro shows the prompt for boosting
      Then the prompt says "Hold the mouse button or the Right arrow to push forward"

    Scenario: The player can skip the intro
      Given the intro is playing
      When the player taps the "Skip" button
      Then the intro ends
      And level 1 starts

    Scenario: "Try Again" does not replay the intro
      Given the Game Over screen is shown
      When the player taps "Try Again"
      Then level 1 starts without the intro

  Rule: Each level is deeper than the one before

    Scenario Outline: What the player sees at each depth
      When level <level> starts
      Then the level is <depth>
      And the sky is <sky>

      Examples:
        | level | depth                             | sky                |
        | 1     | at the ocean surface              | in view            |
        | 2     | just below the surface            | in view            |
        | 3     | deeper below the surface          | barely in frame    |
        | 4     | completely underwater             | not shown          |
        | 5     | completely underwater             | not shown          |
        | 6     | completely underwater             | not shown          |
        | 7     | completely underwater             | not shown          |
        | 8     | completely underwater             | not shown          |
        | 9     | completely underwater             | not shown          |
        | 10    | completely underwater             | not shown          |

    Scenario Outline: The water gets darker as the squid goes deeper
      When level <deeper> starts
      Then the water is darker than in level <shallower>

      Examples:
        | shallower | deeper |
        | 1         | 2      |
        | 4         | 5      |
        | 9         | 10     |

    Scenario: The squid stays in the water
      Given level 1 is in progress
      And the squid is at the water's surface
      When the player swipes up
      Then the squid stays at the water's surface
