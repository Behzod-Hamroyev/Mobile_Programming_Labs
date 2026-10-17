import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ColorScreen()));

class ColorScreen extends StatefulWidget {
  const ColorScreen({super.key});

  @override
  State<ColorScreen> createState() => _ColorScreenState();
}

class _ColorScreenState extends State<ColorScreen> {
  Color currentColor = Colors.grey;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Colour')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(width: 150, height: 150, color: currentColor),
            const SizedBox(height: 24),
            ElevatedButton(
              child: const Text('Choose colour'),
              onPressed: () async {
                final c = await Navigator.push<Color>(
                  context,
                  MaterialPageRoute(builder: (context) => const PickerScreen()),
                );
                if (c != null) {
                  setState(() => currentColor = c);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

class PickerScreen extends StatelessWidget {
  const PickerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pick a colour')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('Red'),
              onPressed: () => Navigator.pop(context, Colors.red),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text('Green'),
              onPressed: () => Navigator.pop(context, Colors.green),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
              child: const Text('Blue'),
              onPressed: () => Navigator.pop(context, Colors.blue),
            ),
          ],
        ),
      ),
    );
  }
}
