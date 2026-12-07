import 'dart:js_interop';

@JS('performance.now')
external JSNumber _now();

/// Milliseconds since the browser page started loading.
double pageMillis() => _now().toDartDouble;
