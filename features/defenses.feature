Feature: Defensive maneuvers
  As a player
  I want to double tap to defend my squid
  So that I can escape predators

  Background:
    Given a level is in progress
    And the squid is alive

  Rule: A double tap deploys the next defense, alternating between ink and camouflage

    Scenario: The first defense in a level is ink
      Given no defense has been used this level
      And the defense cooldown is ready
      When the player double taps
      Then ink is deployed

    Scenario Outline: Defenses alternate
      Given the last defense used was <last>
      And the defense cooldown is ready
      When the player double taps
      Then <next> is deployed

      Examples:
        | last        | next        |
        | ink         | camouflage  |
        | camouflage  | ink         |

    Scenario: The HUD shows which defense is next
      Given the last defense used was ink
      Then the defense indicator shows the camouflage icon

  Rule: Ink stuns nearby predators

    Scenario: Ink stuns a predator in range
      Given a killer whale is within ink range of the squid
      When ink is deployed
      Then an ink cloud appears around the squid
      And the killer whale stops moving for 3 seconds
      And "?" symbols appear around the killer whale

    Scenario: Ink does not affect predators out of range
      Given a dolphin is outside ink range of the squid
      When ink is deployed
      Then the dolphin keeps moving

    Scenario: A stunned predator cannot eat the squid
      Given a killer whale is stunned by ink
      When the squid touches the killer whale
      Then the squid is not eaten

    Scenario: A stunned predator recovers
      Given a killer whale is stunned by ink
      When 3 seconds pass
      Then the killer whale starts moving again
      And the "?" symbols disappear

    Scenario: Deploying ink uses one ink charge
      Given the squid has 2 of 3 ink charges
      When ink is deployed
      Then the squid has 1 of 3 ink charges

    Scenario: Camouflage is used when ink is next but the squid is out of ink
      Given the squid has 0 of 3 ink charges
      And the next defense is ink
      And the defense cooldown is ready
      When the player double taps
      Then camouflage is deployed

  Rule: Camouflage makes the squid nearly invisible and safe from predators

    Scenario: Deploying camouflage
      When camouflage is deployed
      Then the squid is drawn at 10% opacity
      And the squid cannot be eaten for 3 seconds

    Scenario: A predator touches a camouflaged squid
      Given the squid is camouflaged
      When a killer whale touches the squid
      Then the squid is not eaten

    Scenario: Camouflage wears off
      Given the squid is camouflaged
      When 3 seconds pass
      Then the squid is drawn at full opacity
      And the squid can be eaten again

    Scenario: A camouflaged squid can still collect pearls and eat fish
      Given the squid is camouflaged
      When the squid touches a pearl
      Then the pearl is collected

  Rule: The cooldown doubles when defenses are used within 10 seconds of each other
    # The 10-second window is measured from the previous deployment.
    # With a 3-second base, the cooldown goes 3 -> 6 -> 12, and a 12-second
    # cooldown always ends more than 10 seconds after the previous deployment,
    # so the streak resets by itself. The maximum cooldown is therefore 12 seconds.

    Scenario: The first defense uses the base cooldown
      Given no defense has been used in the last 10 seconds
      When the player deploys a defense
      Then the defense cooldown is 3 seconds

    Scenario Outline: The cooldown escalates with rapid use and resets after a 10-second gap
      Given the previous defense was deployed <gap> seconds ago
      And the previous cooldown was <previous> seconds
      When the player deploys a defense
      Then the defense cooldown is <new> seconds

      Examples:
        | gap | previous | new |
        | 3   | 3        | 6   |
        | 10  | 3        | 6   |
        | 6   | 6        | 12  |
        | 11  | 3        | 3   |
        | 12  | 12       | 3   |

    Scenario: A double tap during the cooldown does nothing
      Given the defense cooldown has 2 seconds remaining
      When the player double taps
      Then no defense is deployed
      And the defense indicator shakes

    Scenario: The HUD shows the remaining cooldown
      Given the defense cooldown has 2 seconds remaining
      Then the defense indicator shows a timer that fills as the cooldown ends
