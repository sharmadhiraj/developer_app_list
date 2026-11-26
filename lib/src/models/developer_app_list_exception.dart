/// Thrown when a store cannot be reached, returns an error, or has an unexpected layout.
class DeveloperAppListException implements Exception {
  /// What went wrong, in a sentence.
  final String message;

  /// Creates a [DeveloperAppListException] with the given [message].
  const DeveloperAppListException(this.message);

  @override
  String toString() => "DeveloperAppListException: $message";
}
