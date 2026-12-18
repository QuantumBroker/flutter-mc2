import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class Address {
  Address({
    required this.street,
    required this.suite,
    required this.city,
    required this.zipcode,
  });

  final String street;
  final String suite;
  final String city;
  final String zipcode;

  factory Address.fromJson(Map<String, dynamic> json) => Address(
        street: (json['street'] ?? '') as String,
        suite: (json['suite'] ?? '') as String,
        city: (json['city'] ?? '') as String,
        zipcode: (json['zipcode'] ?? '') as String,
      );
}

class User {
  User({
    required this.id,
    required this.name,
    required this.email,
    required this.address,
  });

  final int id;
  final String name;
  final String email;
  final Address address;

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: (json['id'] as num).toInt(),
        name: (json['name'] ?? '') as String,
        email: (json['email'] ?? '') as String,
        address: Address.fromJson(
          Map<String, dynamic>.from(json['address'] as Map),
        ),
      );
}

class UsersResult {
  UsersResult({required this.users, required this.fromCache});
  final List<User> users;
  final bool fromCache;
}

class HttpStatusException implements Exception {
  HttpStatusException(this.statusCode);
  final int statusCode;

  @override
  String toString() => 'HTTP помилка: статус $statusCode';
}

class UsersRepository {
  UsersRepository({
    http.Client? client,
    Duration timeout = const Duration(seconds: 5),
  })  : _client = client ?? http.Client(),
        _timeout = timeout;

  static const _cacheKey = 'cached_users_json_v1';
  static final Uri _endpoint =
      Uri.parse('https://jsonplaceholder.typicode.com/users');

  final http.Client _client;
  final Duration _timeout;

  Future<List<User>> fetchUsersRemote() async {
    final response = await _client.get(_endpoint).timeout(_timeout);
    if (response.statusCode != 200) {
      throw HttpStatusException(response.statusCode);
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const FormatException('Неочікуваний формат відповіді API');
    }

    final users = decoded
        .map((e) => User.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cacheKey, response.body);
    return users;
  }

  Future<UsersResult> loadUsers() async {
    try {
      final users = await fetchUsersRemote();
      return UsersResult(users: users, fromCache: false);
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      final cachedRaw = prefs.getString(_cacheKey);
      if (cachedRaw != null && cachedRaw.isNotEmpty) {
        final decoded = jsonDecode(cachedRaw) as List;
        final cachedUsers = decoded
            .map((item) => User.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList();
        return UsersResult(users: cachedUsers, fromCache: true);
      }
      rethrow;
    }
  }
}

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key, UsersRepository? repository})
      : _repository = repository;

  final UsersRepository? _repository;

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  late final UsersRepository _repository =
      widget._repository ?? UsersRepository();

  bool _loading = true;
  bool _fromCache = false;
  String? _error;
  List<User> _users = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result = await _repository.loadUsers();
      if (!mounted) return;
      setState(() {
        _users = result.users;
        _fromCache = result.fromCache;
        _loading = false;
      });
    } on TimeoutException {
      if (!mounted) return;
      setState(() {
        _error = 'Перевищено час очікування (5 с). Перевірте з’єднання.';
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Помилка завантаження: $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Користувачі')),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _load,
                child: const Text('Повторити'),
              ),
            ],
          ),
        ),
      );
    }
    if (_users.isEmpty) {
      return const Center(child: Text('Список користувачів порожній'));
    }

    return Column(
      children: [
        if (_fromCache)
          Container(
            width: double.infinity,
            color: Colors.amber.shade200,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: const Text(
              'Офлайн-режим: показано кешовані дані',
              textAlign: TextAlign.center,
            ),
          ),
        Expanded(
          child: ListView.builder(
            itemCount: _users.length,
            itemBuilder: (context, index) {
              final user = _users[index];
              return ListTile(
                title: Text(user.name),
                subtitle: Text(
                  '${user.email} • ${user.address.city}, ${user.address.street}',
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
