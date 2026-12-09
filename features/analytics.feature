Feature: Analytics
  As the game's maker
  I want to know how many new players open the game and how often each one plays
  So that I can see whether people come back

  # Events go to PostHog. Each device gets a random anonymous ID, saved on the
  # device, and nothing else about the player is sent: no name, no email and
  # no advertising ID. A "play" is a dive started: Play on the title screen,
  # or Try Again after Game Over.

  Scenario: A new player is counted the first time the game opens
    Given the game has never been opened on this device
    When the game opens
    Then a new anonymous player ID is saved on the device
    And a "first_open" event is sent with that ID
    And an "app_opened" event is sent with that ID

  Scenario: A returning player keeps the same anonymous ID
    Given the game has been opened on this device before
    When the game opens again
    Then the same anonymous player ID is used
    And an "app_opened" event is sent
    But no "first_open" event is sent

  Scenario Outline: Each dive started counts as a play
    Given the player is on the <screen>
    When the player taps "<button>"
    Then a "dive_started" event is sent

    Examples:
      | screen           | button    |
      | title screen     | Play      |
      | Game Over screen | Try Again |

  Scenario: Each level started is recorded with its number
    Given a dive is in progress on level 1
    When the player taps "Next Level"
    Then a "level_started" event is sent for level 2

  Scenario: Events carry no personal information
    When any event is sent
    Then it holds only the anonymous player ID, the platform, the game version and the event's own details

  Scenario: Nothing is sent when analytics are turned off
    Given no PostHog key is set, or the game is a debug build
    When the game opens and the player starts a dive
    Then no events are sent
    And the game plays as normal

  @manual
  Scenario Outline: Events reach PostHog from each platform
    Given a release build with the PostHog key set
    When the game is opened and a dive is started on <platform>
    Then PostHog shows the "first_open", "app_opened" and "dive_started" events

    Examples:
      | platform    |
      | iOS         |
      | Android     |
      | web browser |

  @manual
  Scenario: The game plays normally offline
    Given a release build with the PostHog key set
    And the device has no internet connection
    When the player opens the game and starts a dive
    Then the game plays as normal
