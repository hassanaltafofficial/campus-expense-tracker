import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class ExpenseDb {
  ExpenseDb._();
  static final ExpenseDb instance = ExpenseDb._(); // singleton
  Database? _db;

  Future<Database> get db async => _db ??= await _open();

  Future<Database> _open() async {
    final path = p.join(await getDatabasesPath(), 'campus_expenses.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE expenses(
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          title TEXT NOT NULL,
          amount INTEGER NOT NULL,
          category TEXT NOT NULL,
          settled INTEGER NOT NULL DEFAULT 0,
          created TEXT NOT NULL)
      '''),
    );
  }

  Future<int> insert(String title, int amount, String category) async =>
      (await db).insert('expenses', {
        'title': title,
        'amount': amount,
        'category': category,
        'settled': 0,
        'created': DateTime.now().toString().substring(0, 16),
      });

  Future<List<Map<String, dynamic>>> getAll(String category) async =>
      (await db).query(
        'expenses',
        where: category == 'All' ? null : 'category = ?',
        whereArgs: category == 'All' ? null : [category],
        orderBy: 'settled ASC, id DESC',
      );

  Future<int> setSettled(int id, bool value) async => (await db).update(
        'expenses',
        {'settled': value ? 1 : 0},
        where: 'id = ?',
        whereArgs: [id],
      );

  Future<int> delete(int id) async =>
      (await db).delete('expenses', where: 'id = ?', whereArgs: [id]);

  Future<int> total(String category) async {
    final r = category == 'All'
        ? await (await db).rawQuery('SELECT SUM(amount) AS total FROM expenses')
        : await (await db).rawQuery(
            'SELECT SUM(amount) AS total FROM expenses WHERE category = ?',
            [category]);
    return (r.first['total'] as num?)?.toInt() ?? 0;
  }
}

class M03SqlitePage extends StatefulWidget {
  const M03SqlitePage({super.key});

  @override
  State<M03SqlitePage> createState() => _M03SqlitePageState();
}

class _M03SqlitePageState extends State<M03SqlitePage> {
  static const categories = ['Food', 'Transport', 'Books', 'Other'];

  final TextEditingController _titleCtrl = TextEditingController();
  final TextEditingController _amountCtrl = TextEditingController();
  String _category = 'Food';
  String _filter = 'All';
  List<Map<String, dynamic>> _rows = [];
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _amountCtrl.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    final rows = await ExpenseDb.instance.getAll(_filter);
    final total = await ExpenseDb.instance.total(_filter);
    setState(() {
      _rows = rows;
      _total = total;
    });
  }

  Future<void> _add() async {
    final title = _titleCtrl.text.trim();
    final amount = int.tryParse(_amountCtrl.text.trim());
    if (title.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Enter a title and a valid amount')));
      return;
    }
    await ExpenseDb.instance.insert(title, amount, _category);
    _titleCtrl.clear();
    _amountCtrl.clear();
    await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('M03: Expenses (SQLite)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: TextField(
                    controller: _titleCtrl,
                    decoration: const InputDecoration(
                        labelText: 'Title', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: TextField(
                    controller: _amountCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'Rs.', border: OutlineInputBorder()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                DropdownButton<String>(
                  value: _category,
                  items: categories
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _category = v!),
                ),
                const Spacer(),
                FilledButton.icon(
                  onPressed: _add,
                  icon: const Icon(Icons.add),
                  label: const Text('Add expense'),
                ),
              ],
            ),
            const Divider(),
            Row(
              children: [
                const Text('Filter: '),
                DropdownButton<String>(
                  value: _filter,
                  items: ['All', ...categories]
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) {
                    _filter = v!;
                    _refresh();
                  },
                ),
                const Spacer(),
                Text('${_rows.length} items - Rs. $_total (SQL SUM)',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Expanded(
              child: _rows.isEmpty
                  ? const Center(child: Text('No expenses yet'))
                  : ListView.builder(
                      itemCount: _rows.length,
                      itemBuilder: (context, i) {
                        final r = _rows[i];
                        final settled = r['settled'] == 1;
                        return Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: settled,
                              onChanged: (v) async {
                                await ExpenseDb.instance
                                    .setSettled(r['id'] as int, v ?? false);
                                _refresh();
                              },
                            ),
                            title: Text(
                              '${r['title']} - Rs. ${r['amount']}',
                              style: TextStyle(
                                decoration: settled
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                                '${r['category']} - ${r['created']} - id ${r['id']}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline,
                                  color: Colors.red),
                              onPressed: () async {
                                await ExpenseDb.instance
                                    .delete(r['id'] as int);
                                _refresh();
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
