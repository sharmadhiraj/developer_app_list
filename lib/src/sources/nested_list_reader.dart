/// Reads values from decoded JSON by index path, returning null instead of throwing.
extension NestedListReader on Object? {
  /// Value of type [T] at [path] (list indexes), or null when missing or of another type.
  T? read<T>(List<int> path) {
    Object? node = this;
    for (final int index in path) {
      if (node is! List || index >= node.length) {
        return null;
      }
      node = node[index];
    }
    return node is T ? node : null;
  }
}
