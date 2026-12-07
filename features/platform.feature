Feature: Platforms and orientation
  As a player
  I want to play on my phone, tablet, or in a browser
  So that I can play wherever I am

  @manual
  Scenario Outline: The game runs on each platform
    When the game is launched on <platform>
    Then the title screen is shown

    Examples:
      | platform    |
      | iOS         |
      | Android     |
      | web browser |

  @manual
  Scenario: The game plays in landscape on phones and tablets
    Given the game is running on iOS or Android
    When the player rotates the device to portrait
    Then the game stays in landscape

  Scenario: Mobile browsers ask the player to rotate
    Given the game is running in a mobile web browser
    When the device is held in portrait
    Then a "Rotate your device" message is shown
    And the game is frozen until the device is in landscape

  Scenario: Buttons and the HUD stay clear of notches and rounded corners
    Given the game is running on a phone with a notch or rounded corners
    When a level is shown
    Then the energy meter, ink meter, pearl counter and defense button are inside the safe area
    And the level's background still fills the whole screen

  Scenario: Every screen shows the same amount of the level vertically
    Given two devices with different screen sizes
    When the same level is shown on both
    Then both show the full height of the play area

  Rule: Desktop browsers use the arrow keys in place of touch
    # The mouse only clicks menu buttons. It never controls the squid.

    Scenario Outline: Keyboard controls use the arrow keys
      Given the game is running in a desktop web browser
      When the player <key action>
      Then the squid <result>

      Examples:
        | key action                   | result                   |
        | holds the Up arrow           | moves upward             |
        | holds the Down arrow         | moves downward           |
        | holds the Right arrow        | boosts                   |
        | releases the Right arrow     | returns to normal speed  |
        | presses the Left arrow       | deploys the next defense |

    Scenario: The squid can steer while boosting with the keyboard
      Given the game is running in a desktop web browser
      And the player is holding the Right arrow to boost
      When the player holds the Up arrow
      Then the squid moves upward
      And the squid keeps boosting

    Scenario: The squid can defend while boosting with the keyboard
      Given the game is running in a desktop web browser
      And the player is holding the Right arrow to boost
      When the player presses the Left arrow
      Then the squid deploys the next defense
      And the squid keeps boosting

    Scenario Outline: The mouse does not control the squid
      Given the game is running in a desktop web browser
      And a level is in progress
      When the player <mouse action>
      Then the squid does not move, boost, or deploy a defense

      Examples:
        | mouse action                       |
        | clicks and drags up                |
        | presses and holds the mouse button |
        | double clicks                      |

    @manual
    Scenario: Audio starts after the player's first click
      Given the game is running in a web browser
      When the player clicks "Play"
      Then sound and music are allowed to play
