Feature: Pearls, the cave, and level progression
  As a player
  I want to collect pearls and reach the underwater cave
  So that I can earn a pearl rating and move on to the next level

  Rule: Pearls are collected by touching them

    Scenario: Collecting a pearl
      Given a level with 9 pearls is in progress
      And the squid has collected 2 pearls
      When the squid touches a pearl
      Then the pearl disappears
      And the pearl counter shows "3 / 9"

  Rule: Reaching the cave completes the level
    # The cave is a rock face as tall as the sea with a small mouth. Touching the
    # rock anywhere ends the level; the squid then loops and swims into the mouth.

    Scenario: Entering the cave
      Given a level is in progress
      When the squid enters the underwater cave
      Then the level is complete
      And the Level Complete screen shows the pearl rating

    Scenario: The squid loops into the cave before Level Complete appears
      Given a level is in progress
      When the squid touches the cave rock
      Then the player can no longer control the squid
      And the squid does a loop and swims into the cave mouth
      And the Level Complete screen appears after the squid has disappeared into the cave

  Rule: The pearl rating is the number of full thirds of the level's pearls collected (0 to 3)

    Scenario Outline: Pearl rating
      Given a level with <total> pearls is in progress
      And the squid has collected <collected> pearls
      When the squid enters the underwater cave
      Then the pearl rating is <rating>

      Examples: Level with 9 pearls
        | total | collected | rating |
        | 9     | 0         | 0      |
        | 9     | 2         | 0      |
        | 9     | 3         | 1      |
        | 9     | 5         | 1      |
        | 9     | 6         | 2      |
        | 9     | 8         | 2      |
        | 9     | 9         | 3      |

      Examples: Level with a pearl total that is not a multiple of 3
        | total | collected | rating |
        | 10    | 3         | 0      |
        | 10    | 4         | 1      |
        | 10    | 6         | 1      |
        | 10    | 7         | 2      |
        | 10    | 9         | 2      |
        | 10    | 10        | 3      |

  Rule: There are 10 levels

    Scenario: Moving to the next level
      Given the player has completed level 3
      When the player taps "Next Level"
      Then level 4 starts

    Scenario: Completing the final level
      Given level 10 is in progress
      When the squid enters the underwater cave
      Then the "You Win" screen appears
      And it shows the total number of pearls collected across all 10 levels
      And tapping "Play Again" returns to the title screen

    Scenario: The pearl total counts every level
      Given the squid collected 9 pearls in each of levels 1 to 9
      And the squid has collected 7 pearls in level 10
      When the squid enters the underwater cave in level 10
      Then the "You Win" screen shows 88 pearls collected

  Rule: Progress is not saved

    Scenario: Closing the game resets progress
      Given the player has reached level 5
      When the game is closed and reopened
      Then the title screen appears
      And tapping "Play" starts level 1
