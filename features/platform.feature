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

  Scenario: Every screen shows the same amount of the level vertically
    Given two devices with different screen sizes
    When the same level is shown on both
    Then both show the full height of the play area

  Rule: Desktop browsers support mouse and keyboard in place of touch

    Scenario Outline: Mouse controls
      Given the game is running in a desktop web browser
      When the player <mouse action>
      Then the squid <result>

      Examples:
        | mouse action                       | result                    |
        | clicks and drags up                | moves upward              |
        | clicks and drags down              | moves downward            |
        | presses and holds the mouse button | boosts                    |
        | double clicks                      | deploys the next defense  |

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

    Scenario: Keyboard and mouse can be used together
      Given the game is running in a desktop web browser
      And the player is holding the Right arrow to boost
      When the player double clicks
      Then the squid deploys the next defense
      And the squid keeps boosting

    @manual
    Scenario: Audio starts after the player's first click
      Given the game is running in a web browser
      When the player clicks "Play"
      Then sound and music are allowed to play
