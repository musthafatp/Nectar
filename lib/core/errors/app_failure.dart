/// User-presentable failure thrown by data sources and caught by BLoCs.
///
/// BLoCs only ever surface [message] to the UI — raw auth/database
/// exceptions never leak into the presentation layer.
class AppFailure implements Exception {
  final String message;
  final String? code;

  const AppFailure(this.message, {this.code});

  @override
  String toString() => message;
}
