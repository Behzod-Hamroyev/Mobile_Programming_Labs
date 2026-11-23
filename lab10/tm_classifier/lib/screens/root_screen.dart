import 'package:flutter/material.dart';
import '../models/classification.dart';
import '../services/classifier.dart';
import '../services/image_sources.dart';
import 'history_screen.dart';
import 'home_screen.dart';
import 'model_screen.dart';

class RootScreen extends StatefulWidget {
  const RootScreen({
    super.key,
    required this.classifier,
    required this.sources,
    required this.history,
  });

  final Classifier classifier;
  final ImageSources sources;
  final HistoryStore history;

  @override
  State<RootScreen> createState() => _RootScreenState();
}

class _RootScreenState extends State<RootScreen> {
  int _tab = 0;

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        classifier: widget.classifier,
        sources: widget.sources,
        history: widget.history,
      ),
      HistoryScreen(history: widget.history),
      ModelScreen(labels: widget.classifier.labels),
    ];

    return Scaffold(
      body: IndexedStack(index: _tab, children: screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.center_focus_weak_outlined),
            selectedIcon: Icon(Icons.center_focus_strong),
            label: 'Recognise',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.memory_outlined),
            selectedIcon: Icon(Icons.memory),
            label: 'Model',
          ),
        ],
      ),
    );
  }
}
