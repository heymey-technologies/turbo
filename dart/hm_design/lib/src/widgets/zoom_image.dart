import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';

/// A picture from the web: a loading state, rounded corners, and the description read by screen
/// readers. When it cannot load (offline) the description is shown in its place with a retry, so
/// the content around it still makes sense. Tap to open it full screen and pinch to zoom.
///
/// Used for question pictures (release 2.1) and lesson pictures.
class HmZoomImage extends StatefulWidget {
  const HmZoomImage({
    super.key,
    required this.url,
    this.alt,
    this.fallbackLabel = 'Picture',
    this.maxHeight = 240,
  });

  final String url;

  /// What the picture shows. Read by screen readers and shown when it cannot load.
  final String? alt;

  /// Used when [alt] is empty.
  final String fallbackLabel;
  final double maxHeight;

  @override
  State<HmZoomImage> createState() => _HmZoomImageState();
}

class _HmZoomImageState extends State<HmZoomImage> {
  int _attempt = 0;

  String get _label {
    final alt = widget.alt?.trim();
    return alt == null || alt.isEmpty ? widget.fallbackLabel : alt;
  }

  void _open() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => _ZoomView(url: widget.url, label: _label),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 2;
    return Semantics(
      image: true,
      label: _label,
      hint: 'Opens the picture full screen',
      button: true,
      child: InkWell(
        onTap: _open,
        borderRadius: BorderRadius.circular(HmRadius.md),
        child: LayoutBuilder(
          builder: (context, c) {
            // Decode at the size shown, not the file's size: keeps memory low on 3 GB phones.
            final cacheWidth = c.maxWidth.isFinite
                ? (math.min(c.maxWidth, 1200) * dpr).round()
                : null;
            return ConstrainedBox(
              constraints: BoxConstraints(maxHeight: widget.maxHeight),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(HmRadius.md),
                child: Image.network(
                  widget.url,
                  key: ValueKey(_attempt),
                  fit: BoxFit.contain,
                  cacheWidth: cacheWidth,
                  excludeFromSemantics: true,
                  loadingBuilder: (context, child, progress) =>
                      progress == null
                      ? child
                      : Container(
                          height: 120,
                          width: double.infinity,
                          color: p.surface2,
                          alignment: Alignment.center,
                          child: CircularProgressIndicator(
                            value: progress.expectedTotalBytes == null
                                ? null
                                : progress.cumulativeBytesLoaded /
                                      progress.expectedTotalBytes!,
                          ),
                        ),
                  errorBuilder: (context, _, _) => Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(HmSpace.md),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outline,
                      ),
                      borderRadius: BorderRadius.circular(HmRadius.md),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'The picture did not load. What it shows:',
                          style: text.labelMedium,
                        ),
                        const SizedBox(height: HmSpace.xs),
                        Text(_label, style: text.bodyMedium),
                        TextButton(
                          onPressed: () => setState(() => _attempt++),
                          child: const Text('Load picture again'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ZoomView extends StatelessWidget {
  const _ZoomView({required this.url, required this.label});

  final String url;
  final String label;

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Picture')),
    body: Column(
      children: [
        Expanded(
          child: InteractiveViewer(
            minScale: 1,
            maxScale: 5,
            child: Center(
              child: Image.network(
                url,
                semanticLabel: label,
                fit: BoxFit.contain,
                errorBuilder: (context, _, _) => Padding(
                  padding: const EdgeInsets.all(HmSpace.xl),
                  child: Text(label),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(HmSpace.lg),
          child: Text(
            'Pinch to zoom. $label',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    ),
  );
}
