Feature: Defensive maneuvers
  As a player
  I want to tap a defense button to defend my squid
  So that I can escape predators

  Background:
    Given a level is in progress
    And the squid is alive

  Rule: Tapping the defense button deploys the next defense, alternating between ink and camouflage

    Scenario: The first defense in a level is ink
      Given no defense has been used this level
      And the defense cooldown is ready
      When the player taps the defense button
      Then ink is deployed

    Scenario Outline: Defenses alternate
      Given the last defense used was <last>
      And the defense cooldown is ready
      When the player taps the defense button
      Then <next> is deployed

      Examples:
        | last        | next        |
        | ink         | camouflage  |
        | camouflage  | ink         |

    Scenario: The HUD shows which defense is next
      Given the last defense used was ink
      Then the defense button shows the camouflage icon

  Rule: On touch screens the defense button sits on the side of the player's chosen hand
    # The player picks left or right handed on first launch (see screens_and_settings.feature).

    Scenario Outline: The defense button follows the player's hand
      Given the game is running on a touch screen
      And the player chose <hand> handed
      When a level starts
      Then the defense button is in the bottom <button side> corner
      And the energy and ink meters are in the bottom <meter side> corner

      Examples:
        | hand  | button side | meter side |
        | right | right       | left       |
        | left  | left        | right      |

    Scenario: Holding the defense button does not boost
      Given the game is running on a touch screen
      And the squid has energy remaining
      When the player presses and holds the defense button
      Then the squid keeps swimming at normal speed

    Scenario: The squid can defend while boosting on a touch screen
      Given the game is running on a touch screen
      And the player is holding the screen to boost
      And the defense cooldown is ready
      When the player taps the defense button with another finger
      Then the next defense is deployed
      And the squid keeps boosting

    Scenario: On desktop the defense button shows the Left arrow key
      Given the game is running in a desktop web browser
      When a level starts
      Then the defense button shows a Left arrow key hint
      And clicking it does not deploy a defense

  Rule: Ink stuns nearby predators
    # The ink cloud stays where it was squirted for 3 seconds. Each cloud stuns
    # a predator once: when ink is deployed, or when the predator swims into it.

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

    Scenario: A predator that swims into the ink cloud is stunned
      Given ink was deployed 1 second ago
      And a shark was outside the ink cloud when the ink was deployed
      When the shark swims into the ink cloud
      Then the shark stops moving for 3 seconds
      And "?" symbols appear around the shark

    Scenario: The ink cloud fades
      Given ink was deployed
      When 3 seconds pass
      Then the ink cloud is gone
      And a shark can swim through that spot without being stunned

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
      When the player taps the defense button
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

    Scenario: Tapping the defense button during the cooldown does nothing
      Given the defense cooldown has 2 seconds remaining
      When the player taps the defense button
      Then no defense is deployed
      And the defense button shakes

    Scenario: The HUD shows the remaining cooldown
      Given the defense cooldown has 2 seconds remaining
      Then the defense button shows a timer that fills as the cooldown ends
