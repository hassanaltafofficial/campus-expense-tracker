# Campus Expense Tracker

A Flutter learning project demonstrating four kinds of local state and storage:

- **M01 — RAM:** session spending resets after a hot restart.
- **M02 — SharedPreferences:** student name, dark mode, budget, and launch count.
- **M03 — SQLite:** categorized expenses, settlement, deletion, and SQL totals.
- **M04 — Hive:** prioritized quick notes with completion and swipe-to-delete.

## Run in Chrome

From the project directory:

```shell
flutter pub get
dart run sqflite_common_ffi_web:setup
flutter run -d chrome
```

The SQLite setup command adds the WebAssembly and worker assets required by
SQLite in the browser. SharedPreferences, SQLite, and Hive data persist in the
browser; M01 intentionally stays in memory only.
