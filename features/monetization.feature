Feature: Monetization with banner ads
  As the developer
  I want to show banner ads outside of gameplay
  So that the game is free to play and still earns money

  # Model: free to play, banner ads only, no in-app purchases.
  # Audience: general (all ages), not directed at children.

  Rule: The game is free with no in-app purchases

    @manual
    Scenario: No purchases are offered
      When the player looks through every screen in the game
      Then no in-app purchases are offered
      And no "Remove Ads" option is shown

  @pending
  Rule: Banner ads appear only on menu screens, never during a level

    Scenario Outline: A banner ad is shown on menu screens
      When the <screen> screen is shown
      Then a banner ad is shown at the bottom of the screen

      Examples:
        | screen         |
        | title          |
        | Level Complete |
        | Game Over      |
        | You Win        |

    Scenario: No ads during a level
      Given a level is in progress
      Then no ad is shown

    Scenario: No ads in settings
      When the settings screen is shown
      Then no ad is shown

    Scenario: Banner ads do not overlap buttons
      When the Game Over screen is shown with a banner ad
      Then the banner ad does not overlap the "Try Again" or "Title" buttons
      And there is clear space between the banner ad and every button

    Scenario: The game works when an ad fails to load
      Given the device is offline
      When the Game Over screen is shown
      Then no banner ad is shown
      And the "Try Again" and "Title" buttons still work

  @pending
  Rule: The web demo has no ads

    Scenario: No ads in the web demo
      Given the game is running in a web browser
      When the Game Over screen is shown
      Then no ad is shown

  Rule: Development builds never show real ads

    @manual
    Scenario: Development builds show test ads
      Given the game is a development build
      When a banner ad is shown
      Then it is a test ad from the ad network
      And it is labeled as a test ad

  Rule: Ads respect privacy rules

    @manual
    Scenario: Players are asked for ad consent where the law requires it
      Given the game is launched for the first time in a region that requires ad consent
      When the title screen is about to be shown
      Then an ad consent prompt is shown first

    @manual
    Scenario: Ads are not personalized without consent
      Given the player declined ad personalization
      When a banner ad is shown
      Then the banner ad is not personalized
