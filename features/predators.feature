Feature: Predators
  As a player
  I want each level to bring its own predators
  So that the game changes and gets harder as the squid goes deeper

  Background:
    Given a level is in progress
    And the squid is alive

  Rule: Each level has its own set of predators
    # Sea birds appear on every level that shows sky (levels 1 to 5).

    Scenario Outline: Predators by level
      When level <level> starts
      Then the only predators in the level are <predators>

      Examples:
        | level | predators                                 |
        | 1     | sea birds                                 |
        | 2     | sea birds, dolphins                       |
        | 3     | sea birds, dolphins, seals                |
        | 4     | sea birds, seals, sharks                  |
        | 5     | sea birds, sharks                         |
        | 6     | sharks, killer whales                     |
        | 7     | sharks, killer whales                     |
        | 8     | sharks, killer whales                     |
        | 9     | sharks, killer whales                     |
        | 10    | sharks, killer whales, the fishing net    |

  Rule: Predators have different speeds

    # Slowest to fastest: killer whale < shark < dolphin = seal < sea bird.
    # The fishing net sinks slowly, at half the squid's normal speed.
    # Actual speeds are placeholders in OPEN_QUESTIONS.md.

    Scenario Outline: Predator speeds compare as designed
      Then the <slower> moves slower than the <faster>

      Examples:
        | slower       | faster       |
        | killer whale | shark        |
        | shark        | dolphin      |
        | shark        | seal         |
        | dolphin      | sea bird     |
        | seal         | sea bird     |

    Scenario: Dolphins and seals move at the same speed
      Then the dolphin and the seal move at the same speed

    Scenario: The fishing net falls at half the squid's speed
      Then the fishing net falls at half the squid's normal speed

  Rule: Sea creatures chase a visible squid within sight range

    Scenario Outline: Sea creatures hunt a visible squid
      Given a <predator> is on screen
      And the squid is not camouflaged
      When the squid comes within the <predator>'s sight range
      Then the <predator> swims toward the squid

      Examples:
        | predator     |
        | killer whale |
        | shark        |
        | dolphin      |
        | seal         |

    Scenario: Predators do not hunt a camouflaged squid
      Given a dolphin is on screen
      And the squid is camouflaged
      When the squid comes within the dolphin's sight range
      Then the dolphin does not swim toward the squid

    Scenario: Killer whales have the largest body
      Given a killer whale is on screen
      Then the killer whale's body is larger than any other predator's
      And the squid is eaten if it touches any part of the killer whale's body

  Rule: Sea birds swoop in groups from the sky and only reach the top third of the sea
    # Measured from the waterline down to the bottom of the screen, so it works
    # whatever share of the screen the sky takes up on that level.
    # "Where the squid was" is its spot on screen: the squid always sits at the
    # same place across the screen, so it dodges a dive by moving up or down.

    Scenario Outline: Sea birds appear on every level with sky
      When level <level> starts
      Then sea birds <appear>

      Examples:
        | level | appear            |
        | 1     | appear            |
        | 5     | appear            |
        | 6     | do not appear     |

    Scenario: Sea birds arrive in a group
      When sea birds appear
      Then they arrive as a group of 5 to 8 birds

    Scenario: A sea bird dives toward the squid
      Given a group of sea birds is in the sky
      And the squid is in the top third of the sea
      When a sea bird starts its dive
      Then it dives toward where the squid was when the dive began

    Scenario: Sea birds cannot reach below the top third of the sea
      Given the squid is below the top third of the sea
      When a group of sea birds dives
      Then no sea bird goes deeper than one third of the way from the waterline to the bottom of the screen
      And the squid is safe from the sea birds

    Scenario: Sea birds do not chase the squid
      Given a sea bird has finished its dive
      Then the sea bird flies back up into the sky

    Scenario: Camouflage protects the squid from sea birds
      Given a sea bird is diving at the squid
      And the squid is camouflaged
      When the sea bird reaches the squid
      Then the squid is not eaten

    Scenario: Ink stuns a diving sea bird
      Given a sea bird is diving within ink range of the squid
      When ink is deployed
      Then the sea bird stops moving for 3 seconds
      And "?" symbols appear around the sea bird

    Scenario: A stunned sea bird gives up its dive
      # The stunned bird stays put while the squid swims on, so by the time
      # the stun wears off it's far behind. It must not chase the squid.
      Given a sea bird was stunned by ink while diving at the squid
      When the stun wears off
      Then the sea bird flies straight back up into the sky
      And it never goes below the waterline again

  Rule: The fishing net on level 10 cannot be stopped by any defense

    Scenario: The fishing net drops from above without warning
      Given level 10 is in progress
      When the fishing net drops
      Then it falls through the water across part of the level
      And no shadow or warning is shown before it drops

    Scenario Outline: No defense protects the squid from the fishing net
      Given the squid is <state>
      When the fishing net falls on the squid
      Then the squid is caught

      Examples:
        | state                       |
        | camouflaged                 |
        | inside its own ink cloud    |
        | boosting                    |

    Scenario: Ink does not stop the fishing net
      Given the fishing net is falling within ink range of the squid
      When ink is deployed
      Then the fishing net keeps falling

    Scenario: Being caught in the fishing net ends the game
      When the squid is caught in the fishing net
      Then the squid is shown tangled in the net
      And no blue blood is shown
      And the player can no longer control the squid
      And the net is reeled up past every level to the same fishing boat from the intro
      And the Game Over screen appears

  Rule: Caught in the net, the squid is reeled up past every level to the boat
    # About half a second per level, through the water of levels 10 to 1,
    # deepest first, past each level's scenery while its predators watch it
    # go by. Then the net is
    # hauled up on the intro boat's crane and Game Over appears. Seeing it on
    # every loss could get tiring, so a tap skips it.

    Scenario: The net is reeled up through every level
      Given the squid is caught in the fishing net
      When the net is reeled up
      Then it passes levels 10 to 1 in turn, each in that level's water colours
      And it takes about half a second to pass each level
      And it comes up beside the fishing boat from the intro, by the lighthouse headland
      And the net is hauled up on the boat's crane with the squid in it
      And then the Game Over screen appears

    Scenario Outline: Each level's sea predators watch the squid go by
      Given the squid is caught in the fishing net
      When the net passes level <level>
      Then <predators> wait at the sides and turn to watch the net go by

      Examples:
        | level | predators                |
        | 9     | sharks and killer whales |
        | 5     | sharks                   |
        | 4     | seals and sharks         |
        | 3     | dolphins and seals       |
        | 2     | dolphins                 |

    Scenario: Each level's scenery goes by
      Given the squid is caught in the fishing net
      When the net passes a level
      Then small clumps of that level's seaweed go by at the sides, with bubbles rising from them
      And that level's fish swim across and its pearls glint
      And glowing specks drift in the water from level 7 down

    Scenario: Sea birds circle the boat as the net comes up
      Given the squid is caught in the fishing net
      When the net reaches the surface
      Then sea birds circle above the boat

    Scenario: Tapping skips to Game Over
      Given the squid is caught in the fishing net
      And the net is being reeled up
      When the player taps the screen or presses a key
      Then the Game Over screen appears straight away

  Rule: Being eaten ends the game

    Scenario: The squid is eaten by a predator
      Given the squid is not camouflaged
      And a killer whale is not stunned
      When the killer whale touches the squid
      Then the squid is eaten
      And a cloud of blue blood is shown
      And the player can no longer control the squid
      And the Game Over screen appears after the death animation

  Rule: The death effect stays free of gore so the game fits a general all-ages rating

    Scenario: The blue blood clouds the water and disperses
      When the squid is eaten
      Then a cloud of blue blood spreads out from where the squid was
      And it drifts and thins out the way blood does in water
      And it has faded away within 3 seconds
      And its blue is not used anywhere else in the game
      And no realistic gore, body parts, or pools of blood are shown
