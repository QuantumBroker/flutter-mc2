# Модульний контроль 2: Flutter Advanced

**Дисципліна:** Програмування для мобільних платформ  
**Змістовий модуль 2:** Flutter Advanced

## Структура проєкту

- `lib/main.dart` — головний екран-хаб із навігацією до практичних завдань.
- `lib/task1_search/search_history.dart` — **Завдання 1:** сервіс історії пошуку на `SharedPreferences` (`SearchHistoryService`) та екран (`SearchHistoryScreen`) з дедуплікацією, лімітом у 10 елементів і збереженням між запусками.
- `lib/task2_notes/notes_repository.dart` — **Завдання 2:** модель `Note` та репозиторій `NotesRepository` для роботи з JSON-файлом у директорії документів (обробка відсутнього файлу та пошкодженого JSON через `CorruptedNotesFileException`).
- `lib/task3_users/users_feature.dart` — **Завдання 3:** моделі `User`/`Address`, `UsersRepository` і `UsersScreen` із завантаженням списку користувачів, таймаутом 5 с, перевіркою статус-коду та офлайн-кешем.
- `test/module_control_test.dart` — **Завдання 4:** unit-тести для `Cart`, widget-тест для `SearchHistoryScreen` та тести `UsersRepository` із `MockClient` (200 OK і 500).

## Залежності

- `shared_preferences`
- `path_provider`
- `http`
- `flutter_test` (dev)

## Запуск

```bash
flutter pub get
flutter test
flutter run
