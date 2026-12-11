enum NotesFailureCode {
  unauthenticated,
  permissionDenied,
  network,
  invalidInput,
  unknown,
}

class NotesFailure implements Exception {
  const NotesFailure(this.code);

  final NotesFailureCode code;

  @override
  String toString() => 'NotesFailure(${code.name})';
}
