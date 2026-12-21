import '../../models/puzzle_model.dart';

/// Stars for time and helps used (plan: "stars for time and hints used; no
/// lives and no pressure"). Always at least one star for finishing.
///
///  * start with 3 stars
///  * -1 if the time is over the level's target time
///  * -1 if any hint was used
///  * -1 if the preview was opened more than 3 times
class PuzzleScoringManager {
  static int stars({
    required Difficulty difficulty,
    required int timeMs,
    required int hintsUsed,
    required int previewsUsed,
  }) {
    var s = 3;
    if (timeMs > difficulty.targetSeconds * 1000) s--;
    if (hintsUsed > 0) s--;
    if (previewsUsed > 3) s--;
    return s.clamp(1, 3);
  }

  static String explain(Difficulty d) =>
      '3 stars: finish within ${d.targetSeconds ~/ 60} min, no hints, max 3 previews.';
}
