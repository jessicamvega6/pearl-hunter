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
        | prompt                           | gesture                   | animation                           | next step                                     |
        | Swipe up and down to wriggle     | swipes up and swipes down | wriggles and the net loosens        | the prompt "Hold to push forward"             |
        | Hold to push forward             | holds the screen          | pushes against the net and it tears | the prompt "Tap the ink button to squirt ink" |
        | Tap the ink button to squirt ink | taps the ink button       | squirts ink and breaks free         | level 1                                       |

    Scenario Outline: The intro shows arrow key prompts on desktop
      Given the game is running in a desktop web browser
      When the intro reaches the <step> step
      Then the prompt says "<prompt>"

      Examples:
        | step         | prompt                               |
        | wriggle      | Press Up and Down to wriggle         |
        | push forward | Hold the Right arrow to push forward |
        | squirt ink   | Press the Left arrow to squirt ink   |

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

    Scenario Outline: How much sky each level shows
      # Level 1 is half sky. Levels 2 to 4 each show 90% of the sky of the level
      # before. Level 5 shows a thin strip, and from level 6 on there is no sky.
      When level <level> starts
      Then the sky fills the top <sky> of the screen
      And the sea fills the rest

      Examples:
        | level | sky    |
        | 1     | 50%    |
        | 2     | 45%    |
        | 3     | 40.5%  |
        | 4     | 36.45% |
        | 5     | 5%     |
        | 6     | 0%     |
        | 7     | 0%     |
        | 8     | 0%     |
        | 9     | 0%     |
        | 10    | 0%     |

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
