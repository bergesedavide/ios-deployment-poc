import 'package:package_info_plus/package_info_plus.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite/sqflite.dart';

import 'counter_database.dart';

void main() => runApp(const DeploymentTestApp());

class DeploymentTestApp extends StatelessWidget {
  const DeploymentTestApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'iOS Deployment Test',
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const CounterPage(),
      );
}

class CounterPage extends StatefulWidget {
  const CounterPage({super.key});

  @override
  State<CounterPage> createState() => _CounterPageState();
}

class _CounterPageState extends State<CounterPage> {
  CounterDatabase? _counterDatabase;
  int _count = 0;
  String _version = '…';
  String? _error;

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    try {
      final path = '${await getDatabasesPath()}/counter.db';
      final counterDatabase = CounterDatabase(path: path);
      final count = await counterDatabase.readCount();
      final info = await PackageInfo.fromPlatform();
      if (!mounted) return;
      setState(() {
        _counterDatabase = counterDatabase;
        _count = count;
        _version = '${info.version} (${info.buildNumber})';
      });
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    }
  }

  Future<void> _increment() async {
    final counterDatabase = _counterDatabase;
    if (counterDatabase == null) return;
    final next = await counterDatabase.increment();
    if (mounted) setState(() => _count = next);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('iOS Deployment Test')),
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('TEST AGGIORNAMENTO 2',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Contatore', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text('$_count', style: Theme.of(context).textTheme.displayLarge),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _counterDatabase == null ? null : _increment,
              icon: const Icon(Icons.add),
              label: const Text('Incrementa'),
            ),
            const SizedBox(height: 24),
            Text('Versione: $_version'),
            const SizedBox(height: 8),
            const Text('Database SQLite: invariato'),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text('Errore database: $_error', textAlign: TextAlign.center),
            ],
          ]),
        ),
      );
}
