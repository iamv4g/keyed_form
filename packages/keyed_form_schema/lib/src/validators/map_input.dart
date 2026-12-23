/// Reads [value] as a `Map<String, Object?>`: returned as is when it already
/// is one (a decoded JSON object is a `Map<String, dynamic>`), copied when it
/// is a map whose keys are all strings, and `null` otherwise.
Map<String, Object?>? asStringKeyedMap(Object? value) {
  if (value is Map<String, Object?>) return value;
  if (value is! Map) return null;
  for (final key in value.keys) {
    if (key is! String) return null;
  }
  return Map<String, Object?>.from(value);
}
