// What the UI receives when something fails.
// It only carries a friendly message, never technical details.
class Failure {
  final String message;

  const Failure(this.message);

  @override
  String toString() => message;
}