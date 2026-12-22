import 'dart:async';

import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/feed_models.dart';

/// Photos on a post (release 2.1): one photo at its own shape (kept between 4:5 and 1.91:1), two side by side,
/// three as one large and two small, four as a grid. Tap opens the full-screen viewer.
class PostImages extends StatelessWidget {
  const PostImages({super.key, required this.images});

  final List<PostImage> images;

  @override
  Widget build(BuildContext context) {
    if (images.isEmpty) return const SizedBox.shrink();
    final n = images.length;
    Widget tile(int i) => _Tile(
      image: images[i],
      label: n == 1
          ? 'Photo. Double tap to open'
          : 'Photo ${i + 1} of $n. Double tap to open',
      onTap: () => PhotoViewer.open(context, images, i),
    );
    const gap = SizedBox(width: 4, height: 4);
    final Widget grid = switch (n) {
      1 => AspectRatio(
        aspectRatio: images[0].aspect.clamp(0.8, 1.91),
        child: tile(0),
      ),
      2 => AspectRatio(
        aspectRatio: 2,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: tile(0)),
            gap,
            Expanded(child: tile(1)),
          ],
        ),
      ),
      3 => AspectRatio(
        aspectRatio: 1.5,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(flex: 2, child: tile(0)),
            gap,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: tile(1)),
                  gap,
                  Expanded(child: tile(2)),
                ],
              ),
            ),
          ],
        ),
      ),
      _ => AspectRatio(
        aspectRatio: 1,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final row in const [0, 2]) ...[
              if (row == 2) gap,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: tile(row)),
                    gap,
                    Expanded(child: tile(row + 1)),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    };
    return ClipRRect(
      borderRadius: BorderRadius.circular(HmRadius.md),
      child: grid,
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.image, required this.label, required this.onTap});

  final PostImage image;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    button: true,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      child: NetworkPhoto(url: image.url, fit: BoxFit.cover, decodeWidth: 900),
    ),
  );
}

/// A signed photo link with loading, failure and retry states. Signed links expire after about an hour; a
/// failure offers a retry, and reopening the feed brings fresh links.
class NetworkPhoto extends StatefulWidget {
  const NetworkPhoto({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.decodeWidth,
  });

  final String url;
  final BoxFit fit;
  final int? decodeWidth;

  @override
  State<NetworkPhoto> createState() => _NetworkPhotoState();
}

class _NetworkPhotoState extends State<NetworkPhoto> {
  int _attempt = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    return ColoredBox(
      color: p.surface2,
      child: Image.network(
        widget.url,
        key: ValueKey('${widget.url}#$_attempt'),
        fit: widget.fit,
        cacheWidth: widget.decodeWidth,
        gaplessPlayback: true,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : Center(
                child: SizedBox.square(
                  dimension: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: p.textMuted,
                    value: progress.expectedTotalBytes == null
                        ? null
                        : progress.cumulativeBytesLoaded /
                              progress.expectedTotalBytes!,
                  ),
                ),
              ),
        errorBuilder: (context, _, _) => Center(
          child: TextButton.icon(
            onPressed: () => setState(() => _attempt++),
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Photo did not load. Retry'),
          ),
        ),
      ),
    );
  }
}

/// Full-screen photos: swipe between them, pinch to zoom, close with the button or the back gesture.
class PhotoViewer extends StatefulWidget {
  const PhotoViewer({super.key, required this.images, required this.initial});

  final List<PostImage> images;
  final int initial;

  static Future<void> open(
    BuildContext context,
    List<PostImage> images,
    int initial,
  ) => Navigator.of(context).push(
    PageRouteBuilder<void>(
      opaque: true,
      transitionDuration: HmModes.reduceMotion(context)
          ? Duration.zero
          : HmMotion.screenTransition,
      pageBuilder: (_, _, _) => PhotoViewer(images: images, initial: initial),
      transitionsBuilder: (_, a, _, child) =>
          FadeTransition(opacity: a, child: child),
    ),
  );

  @override
  State<PhotoViewer> createState() => _PhotoViewerState();
}

class _PhotoViewerState extends State<PhotoViewer> {
  late final _pages = PageController(initialPage: widget.initial);
  late int _at = widget.initial;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = widget.images.length;
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: n > 1 ? Text('${_at + 1} of $n') : null,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
      ),
      body: PageView.builder(
        controller: _pages,
        itemCount: n,
        onPageChanged: (i) => setState(() => _at = i),
        itemBuilder: (_, i) => Semantics(
          image: true,
          label: 'Photo ${i + 1} of $n',
          child: InteractiveViewer(
            maxScale: 4,
            child: Center(
              child: NetworkPhoto(
                url: widget.images[i].url,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Calls [onSeen] once when at least half of [child] has stayed inside the scrolling viewport for [after]
/// (release 2.1 impressions: one second). No package needed: it measures against the nearest Scrollable.
class SeenOnScreen extends StatefulWidget {
  const SeenOnScreen({
    super.key,
    required this.child,
    required this.onSeen,
    this.after = const Duration(seconds: 1),
  });

  final Widget child;
  final VoidCallback onSeen;
  final Duration after;

  @override
  State<SeenOnScreen> createState() => _SeenOnScreenState();
}

class _SeenOnScreenState extends State<SeenOnScreen> {
  ScrollPosition? _position;
  Timer? _timer;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_check);
      _position = next?..addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  @override
  void dispose() {
    _timer?.cancel();
    _position?.removeListener(_check);
    super.dispose();
  }

  bool _visibleEnough() {
    if (!mounted) return false;
    final box = context.findRenderObject();
    if (box is! RenderBox ||
        !box.attached ||
        !box.hasSize ||
        box.size.height == 0) {
      return false;
    }
    final rect = box.localToGlobal(Offset.zero) & box.size;
    Rect? view;
    final scrollable = Scrollable.maybeOf(context);
    final sBox = scrollable?.context.findRenderObject();
    if (sBox is RenderBox && sBox.attached && sBox.hasSize) {
      view = sBox.localToGlobal(Offset.zero) & sBox.size;
    } else {
      view = Offset.zero & MediaQuery.sizeOf(context);
    }
    final overlap = rect.intersect(view);
    if (overlap.isEmpty || overlap.height <= 0) return false;
    // Tall posts count when they fill half the viewport.
    final needed =
        (rect.height < view.height ? rect.height : view.height) * 0.5;
    return overlap.height >= needed;
  }

  void _check() {
    if (_done) return;
    if (_visibleEnough()) {
      _timer ??= Timer(widget.after, () {
        _timer = null;
        if (_done || !_visibleEnough()) return;
        _done = true;
        widget.onSeen();
      });
    } else {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
