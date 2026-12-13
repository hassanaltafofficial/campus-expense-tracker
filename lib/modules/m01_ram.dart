import 'package:material_ui/material_ui.dart';

class M01RamPage extends StatefulWidget {
  const M01RamPage({super.key});

  @override
  State<M01RamPage> createState() => _M01RamPageState();
}

class _M01RamPageState extends State<M01RamPage> {
  int _spentToday = 0; // stored only in memory (RAM)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('M01: Session Spend (RAM)')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.account_balance_wallet,
                size: 60, color: Colors.teal),
            const SizedBox(height: 10),
            Text('Rs. $_spentToday',
                style:
                    const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            const Text(
              'Kept only in a variable. Hot Restart (R) resets it to 0.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => setState(() => _spentToday += 100),
              icon: const Icon(Icons.add),
              label: const Text('Spend Rs. 100'),
            ),
          ],
        ),
      ),
    );
  }
}
