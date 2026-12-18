import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class CorruptedNotesFileException implements Exception {
  CorruptedNotesFileException(this.message);
  final String message;

  @override
  String toString() => 'CorruptedNotesFileException: $message';
}

class Note {
  Note({
    required this.id,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String body;
  final DateTime updatedAt;

  Note copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? updatedAt,
  }) {
    return Note(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Note.fromJson(Map<String, dynamic> json) => Note(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}

class NotesRepository {
  NotesRepository({Future<File> Function()? fileResolver})
      : _fileResolver = fileResolver ?? _defaultFile;

  final Future<File> Function() _fileResolver;

  static Future<File> _defaultFile() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/notes.json');
  }

  Future<List<Note>> load() async {
    final file = await _fileResolver();
    if (!await file.exists()) {
      return [];
    }

    try {
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return [];

      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        throw CorruptedNotesFileException(
          'Очікувався JSON-масив нотаток.',
        );
      }

      return decoded
          .map((e) => Note.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
    } on CorruptedNotesFileException {
      rethrow;
    } on FormatException catch (e) {
      throw CorruptedNotesFileException(
        'Пошкоджений формат JSON у файлі нотаток: ${e.message}',
      );
    } catch (e) {
      throw CorruptedNotesFileException(
        'Не вдалося прочитати нотатки: $e',
      );
    }
  }

  Future<void> save(Note note) async {
    List<Note> notes;
    try {
      notes = await load();
    } on CorruptedNotesFileException {
      notes = [];
    }

    final index = notes.indexWhere((n) => n.id == note.id);
    if (index >= 0) {
      notes[index] = note;
    } else {
      notes.add(note);
    }

    final file = await _fileResolver();
    await file.parent.create(recursive: true);
    final payload = jsonEncode(notes.map((n) => n.toJson()).toList());
    await file.writeAsString(payload, flush: true);
  }

  Future<void> delete(String id) async {
    final notes = await load();
    notes.removeWhere((n) => n.id == id);

    final file = await _fileResolver();
    if (!await file.exists()) return;
    final payload = jsonEncode(notes.map((n) => n.toJson()).toList());
    await file.writeAsString(payload, flush: true);
  }
}
