import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: CounterScreen()));

class CounterScreen extends StatefulWidget {
  const CounterScreen({super.key});

  @override
  State<CounterScreen> createState() => _CounterScreenState();
}

class _CounterScreenState extends State<CounterScreen> {
  int counter = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Counter: $counter', style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Edit'),
              onPressed: () async {
                final result = await Navigator.push<int>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => EditorScreen(value: counter),
                  ),
                );
                if (result != null) {
                  setState(() => counter = result);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class EditorScreen extends StatefulWidget {
  final int value;
  const EditorScreen({super.key, required this.value});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late int value = widget.value;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editor')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.remove),
                  onPressed: () => setState(() => value--),
                ),
                Text('$value', style: const TextStyle(fontSize: 28)),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: () => setState(() => value++),
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Save'),
              onPressed: () => Navigator.pop(context, value),
            ),
          ],
        ),
      ),
    );
  }
}
