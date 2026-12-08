# Memory Match

A mobile memory card game. Flip two cards at a time, find every matching pair, and beat your best time and move count.

Built by team **Memory Match** for our mobile app development class.

## Features

- **Classic matching gameplay:** flip two cards per turn. Matches stay face up, and mismatches flip back.
- **Three difficulty levels:** larger grids mean more pairs to find.
- **Timer-based score:** a faster finish earns a higher score, and harder levels earn a higher multiplier.
- **Move counter:** every pair of flips counts as one move.
- **Shuffle from our Klondike game:** card order is randomized with the shuffle routine from our earlier Klondike solitaire project.
## Difficulty levels

| Level  | Grid (columns × rows) | Cards | Pairs |
| ------ | --------------------- | ----- | ----- |
| Easy   | 3 × 4                 | 12    | 6     |
| Medium | 4 × 4                 | 16    | 8     |
| Hard   | 4 × 6                 | 24    | 12    |

## How to play

1. Choose a difficulty from the menu.
2. Tap a card to flip it. The timer starts on your first flip.
3. Tap a second card. If the two match, they stay face up. If not, they flip back.
4. Keep going until every pair is matched.
5. The win screen shows your time, moves, and score.

## Project structure

> Update to match the actual folders.

| Part | Job |
| ---- | --- |
| Card model | Holds each card's pair ID and state (face down, face up, matched) |
| Game logic | Builds and shuffles the deck, checks matches, counts moves, detects a win |
| Shuffle | Randomizes card order, reused from the Klondike project |
| Timer and score | Tracks elapsed time and turns it into a score |
| Screens | Difficulty menu, game board, and win screen |

## Team

- Hailey Campbell
- Ashley Battung

## Build checklist

Work top to bottom: each phase depends on the one before it. When a task is done and checked by a teammate, tick the box and add your initials.

### Phase 1: Setup

- [x] Create the project and push it to the shared GitHub repo (initials: HC)
- [X] Turn the UI sketches into wireframes for the menu, board, and win screen (initials: HC)
- [X] Create card designs: face down, face up, and matched (initials: HC)

### Phase 2: Game logic

- [X] Build the card model (pair ID, and state: face down, face up, or matched) (initials: HC)
- [X] Find the shuffle from the Klondike project and adapt it to shuffle a list of cards (initials: HC)
- [X] Write the deck builder: given a grid size, create the pairs and shuffle them (initials: HC)
- [X] Add flip logic: a tapped card turns face up, and only two can be face up at a time (initials: HC)
- [X] Add match logic: a matching pair stays face up, and a mismatch flips back after a short pause (initials: HC)
- [X] Lock taps while two cards are being compared (initials: HC)
- [X] Add the move counter (two flips = one move) (initials: HC)
- [X] Add win detection (every pair matched) (initials: HC)

### Phase 3: Game board screen

- [X] Lay out the card grid so it fits the screen for any grid size (initials: AB)
- [X] Show the three card looks: face down, face up, and matched (initials: AB)
- [X] Connect the board to the game logic so taps flip real cards (initials: AB)
- [X] Milestone: a full Medium (4 × 4) game can be played to the end (initials: AB)

### Phase 4: Difficulty and navigation

- [X] Build the difficulty menu with Easy, Medium, and Hard (initials: HC)
- [X] Add the Easy (3 × 4) and Hard (4 × 6) grids (initials: HC)
- [X] Add Restart and Menu buttons to the board (initials: HC)
- [X] Connect navigation: menu to board, board back to menu (initials: HC)

### Phase 5: Timer, score, and win screen 

- [X] Add the timer: starts on the first flip and stops on the last match (initials: HC)
- [X] Show the time and move count at the top of the board (initials: HC)
- [X] Write the score formula: faster time scores higher, with a multiplier per difficulty (initials: HC)
- [X] Build the win screen showing time, moves, and score (initials: HC)
- [X] Add Play again and Change difficulty buttons to the win screen (initials: HC)
- [X] Milestone: a player can go from menu to board to win screen on all three levels (initials: HC)

### Phase 6: Core testing checkpoint 

- [X] Play through Easy, Medium, and Hard on an emulator and fix any bugs (initials: HC)
- [X] Try edge cases: tapping very fast, tapping the same card twice, leaving the app mid-game, rotating the phone (initials: AB)

### Phase 7: Extra features 

- [X] Add a pause button that also pauses the timer (initials: AB)
- [X] Add selectable card themes (animals, shapes, colors) with a way to choose one (initials: AB)
- [X] Save the best time and fewest moves for each difficulty on the device, and show them in the menu or on the win screen (initials: AB)
- [X] On the you win screen add an option to change the theme (initials: HC)
- [X] On pause screen add: restart, change difficulty, change theme (initials: AB)

### Phase 8: Final testing and polish 

- [X] Test every level and every extra feature on a real phone (initials: AB)
- [X] Fix remaining bugs (initials: AB)
- [X] Pause timer when you leave the app (initials: AB)
- [X] Playtest and tune the score formula so it feels fair (initials: AB)
- [X] Polish spacing, colors, and text on every screen (initials: AB)
