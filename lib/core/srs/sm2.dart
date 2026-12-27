class SrsState {
  final double easeFactor;
  final int intervalDays;
  final int repetitions;
  final DateTime nextReviewAt;

  const SrsState({
    required this.easeFactor,
    required this.intervalDays,
    required this.repetitions,
    required this.nextReviewAt,
  });

  factory SrsState.initial() => SrsState(
        easeFactor: 2.5,
        intervalDays: 0,
        repetitions: 0,
        nextReviewAt: DateTime.now(),
      );
}

class ErrorEntry {
  final String itemId;
  final String category; // artikel, word_order, case, verb_prep, tense
  final String userInput;
  final String correctOutput;
  final String explanationAr;
  final int consecutiveCorrect;
  final bool resolved;

  const ErrorEntry({
    required this.itemId,
    required this.category,
    required this.userInput,
    required this.correctOutput,
    required this.explanationAr,
    this.consecutiveCorrect = 0,
    this.resolved = false,
  });

  ErrorEntry recordResult(bool isCorrect) {
    if (!isCorrect) {
      return ErrorEntry(
        itemId: itemId,
        category: category,
        userInput: userInput,
        correctOutput: correctOutput,
        explanationAr: explanationAr,
        consecutiveCorrect: 0,
        resolved: false,
      );
    }
    final nextStreak = consecutiveCorrect + 1;
    return ErrorEntry(
      itemId: itemId,
      category: category,
      userInput: userInput,
      correctOutput: correctOutput,
      explanationAr: explanationAr,
      consecutiveCorrect: nextStreak,
      resolved: nextStreak >= 2,
    );
  }
}

class Sm2Engine {
  /// quality: 0 (نسيان تام) إلى 5 (إتقان فوري)
  static SrsState review(SrsState current, int quality) {
    final q = quality.clamp(0, 5);

    if (q < 3) {
      return SrsState(
        easeFactor: (current.easeFactor - 0.2).clamp(1.3, 3.0),
        intervalDays: 1,
        repetitions: 0,
        nextReviewAt: DateTime.now().add(const Duration(days: 1)),
      );
    }

    int nextReps = current.repetitions + 1;
    int nextInterval;
    if (nextReps == 1) {
      nextInterval = 1;
    } else if (nextReps == 2) {
      nextInterval = 6;
    } else {
      nextInterval = (current.intervalDays * current.easeFactor).round();
    }

    final nextEase = (current.easeFactor +
            (0.1 - (5 - q) * (0.08 + (5 - q) * 0.02)))
        .clamp(1.3, 3.0);

    return SrsState(
      easeFactor: nextEase,
      intervalDays: nextInterval,
      repetitions: nextReps,
      nextReviewAt: DateTime.now().add(Duration(days: nextInterval)),
    );
  }
}
