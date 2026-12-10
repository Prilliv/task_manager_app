# Практична робота 11 — Комплексний мережевий Flutter додаток

**Варіант 1: Менеджер задач з командами**

## Опис
Повноцінний Flutter-додаток з:
- Авторизацією через ReqRes (JWT + secure storage + auto-login)
- CRUD задач через JSONPlaceholder
- Offline-режимом (Hive-кеш + connectivity_plus)
- Dio з interceptors (auth, logging, retry)
- Clean Architecture + Riverpod

## Як запустити проєкт

### 1. Вимоги
- Flutter SDK ≥ 3.22 (рекомендовано 3.27+)
- Android Studio / VS Code + Flutter плагін
- Android емулятор або реальний пристрій (або Chrome для web)

### 2. Кроки запуску
```bash
# Розпакуйте архів
unzip task_manager_app.zip
cd task_manager_app

# Отримайте залежності
flutter pub get

# Запустіть додаток
flutter run
```

### 3. Тестові облікові дані (ReqRes)
- **Email**: `eve.holt@reqres.in`
- **Пароль**: `pistol`

### 4. Функціонал
- Вхід / Реєстрація
- Список задач з фільтрами (All / Active / Completed)
- Пошук по назві
- Створення / Редагування / Видалення / Зміна статусу
- Статистика (активні / виконані)
- Індикатор offline в AppBar
- Кешування GET-запитів (працює без інтернету)

### 5. Архітектура
```
lib/
├── core/          # Dio, interceptors, cache, errors
├── features/
│   ├── auth/      # Авторизація (data/domain/presentation)
│   └── tasks/     # Задачі (CRUD + offline)
└── main.dart
```

### Примітки
- JSONPlaceholder не зберігає дані на сервері — зміни відображаються локально.
- ReqRes не має повноцінного refresh token — при 401 потрібно увійти знову.
- Для production рекомендується додати власний backend.

**Максимальна оцінка: 6 балів** (CRUD + JWT + Cache/Offline + Architecture)
