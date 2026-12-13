import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class M02PrefsPage extends StatefulWidget {
  final int appOpens;
  const M02PrefsPage({super.key, required this.appOpens});

  @override
  State<M02PrefsPage> createState() => _M02PrefsPageState();
}

class _M02PrefsPageState extends State<M02PrefsPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  String _savedName = '';
  bool _darkMode = false;
  int _budget = 15000;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _savedName = prefs.getString('student_name') ?? '';
      _darkMode = prefs.getBool('dark_mode') ?? false;
      _budget = prefs.getInt('monthly_budget') ?? 15000;
      _nameCtrl.text = _savedName;
    });
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('student_name', _nameCtrl.text.trim());
    await prefs.setBool('dark_mode', _darkMode);
    await prefs.setInt('monthly_budget', _budget);
    setState(() => _savedName = _nameCtrl.text.trim());
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Settings saved')));
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _darkMode
          ? ThemeData.dark(useMaterial3: true)
          : ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
      child: Scaffold(
        appBar: AppBar(title: const Text('M02: Student Settings')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: ListView(
            children: [
              Text('App opened ${widget.appOpens} time(s)'),
              const SizedBox(height: 12),
              TextField(
                controller: _nameCtrl,
                decoration: const InputDecoration(
                    labelText: 'Student name', border: OutlineInputBorder()),
              ),
              SwitchListTile(
                title: const Text('Dark mode'),
                value: _darkMode,
                onChanged: (v) => setState(() => _darkMode = v),
              ),
              Text('Monthly budget: Rs. $_budget'),
              Slider(
                value: _budget.toDouble(),
                min: 5000,
                max: 50000,
                divisions: 45,
                label: '$_budget',
                onChanged: (v) => setState(() => _budget = v.round()),
              ),
              FilledButton(onPressed: _save, child: const Text('Save settings')),
              const SizedBox(height: 16),
              if (_savedName.isNotEmpty)
                Center(
                  child: Text('Welcome back, $_savedName!',
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
