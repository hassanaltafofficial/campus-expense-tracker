import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';

import 'modules/m01_ram.dart';
import 'modules/m02_prefs.dart';
import 'modules/m03_sqlite.dart';
import 'modules/m04_hive.dart';

int appOpens = 0;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // M03: SQLite needs a special factory when running in Chrome
  if (kIsWeb) databaseFactory = databaseFactoryFfiWeb;

  // M04: Hive initialisation and box
  await Hive.initFlutter();
  await Hive.openBox('notes_box');

  // M02: count app launches with SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  appOpens = (prefs.getInt('app_opens') ?? 0) + 1;
  await prefs.setInt('app_opens', appOpens);

  runApp(const ExpenseApp());
}

class ExpenseApp extends StatelessWidget {
  const ExpenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Expense Tracker',
      theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Widget _tile(BuildContext context, IconData icon, String code, String label,
      Widget page) {
    return Card(
      child: InkWell(
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 30),
              const SizedBox(height: 6),
              Text(code, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(label,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Campus Expense Tracker'),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Card(
              color: Colors.teal.shade50,
              child: ListTile(
                leading: const Icon(Icons.storage),
                title: Text('App opened $appOpens time(s)'),
                subtitle: const Text('Local storage ready (SQLite + Hive)'),
              ),
            ),
            const SizedBox(height: 12),
            const Text('Part A: Local Storage',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            GridView.extent(
              maxCrossAxisExtent: 160,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              children: [
                _tile(context, Icons.memory, 'M01', 'Session Spend (RAM)',
                    const M01RamPage()),
                _tile(context, Icons.tune, 'M02', 'Student Settings',
                    M02PrefsPage(appOpens: appOpens)),
                _tile(context, Icons.table_chart, 'M03', 'Expenses (SQLite)',
                    const M03SqlitePage()),
                _tile(context, Icons.sticky_note_2, 'M04', 'Quick Notes (Hive)',
                    const M04HivePage()),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
