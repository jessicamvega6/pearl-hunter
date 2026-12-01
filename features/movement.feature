Feature: Squid movement
  As a player
  I want to steer the squid through the water
  So that I can collect pearls, reach the cave, and avoid predators

  Background:
    Given a level is in progress
    And the squid is alive

  Rule: The squid swims forward on its own

    Scenario: Squid swims forward at normal speed without input
      When the player is not touching the screen
      Then the squid swims forward at normal speed
      And the level scrolls to keep the squid on screen

  Rule: Swiping moves the squid up or down
    # The squid follows the finger's vertical drag, so a longer swipe moves it further.

    Scenario: Swipe up moves the squid upward
      Given the squid is in the middle of the play area
      When the player swipes up
      Then the squid moves upward

    Scenario: Swipe down moves the squid downward
      Given the squid is in the middle of the play area
      When the player swipes down
      Then the squid moves downward

    Scenario: Squid cannot leave the top of the play area
      Given the squid is at the top edge of the play area
      When the player swipes up
      Then the squid stays at the top edge of the play area

    Scenario: Squid cannot leave the bottom of the play area
      Given the squid is at the bottom edge of the play area
      When the player swipes down
      Then the squid stays at the bottom edge of the play area

  Rule: A long hold boosts the squid's speed while it has energy
    # A hold only counts if the finger stays within 20 px for the hold time.
    # Otherwise the touch is a swipe, and it stays a swipe until the finger lifts.

    Scenario: A slow swipe does not start a boost
      Given the squid has energy remaining
      When the player touches the screen and drags more than 20 px within 0.3 seconds
      And keeps the finger down for 1 second
      Then the squid moves with the finger
      And the squid does not boost

    Scenario: Holding the screen starts a boost
      Given the squid has energy remaining
      When the player presses and holds the screen for at least 0.3 seconds
      Then the squid swims forward at boost speed
      And a propulsion trail appears behind the squid

    Scenario: Releasing the hold ends the boost
      Given the squid is boosting
      When the player releases the hold
      Then the squid returns to normal speed
      And the propulsion trail disappears

    Scenario: Boosting drains energy
      Given the squid has 100% energy
      When the player boosts for 1 second
      Then the squid has 80% energy

    Scenario: Boost stops when energy runs out
      Given the squid is boosting
      When the squid's energy reaches 0%
      Then the squid returns to normal speed
      And the energy meter flashes

    Scenario: Holding with no energy does not boost
      Given the squid has 0% energy
      When the player presses and holds the screen
      Then the squid keeps swimming at normal speed
      And the energy meter flashes

    Scenario: Player can steer while boosting
      Given the squid is boosting
      When the player drags their held finger upward
      Then the squid moves upward
      And the squid keeps boosting
