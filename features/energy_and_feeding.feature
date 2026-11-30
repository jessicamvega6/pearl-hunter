Feature: Energy, ink, and eating fish
  As a player
  I want to eat small fish
  So that I can refuel my squid's boost energy and ink

  Background:
    Given a level is in progress
    And the squid is alive

  Scenario: Squid starts every level with full energy and ink
    When a new level starts
    Then the squid has 100% energy
    And the squid has 3 of 3 ink charges

  Scenario: The HUD shows energy and ink
    Then the HUD shows an energy meter
    And the HUD shows the number of ink charges

  Scenario: Eating a fish restores energy
    Given the squid has 50% energy
    When the squid touches a small fish
    Then the fish is eaten and disappears
    And the squid has 75% energy

  Scenario: Energy cannot go above 100%
    Given the squid has 90% energy
    When the squid eats a small fish
    Then the squid has 100% energy

  Scenario: Eating a fish restores one ink charge
    Given the squid has 1 of 3 ink charges
    When the squid eats a small fish
    Then the squid has 2 of 3 ink charges

  Scenario: Ink cannot go above the maximum
    Given the squid has 3 of 3 ink charges
    When the squid eats a small fish
    Then the squid has 3 of 3 ink charges
