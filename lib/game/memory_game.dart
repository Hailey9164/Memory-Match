import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/card_model.dart';
import '../models/grid_size.dart';
import 'deck_builder.dart';

/// The state of one round: the board of cards and the rules for flipping and
/// matching them.
///
/// It extends [ChangeNotifier], so a screen can listen to it and rebuild
/// whenever a card, the move count, or the win state changes.
class MemoryGame extends ChangeNotifier {
  /// Deals a new round for [size]. With a [seed], the same seed deals the
  /// same board (see `buildDeck`).
  ///
  /// [mismatchDelay] is how long two cards that do not match stay face up
  /// before they flip back, so the player has time to see them.
  MemoryGame(
      this.size, {
        int? seed,
        this.mismatchDelay = const Duration(milliseconds: 800),
      }) : _cards = buildDeck(size, seed: seed);

  final GridSize size;
  final Duration mismatchDelay;
  final List<MemoryCard> _cards;

  // Locally store the best/fewest scores
  static final Map<GridSize, int> _bestTimes = {};
  static final Map<GridSize, int> _fewestMoves = {};

  /// Set while two cards that do not match are waiting to flip back.
  Timer? _mismatchTimer;

  /// Ticks once a second while the round is being played.
  Timer? _clock;

  /// True once the first card has been flipped. Stays true until [restart].
  bool _started = false;

  bool _isPaused = false;

  int _moves = 0;
  int _seconds = 0;

  /// Every card on the board, in board order (left to right, then top to
  /// bottom). The list cannot be changed: use [flip] to change a card.
  List<MemoryCard> get cards => List.unmodifiable(_cards);

  /// The cards that are face up and not yet matched. Matched cards are not
  /// included, because they are finished.
  List<MemoryCard> get faceUpCards => [
    for (final card in _cards)
      if (card.isFaceUp) card,
  ];

  /// True when two cards that do not match are face up, waiting to flip back.
  /// Two cards that do match are turned into matched cards straight away, so
  /// this is only true during the short pause after a mismatch.
  bool get hasTwoFaceUp => faceUpCards.length == 2;

  /// How many moves the player has made. Flipping two cards is one move, and
  /// it counts when the second card is flipped, whether or not they match.
  /// Taps that are ignored do not count.
  int get moves => _moves;

  /// How many seconds the round has taken so far. It stays at 0 until the
  /// first card is flipped, and stops counting when the last pair is matched.
  /// This is the number the score will be based on.
  int get seconds => _seconds;

  /// True while the timer is counting. It is false before the first flip and
  /// after the round is won.
  bool get isTimerRunning => _clock != null;

  /// How many pairs have been matched so far. Compare it with
  /// `size.pairCount` for a progress line such as "1 of 8 pairs found".
  int get pairsFound => _cards.where((card) => card.isMatched).length ~/ 2;

  /// True when every pair has been matched, so the round is over. Use it to
  /// stop the timer and show the win screen.
  bool get isWon => _cards.every((card) => card.isMatched);


  // Checks whether the game is paused
  bool get isPaused => _isPaused;

  /// Whether a tap on the card with this [id] should flip it.
  ///
  /// A card can be flipped only when all of these are true:
  /// - the [id] is on the board,
  /// - two cards are not already waiting to flip back (this is what locks the
  ///   board during the pause after a mismatch),
  /// - the card itself is face down (so a face-up or matched card is ignored).
  ///
  /// When the round is won, every card is matched, so nothing can be flipped.
  bool canFlip(int id) =>
      !_isPaused && id >= 0 && id < _cards.length && !hasTwoFaceUp && _cards[id].isFaceDown;

  /// Flips the card with this [id] face up, if [canFlip] allows it.
  ///
  /// When this is the second card of a turn, the move count goes up by one
  /// and the two cards are checked straight away:
  /// - a matching pair becomes matched and stays face up for the rest of the
  ///   round;
  /// - a mismatched pair stays face up for [mismatchDelay], then flips back.
  ///
  /// Returns true if the card was flipped, and false if the tap was ignored.
  /// Listeners are told once for each card that really flips, and once more
  /// when a mismatched pair flips back.
  bool flip(int id) {
    if (!canFlip(id)) return false;
    _startClock();
    _cards[id] = _cards[id].flipUp();
    if (hasTwoFaceUp) {
      _checkPair();
    }
    // The last match ends the round, so the time stops here.
    if (isWon) {
      _stopClock();
    }
    notifyListeners();
    return true;
  }

  /// Starts the round over on the same grid size: a new shuffled board with
  /// every card face down, and the move count back at zero.
  ///
  /// It works at any point, including in the middle of a game, during the
  /// pause after a mismatch, and after the round is won. The new board is
  /// always a new random one, even if the game was first dealt with a seed.
  void restart() {
    _isPaused = false;

    // Stop a pending flip-back, so it cannot flip cards on the new board.
    _mismatchTimer?.cancel();
    _mismatchTimer = null;

    // The new round starts with the clock at 0, waiting for the first flip.
    _stopClock();
    _started = false;
    _seconds = 0;
    _moves = 0;

    _cards
      ..clear()
      ..addAll(buildDeck(size));
    notifyListeners();
  }

  /// Starts the timer on the first flip of the round. Does nothing after that.
  void _startClock() {
    if (_clock != null) return;
    _started = true;
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      _seconds++;
      notifyListeners();
    });
  }

  void _stopClock() {
    _clock?.cancel();
    _clock = null;
  }

  /// Counts the move and checks the two face-up cards. Called only when
  /// exactly two are face up.
  void _checkPair() {
    _moves++;
    final first = faceUpCards[0];
    final second = faceUpCards[1];
    if (first.matches(second)) {
      _cards[first.id] = first.markMatched();
      _cards[second.id] = second.markMatched();
    } else {
      _mismatchTimer = Timer(mismatchDelay, _flipMismatchBack);
    }
  }

  /// Turns the two mismatched cards face down again.
  void _flipMismatchBack() {
    _mismatchTimer = null;
    for (final card in faceUpCards) {
      _cards[card.id] = card.flipDown();
    }
    notifyListeners();
  }

  @override
  void dispose() {
    // Stop a pending flip-back, so it cannot touch the game after it is gone.
    _mismatchTimer?.cancel();
    _stopClock();
    super.dispose();
  }

  // Pauses the timer
  void pause() {
    _isPaused = true;
    // Stops the timer
    _stopClock();
    _mismatchTimer?.cancel();

    // Flips non-matched cards back down
    // a bug was found where the cards would stay up if 
    // paused before the mismatch timer was done
    if (hasTwoFaceUp) {
      _flipMismatchBack();
    }
    notifyListeners();
  }

  // Resumes the timer
  void resume() {
    _isPaused = false;
    // Continues the timer
    _startClock();
    notifyListeners();
  }

  // Saves score if it's better than previous score
  void saveBestScore() {
    final oldBestTime = _bestTimes[size];
    final oldFewestMoves = _fewestMoves[size];

    // If new score is better, save it
    if (oldBestTime == null || _seconds < oldBestTime) {
      _bestTimes[size] = _seconds;
    }

    if (oldFewestMoves == null || _moves < oldFewestMoves) {
      _fewestMoves[size] = _moves;
    }
  }

  // Gets best time for current size/difficulty
  int? get bestTime {
    return _bestTimes[size];
  }

  // Gets the fewest moves for the current size/difficulty
  int? get fewestMoves {
    return _fewestMoves[size];
  }


}