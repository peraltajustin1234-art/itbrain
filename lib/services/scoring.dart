/// 100 points for a correct answer plus up to 50 for speed.
/// A wrong answer or a timeout scores 0.
int scoreAnswer({
  required bool correct,
  required int secondsLeft,
  int timeLimit = 15,
}) {
  if (!correct) return 0;
  return 100 + (50 * secondsLeft / timeLimit).round();
}