# Vowelwood

A word board game for iPhone and iPad. Two people can play face to face across
one device, two to four can pass it around, or you can play the computer.

Made with SwiftUI and Liquid Glass. Needs iOS 26 or later. No third-party code.

## Build

Open `Vowelwood.xcodeproj` in Xcode 26 or later, choose your team under
Signing & Capabilities, and run.

## How it's built

The rules know nothing about the screen, and live in their own Swift package:

- `Packages/VowelwoodCore`
  - `Rules`: tiles, the board, and checking and scoring a play.
  - `Dictionary`: the word list, packed as a graph of letters.
  - `Play`: a whole game, with its players and turns.
  - `Search`: finding plays, for the computer and for hints.

The app is grouped by feature:

- `Vowelwood/Game`: `GameModel` holds what the table shows and what players can do.
  `HintModel` looks for suggestions, and `GameStore` saves the game.
- `Vowelwood/Table`, `Board`, `Players`, `Sheets`, `Settings`, `Design`: the views.

Liquid Glass is only used for controls. Color belongs to the board and its tiles; everything else is neutral.

## Test

- `cd Packages/VowelwoodCore && swift test` checks the rules, without a simulator.
- The Vowelwood scheme in Xcode runs the app's unit tests, and UI tests that drag and
  tap tiles on both sides of the table.

Debug builds can start from a fixed game, for example with the launch arguments
`-sample tabletop -turns 16`. See `SampleGames.swift`.

## Tools

- `tools/build_dictionary.py` makes `words.dawg` from the word lists.
- `tools/build_icon.py` draws the app icon. Needs Pillow.

## Word lists

- ENABLE (public domain), plus a few newer words such as QI and ZA.
  Roman numerals and abbreviations are left out; `build_dictionary.py` lists them.
- SCOWL, used to mark everyday words for the Easy and Medium computer.
  Copyright 2000-2011 by Kevin Atkinson. Permission to use, copy, modify, distribute
  and sell these word lists, the associated scripts, the output created from the
  scripts, and its documentation for any purpose is hereby granted without fee,
  provided that the above copyright notice appears in all copies and that both that
  copyright notice and this permission notice appear in supporting documentation.
  Kevin Atkinson makes no representations about the suitability of this array for any
  purpose. It is provided "as is" without express or implied warranty.
