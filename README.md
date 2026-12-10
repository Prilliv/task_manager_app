# Практична робота 11 — Комплексний мережевий Flutter додаток

**Варіант 1: Менеджер задач з командами**

## Опис
Повноцінний Flutter-додаток з:
- Авторизацією через ReqRes (JWT + secure storage + auto-login)
- CRUD задач через JSONPlaceholder
- Offline-режимом (Hive-кеш + connectivity_plus)
- Dio з interceptors (auth, logging, retry)
- Clean Architecture + Riverpod


### Функціонал
- Вхід / Реєстрація
- Список задач з фільтрами (All / Active / Completed)
- Пошук по назві
- Створення / Редагування / Видалення / Зміна статусу
- Статистика (активні / виконані)
- Індикатор offline в AppBar
- Кешування GET-запитів (працює без інтернету)

### Архітектура
```
lib/
├── core/          # Dio, interceptors, cache, errors
├── features/
│   ├── auth/      # Авторизація (data/domain/presentation)
│   └── tasks/     # Задачі (CRUD + offline)
└── main.dart
```
