import 'package:flutter/material.dart';
import 'task1_search/search_history.dart';
import 'task2_notes/notes_repository.dart';
import 'task3_users/users_feature.dart';

void main() => runApp(const ModuleControlApp());

class ModuleControlApp extends StatelessWidget {
  const ModuleControlApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Модульний контроль 2',
      home: const HubScreen(),
    );
  }
}

class HubScreen extends StatelessWidget {
  const HubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flutter Advanced — МК 2')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const SearchHistoryScreen()),
              ),
              child: const Text('1. Історія пошуку'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const NotesDemoScreen()),
              ),
              child: const Text('2. Нотатки (JSON)'),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const UsersScreen()),
              ),
              child: const Text('3. Користувачі + офлайн'),
            ),
          ],
        ),
      ),
    );
  }
}

class NotesDemoScreen extends StatefulWidget {
  const NotesDemoScreen({super.key});

  @override
  State<NotesDemoScreen> createState() => _NotesDemoScreenState();
}

class _NotesDemoScreenState extends State<NotesDemoScreen> {
  final _repo = NotesRepository();
  String _status = 'Натисни кнопку для перевірки';

  Future<void> _runCheck() async {
    try {
      final initial = await _repo.load();
      final note = Note(
        id: '1',
        title: 'Тест',
        body: 'Збережено у файл',
        updatedAt: DateTime.now(),
      );
      await _repo.save(note);
      final afterSave = await _repo.load();
      await _repo.delete('1');
      final afterDelete = await _repo.load();
      setState(() {
        _status =
            'Було: ${initial.length}, після save: ${afterSave.length}, після delete: ${afterDelete.length}';
      });
    } catch (e) {
      setState(() => _status = 'Помилка: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Нотатки (JSON)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            ElevatedButton(
              onPressed: _runCheck,
              child: const Text('Перевірити load / save / delete'),
            ),
            const SizedBox(height: 16),
            Text(_status),
          ],
        ),
      ),
    );
  }
}
