import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SearchHistoryService {
  static const _storageKey = 'search_history_v1';
  static const int maxItems = 10;

  Future<List<String>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    return List<String>.from(prefs.getStringList(_storageKey) ?? const []);
  }

  Future<void> add(String query) async {
    final normalized = query.trim();
    if (normalized.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final items = List<String>.from(prefs.getStringList(_storageKey) ?? const []);

    items.remove(normalized);
    items.insert(0, normalized);

    if (items.length > maxItems) {
      items.removeRange(maxItems, items.length);
    }

    await prefs.setStringList(_storageKey, items);
  }

  Future<void> remove(String query) async {
    final prefs = await SharedPreferences.getInstance();
    final items = List<String>.from(prefs.getStringList(_storageKey) ?? const []);
    items.remove(query);
    await prefs.setStringList(_storageKey, items);
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }
}

class SearchHistoryScreen extends StatefulWidget {
  const SearchHistoryScreen({super.key, SearchHistoryService? service})
      : _service = service;

  final SearchHistoryService? _service;

  @override
  State<SearchHistoryScreen> createState() => _SearchHistoryScreenState();
}

class _SearchHistoryScreenState extends State<SearchHistoryScreen> {
  late final SearchHistoryService _service =
      widget._service ?? SearchHistoryService();
  final TextEditingController _controller = TextEditingController();
  List<String> _history = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final items = await _service.getAll();
    if (!mounted) return;
    setState(() {
      _history = items;
      _loading = false;
    });
  }

  Future<void> _submit([String? raw]) async {
    final text = raw ?? _controller.text;
    await _service.add(text);
    _controller.clear();
    await _loadHistory();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Історія пошуку'),
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              tooltip: 'Очистити',
              onPressed: () async {
                await _service.clear();
                await _loadHistory();
              },
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      labelText: 'Пошуковий запит',
                      border: OutlineInputBorder(),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: _submit,
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () => _submit(),
                  child: const Text('Додати'),
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _history.isEmpty
                    ? const Center(child: Text('Історія порожня'))
                    : ListView.builder(
                        itemCount: _history.length,
                        itemBuilder: (context, index) {
                          final query = _history[index];
                          return ListTile(
                            leading: const Icon(Icons.history),
                            title: Text(query),
                            onTap: () => _submit(query),
                            trailing: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () async {
                                await _service.remove(query);
                                await _loadHistory();
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
