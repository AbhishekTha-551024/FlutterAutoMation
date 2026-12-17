# Reference feature: `notes` (provider + feature-first + Firestore)

Copy the SHAPE, not the names. Use names from docs/ai/glossary.md.
Check every package API against the versions in PROJECT FACTS.

## lib/core/errors/app_failure.dart (create once per app)
```dart
/// An expected failure from the data layer, with a stable code (never UI text).
class AppFailure implements Exception {
  const AppFailure(this.code);

  final String code;

  @override
  String toString() => 'AppFailure($code)';
}
```

## lib/features/notes/domain/entities/note.dart
```dart
class Note {
  const Note({required this.id, required this.title, required this.createdAt});

  final String id;
  final String title;
  final DateTime createdAt;
}
```

## lib/features/notes/domain/repositories/notes_repository.dart
```dart
import '../entities/note.dart';

abstract interface class NotesRepository {
  Stream<List<Note>> watchNotes(String uid);

  Future<void> addNote(String uid, String title);
}
```

## lib/features/notes/data/models/note_model.dart
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../domain/entities/note.dart';

class NoteModel {
  const NoteModel({required this.id, required this.title, required this.createdAt});

  /// Defensive parsing: any field may be missing or have the wrong type.
  factory NoteModel.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    final created = data['createdAt'];
    return NoteModel(
      id: doc.id,
      title: data['title'] is String ? data['title'] as String : '',
      // serverTimestamp() is null locally until the server confirms the write.
      createdAt: created is Timestamp ? created.toDate() : DateTime.now(),
    );
  }

  final String id;
  final String title;
  final DateTime createdAt;

  Note toEntity() => Note(id: id, title: title, createdAt: createdAt);
}
```

## lib/features/notes/data/repositories/firestore_notes_repository.dart
```dart
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';
import '../models/note_model.dart';

class FirestoreNotesRepository implements NotesRepository {
  FirestoreNotesRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _notes(String uid) =>
      _db.collection('users').doc(uid).collection('notes');

  @override
  Stream<List<Note>> watchNotes(String uid) => _notes(uid)
      .orderBy('createdAt', descending: true)
      .snapshots()
      .map((snap) => snap.docs.map((d) => NoteModel.fromFirestore(d).toEntity()).toList())
      .handleError((Object e) {
        if (e is FirebaseException) throw AppFailure(e.code);
        throw const AppFailure('unknown');
      });

  @override
  Future<void> addNote(String uid, String title) async {
    try {
      await _notes(uid).add({
        'title': title,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e) {
      throw AppFailure(e.code);
    }
  }
}
```

## lib/features/notes/presentation/controllers/notes_controller.dart
```dart
import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/note.dart';
import '../../domain/repositories/notes_repository.dart';

sealed class NotesState {
  const NotesState();
}

class NotesLoading extends NotesState {
  const NotesLoading();
}

class NotesLoaded extends NotesState {
  const NotesLoaded(this.notes);
  final List<Note> notes;
}

class NotesError extends NotesState {
  const NotesError(this.code);
  final String code;
}

class NotesController extends ChangeNotifier {
  NotesController({required NotesRepository repository, required String uid})
      : _repository = repository,
        _uid = uid;

  final NotesRepository _repository;
  final String _uid;
  StreamSubscription<List<Note>>? _subscription;
  bool _disposed = false;

  NotesState _state = const NotesLoading();
  NotesState get state => _state;

  bool _isSaving = false;
  bool get isSaving => _isSaving;

  String? _saveErrorCode;
  String? get saveErrorCode => _saveErrorCode;

  void start() {
    _subscription?.cancel();
    _subscription = _repository.watchNotes(_uid).listen(
      (notes) => _setState(NotesLoaded(notes)),
      onError: (Object e) => _setState(NotesError(e is AppFailure ? e.code : 'unknown')),
    );
  }

  /// Returns true when the note was saved.
  Future<bool> addNote(String title) async {
    final trimmed = title.trim();
    if (trimmed.isEmpty || _isSaving) return false;
    _isSaving = true;
    _saveErrorCode = null;
    _notify();
    try {
      await _repository.addNote(_uid, trimmed);
      return true;
    } on AppFailure catch (e) {
      _saveErrorCode = e.code;
      return false;
    } finally {
      _isSaving = false;
      _notify();
    }
  }

  void _setState(NotesState next) {
    _state = next;
    _notify();
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _subscription?.cancel();
    super.dispose();
  }
}
```

## lib/features/notes/presentation/screens/notes_screen.dart
```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../controllers/notes_controller.dart';

class NotesScreen extends StatelessWidget {
  const NotesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.select<NotesController, NotesState>((c) => c.state);
    return Scaffold(
      appBar: AppBar(title: const Text('Notes')),
      body: switch (state) {
        NotesLoading() => const Center(child: CircularProgressIndicator()),
        NotesError(:final code) => Center(child: Text('Could not load notes ($code)')),
        NotesLoaded(:final notes) when notes.isEmpty =>
          const Center(child: Text('No notes yet')),
        NotesLoaded(:final notes) => ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, i) => ListTile(title: Text(notes[i].title)),
          ),
      },
      floatingActionButton: FloatingActionButton(
        tooltip: 'Add note',
        onPressed: () => _addNote(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  Future<void> _addNote(BuildContext context) async {
    // Capture before await: no context use after the gap.
    final controller = context.read<NotesController>();
    final messenger = ScaffoldMessenger.of(context);
    final title = await showDialog<String>(
      context: context,
      builder: (_) => const _AddNoteDialog(),
    );
    if (title == null) return;
    final saved = await controller.addNote(title);
    if (!saved) {
      messenger.showSnackBar(const SnackBar(content: Text('Could not save the note')));
    }
  }
}

class _AddNoteDialog extends StatefulWidget {
  const _AddNoteDialog();

  @override
  State<_AddNoteDialog> createState() => _AddNoteDialogState();
}

class _AddNoteDialogState extends State<_AddNoteDialog> {
  final _text = TextEditingController();

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('New note'),
      content: TextField(controller: _text, autofocus: true),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancel')),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_text.text),
          child: const Text('Save'),
        ),
      ],
    );
  }
}
```

## Wiring
Composition root (lib/app/):
```dart
MultiProvider(
  providers: [
    Provider<FirebaseFirestore>.value(value: FirebaseFirestore.instance),
    Provider<NotesRepository>(
      create: (context) => FirestoreNotesRepository(context.read<FirebaseFirestore>()),
    ),
  ],
  child: const App(),
);
```
Where the screen is opened:
```dart
ChangeNotifierProvider(
  create: (context) => NotesController(
    repository: context.read<NotesRepository>(),
    uid: currentUserId,
  )..start(),
  child: const NotesScreen(),
);
```

## firestore.rules (same change as the feature)
```
match /users/{uid}/notes/{noteId} {
  allow read, write: if request.auth != null && request.auth.uid == uid;
}
```

## test/features/notes/presentation/controllers/notes_controller_test.dart
```dart
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:<app>/core/errors/app_failure.dart';
import 'package:<app>/features/notes/domain/entities/note.dart';
import 'package:<app>/features/notes/domain/repositories/notes_repository.dart';
import 'package:<app>/features/notes/presentation/controllers/notes_controller.dart';

class FakeNotesRepository implements NotesRepository {
  final notes = StreamController<List<Note>>.broadcast();
  final added = <String>[];
  Object? addError;

  @override
  Stream<List<Note>> watchNotes(String uid) => notes.stream;

  @override
  Future<void> addNote(String uid, String title) async {
    final error = addError;
    if (error != null) throw error;
    added.add(title);
  }
}

void main() {
  late FakeNotesRepository repo;
  late NotesController controller;

  setUp(() {
    repo = FakeNotesRepository();
    controller = NotesController(repository: repo, uid: 'u1')..start();
  });

  tearDown(() => controller.dispose());

  test('starts loading, then shows notes from the repository', () async {
    expect(controller.state, isA<NotesLoading>());
    repo.notes.add([Note(id: '1', title: 'a', createdAt: DateTime(2024))]);
    await Future<void>.delayed(Duration.zero);
    expect((controller.state as NotesLoaded).notes.single.title, 'a');
  });

  test('a stream error becomes NotesError with the failure code', () async {
    repo.notes.addError(const AppFailure('permission-denied'));
    await Future<void>.delayed(Duration.zero);
    expect((controller.state as NotesError).code, 'permission-denied');
  });

  test('addNote trims, saves, and ignores empty input', () async {
    expect(await controller.addNote('   '), isFalse);
    expect(await controller.addNote('  hello '), isTrue);
    expect(repo.added, ['hello']);
  });

  test('addNote returns false and keeps the failure code', () async {
    repo.addError = const AppFailure('unavailable');
    expect(await controller.addNote('x'), isFalse);
    expect(controller.saveErrorCode, 'unavailable');
  });
}
```
Replace `<app>` with the `name` in pubspec.yaml.