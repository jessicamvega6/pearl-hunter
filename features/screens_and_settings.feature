Feature: Screens and settings
  As a player
  I want clear screens and simple settings
  So that I can start playing quickly and control sound and vibration

  Rule: Title screen

    Scenario: The game opens on the title screen
      When the game is launched
      Then the title "Pearl Hunter" is shown
      And a "Play" button is shown
      And a "Settings" button is shown

    Scenario: Starting the game
      Given the title screen is shown
      When the player taps "Play"
      Then the intro plays
      And level 1 starts after the intro

  Rule: Touch screen players choose their hand on first launch

    Scenario: The first launch asks which hand the player uses
      Given the game is launched for the first time on a touch screen
      When any ad consent prompt has been answered
      Then a screen asks "Which hand do you tap with?"
      And a "Left" button and a "Right" button are shown
      And the title screen appears after the player picks one

    Scenario: The hand choice is remembered
      Given the player chose left handed
      When the game is closed and reopened
      Then the hand question is not shown
      And the defense button is in the bottom left corner during levels

    Scenario: Desktop browsers do not ask which hand
      Given the game is launched for the first time in a desktop web browser
      Then the hand question is not shown
      And the title screen is shown

  Rule: There is no pause

    Scenario: No pause button during play
      Given a level is in progress
      Then no pause button is shown

    Scenario: Leaving the app freezes the game
      Given a level is in progress
      When the game moves to the background or the browser tab is hidden
      Then the game freezes
      And when the player returns, a "Tap to continue" overlay is shown
      And tapping it resumes the level after a 3-2-1 countdown

  Rule: Game over

    Scenario: The Game Over screen appears when the squid dies
      Given the squid has been eaten
      When the death animation ends
      Then the Game Over screen is shown
      And a "Try Again" button is shown
      And a "Title" button is shown

    Scenario: Trying again starts over from level 1
      Given the Game Over screen is shown for level 4
      When the player taps "Try Again"
      Then level 1 starts without the intro
      And the pearl total is reset to 0

    Scenario: Returning to the title from Game Over
      Given the Game Over screen is shown
      When the player taps "Title"
      Then the title screen is shown

  Rule: Settings control music, sound effects, and haptic feedback

    Scenario: Opening settings
      Given the title screen is shown
      When the player taps "Settings"
      Then a "Music" on/off toggle is shown
      And a "Sound Effects" on/off toggle is shown
      And a "Haptics" on/off toggle is shown
      And a "Defense button" Left/Right choice is shown on touch screens

    Scenario: All settings are on by default
      Given the player has never changed the settings
      When the player opens settings
      Then "Music" is on
      And "Sound Effects" is on
      And "Haptics" is on

    Scenario: Turning music off
      Given music is playing
      When the player turns "Music" off
      Then the music stops

    Scenario: Turning sound effects off
      Given "Sound Effects" is on
      When the player turns "Sound Effects" off
      Then the "Sound Effects" toggle shows off
      And no sound effects play from then on

    Scenario: The haptics toggle is hidden where vibration is not supported
      Given the game is running on a device without vibration support
      When the player opens settings
      Then the "Haptics" toggle is not shown

    Scenario Outline: Settings are remembered between sessions
      Given the player turned "<setting>" off
      When the game is closed and reopened
      Then "<setting>" is still off

      Examples:
        | setting       |
        | Music         |
        | Sound Effects |
        | Haptics       |

    Scenario: Changing hands in settings moves the defense button
      Given the game is running on a touch screen
      And the player chose right handed
      When the player sets "Defense button" to Left in settings
      Then the defense button is in the bottom left corner during levels
