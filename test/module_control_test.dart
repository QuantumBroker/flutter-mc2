import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mc2_flutter/task1_search/search_history.dart';
import 'package:mc2_flutter/task3_users/users_feature.dart';

class Cart {
  final Map<String, int> _items = {};

  void add(String id, [int qty = 1]) {
    if (qty <= 0) throw ArgumentError.value(qty, 'qty');
    _items[id] = (_items[id] ?? 0) + qty;
  }

  void remove(String id) => _items.remove(id);

  int get count => _items.values.fold(0, (a, b) => a + b);
}

void main() {
  group('Cart unit tests', () {
    test('adds items and sums total count', () {
      final cart = Cart()
        ..add('book', 2)
        ..add('pen');
      expect(cart.count, 3);
    });

    test('accumulates quantity for same id', () {
      final cart = Cart()
        ..add('sku-1', 1)
        ..add('sku-1', 4);
      expect(cart.count, 5);
    });

    test('removes item from cart', () {
      final cart = Cart()
        ..add('sku-1', 2)
        ..add('sku-2', 1)
        ..remove('sku-1');
      expect(cart.count, 1);
    });

    test('throws ArgumentError when qty <= 0', () {
      final cart = Cart();
      expect(() => cart.add('sku-1', 0), throwsArgumentError);
      expect(() => cart.add('sku-1', -3), throwsArgumentError);
    });
  });

  testWidgets('SearchHistoryScreen shows submitted query in history',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(
      const MaterialApp(home: SearchHistoryScreen()),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'flutter bloc');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pumpAndSettle();

    expect(find.text('flutter bloc'), findsOneWidget);
  });

  group('UsersRepository with MockClient', () {
    test('returns users on 200 OK', () async {
      SharedPreferences.setMockInitialValues({});
      final client = MockClient((request) async {
        return http.Response(
          jsonEncode([
            {
              'id': 1,
              'name': 'Leanne Graham',
              'email': 'leanne@example.com',
              'address': {
                'street': 'Kulas Light',
                'suite': 'Apt. 556',
                'city': 'Gwenborough',
                'zipcode': '92998-3874',
              },
            },
          ]),
          200,
        );
      });

      final repo = UsersRepository(client: client);
      final users = await repo.fetchUsersRemote();
      expect(users.length, 1);
      expect(users.first.address.city, 'Gwenborough');
    });

    test('throws HttpStatusException on 500', () async {
      SharedPreferences.setMockInitialValues({});
      final client = MockClient((request) async => http.Response('Error', 500));

      final repo = UsersRepository(client: client);
      expect(
        () => repo.fetchUsersRemote(),
        throwsA(isA<HttpStatusException>()),
      );
    });
  });
}
