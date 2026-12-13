class NoteException implements Exception {
  const NoteException(this.message);

  final String message;

  @override
  String toString() => message;
}
