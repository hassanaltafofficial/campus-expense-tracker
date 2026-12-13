import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

class M04HivePage extends StatefulWidget {
  const M04HivePage({super.key});

  @override
  State<M04HivePage> createState() => _M04HivePageState();
}

class _M04HivePageState extends State<M04HivePage> {
  final Box _box = Hive.box('notes_box');
  final TextEditingController _ctrl = TextEditingController();
  String _priority = 'Medium';

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _add() {
    final text = _ctrl.text.trim();
    if (text.isEmpty) return;
    _box.add({
      'text': text,
      'priority': _priority,
      'done': false,
      'added': DateTime.now().toString().substring(0, 16),
    });
    _ctrl.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('M04: Quick Notes (Hive)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    onSubmitted: (_) => _add(),
                    decoration: const InputDecoration(
                        labelText: 'Note (e.g. Pay hostel fee)',
                        border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<String>(
                  value: _priority,
                  items: ['High', 'Medium', 'Low']
                      .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                      .toList(),
                  onChanged: (v) => setState(() => _priority = v!),
                ),
                IconButton.filled(
                    onPressed: _add, icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ValueListenableBuilder<Box>(
                valueListenable: _box.listenable(), // rebuilds on every change
                builder: (context, box, _) {
                  if (box.isEmpty) {
                    return const Center(child: Text('No notes yet'));
                  }
                  return ListView.builder(
                    itemCount: box.length,
                    itemBuilder: (context, i) {
                      final key = box.keyAt(i);
                      final item =
                          Map<String, dynamic>.from(box.getAt(i) as Map);
                      final done = item['done'] == true;
                      return Dismissible(
                        key: ValueKey(key),
                        background: Container(color: Colors.red.shade100),
                        onDismissed: (_) => box.delete(key), // swipe to delete
                        child: Card(
                          child: ListTile(
                            leading: Checkbox(
                              value: done,
                              onChanged: (v) =>
                                  box.put(key, {...item, 'done': v ?? false}),
                            ),
                            title: Text(
                              '${item['text']}',
                              style: TextStyle(
                                decoration: done
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                            ),
                            subtitle: Text(
                                'Priority: ${item['priority']} - key $key - ${item['added']}'),
                          ),
                        ),
                      );
                    },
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
