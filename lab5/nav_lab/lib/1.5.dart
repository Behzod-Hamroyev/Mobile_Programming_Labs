import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: HomeScreen()));

class BackOrExitButton extends StatelessWidget {
  const BackOrExitButton({super.key});

  @override
  Widget build(BuildContext context) {
    if (Navigator.canPop(context)) {
      return ElevatedButton(
        child: const Text('Back'),
        onPressed: () => Navigator.pop(context),
      );
    }
    return const ElevatedButton(
      onPressed: null,
      child: Text('Nothing to go back to'),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Home')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const BackOrExitButton(),
            const SizedBox(height: 12),
            ElevatedButton(
              child: const Text('Open second screen'),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const SecondScreen()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Second')),
      body: const Center(child: BackOrExitButton()),
    );
  }
}
