import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../models/classification.dart';
import '../services/classifier.dart';
import '../services/image_sources.dart';
import '../theme/app_theme.dart';
import 'result_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.classifier,
    required this.sources,
    required this.history,
  });

  final Classifier classifier;
  final ImageSources sources;
  final HistoryStore history;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String? _busy;

  Future<void> _run(ImageSource source, Future<Uint8List?> Function() fetch) async {
    setState(() => _busy = source == ImageSource.download ? 'Downloading…' : 'Opening…');
    try {
      final bytes = await fetch();
      if (bytes == null) return;
      if (mounted) setState(() => _busy = 'Recognising…');

      final watch = Stopwatch()..start();
      final predictions = widget.classifier.classify(bytes);
      watch.stop();

      final entry = Classification(
        bytes: bytes,
        predictions: predictions,
        source: source,
        takenAt: DateTime.now(),
        elapsed: watch.elapsed,
      );
      widget.history.add(entry);
      debugPrint('classified ${source.label}: ${entry.top.label} ${entry.top.percent} '
          'in ${watch.elapsedMilliseconds} ms');
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ResultScreen(classification: entry)),
      );
    } on ClassifierException catch (e) {
      _complain(e.message);
    } on ImageSourceException catch (e) {
      _complain(e.message);
    } catch (e) {
      _complain('That did not work: $e');
    } finally {
      if (mounted) setState(() => _busy = null);
    }
  }

  void _complain(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _askForUrl() async {
    final controller = TextEditingController();
    final url = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Download an image'),
        content: TextField(
          controller: controller,
          autofocus: true,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'Image address',
            hintText: 'https://example.com/mug.jpg',
          ),
          onSubmitted: (value) => Navigator.pop(context, value),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Download'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (url == null || url.trim().isEmpty) return;
    await _run(ImageSource.download, () => widget.sources.fromUrl(url));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final busy = _busy;

    return Scaffold(
      appBar: AppBar(title: const Text('Recognise something')),
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.all(AppSpacing.page),
              children: [
                Text(
                  'Pick where the picture comes from. Everything is recognised on this '
                  'device, so nothing leaves your phone.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppSpacing.page),
                FilledButton.icon(
                  onPressed: busy != null
                      ? null
                      : () => _run(ImageSource.camera, widget.sources.fromCamera),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Take a photo'),
                ),
                const SizedBox(height: AppSpacing.gap),
                OutlinedButton.icon(
                  onPressed: busy != null
                      ? null
                      : () => _run(ImageSource.gallery, widget.sources.fromGallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Choose from gallery'),
                ),
                const SizedBox(height: AppSpacing.gap),
                OutlinedButton.icon(
                  onPressed: busy != null ? null : _askForUrl,
                  icon: const Icon(Icons.cloud_download_outlined),
                  label: const Text('Download an image'),
                ),
                const SizedBox(height: AppSpacing.page * 1.5),
                Text('Most recent', style: theme.textTheme.titleMedium),
                const SizedBox(height: AppSpacing.gap),
                ListenableBuilder(
                  listenable: widget.history,
                  builder: (context, _) {
                    final entries = widget.history.entries;
                    if (entries.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.page),
                          child: Text(
                            'No pictures yet. The last one you recognise shows up here.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      );
                    }
                    final latest = entries.first;
                    return Card(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppSpacing.radius),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => ResultScreen(classification: latest),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.gap),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(AppSpacing.gap),
                                child: Image.memory(
                                  latest.bytes,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.gap),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(latest.top.label, style: theme.textTheme.titleMedium),
                                    Text(
                                      '${latest.top.percent} · ${latest.source.label}',
                                      style: theme.textTheme.bodyMedium?.copyWith(
                                        color: theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(Icons.chevron_right),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
            if (busy != null)
              ColoredBox(
                color: theme.colorScheme.scrim.withValues(alpha: 0.4),
                child: Center(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.page * 1.5),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: AppSpacing.page),
                          Text(busy, style: theme.textTheme.titleMedium),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
