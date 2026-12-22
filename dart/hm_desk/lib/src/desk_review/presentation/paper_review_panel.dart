// What the papers pipeline knows about a draft question: how sure the reader was, a possible duplicate, a suggested
// topic (the reviewer accepts it), the other-language text, and how far the paper got (crawl -> OCR -> parse).
// Colour is never the only signal: every chip carries words.
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

const _scripts = {
  'ta': 'Tamil',
  'hi': 'Hindi',
  'te': 'Telugu',
  'kn': 'Kannada',
  'ml': 'Malayalam',
  'bn': 'Bengali',
  'mr': 'Marathi',
  'gu': 'Gujarati',
  'pa': 'Punjabi',
  'or': 'Odia',
  'ur': 'Urdu',
};

/// Confidence band: below 60% a reviewer should read the PDF; 60 to 85% a quick check; above that it is likely right.
(String, Color) confidenceBand(double c) {
  final pct = (c * 100).round();
  if (c < 0.6) return ('Confidence $pct% · check closely', DeskColors.danger);
  if (c < 0.85) return ('Confidence $pct% · quick check', DeskColors.warning);
  return ('Confidence $pct%', DeskColors.success);
}

String _flagText(String f) {
  final name = f.split(':').first.replaceAll('_', ' ');
  return name[0].toUpperCase() + name.substring(1);
}

class PaperReviewPanel extends StatefulWidget {
  const PaperReviewPanel({
    super.key,
    required this.review,
    required this.pending,
    required this.onAcceptTopic,
  });
  final Map<String, dynamic> review;
  final bool pending;

  /// Called with the topic id the reviewer accepts.
  final Future<void> Function(String topicId) onAcceptTopic;

  @override
  State<PaperReviewPanel> createState() => _PaperReviewPanelState();
}

class _PaperReviewPanelState extends State<PaperReviewPanel> {
  bool _other = false;
  bool _busy = false;

  Map<String, dynamic>? _m(String k) {
    final v = widget.review[k];
    return v is Map ? Map<String, dynamic>.from(v) : null;
  }

  @override
  Widget build(BuildContext context) {
    final r = widget.review;
    final text = Theme.of(context).textTheme;
    final conf = (r['confidence'] as num?)?.toDouble();
    final dup = _m('duplicate');
    final topic = _m('topic');
    final other = _m('other');
    final paper = _m('paper');
    final flags = [for (final f in (r['flags'] as List? ?? const [])) '$f'];
    final band = conf == null ? null : confidenceBand(conf);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            if (band != null)
              DeskChip(
                band.$1,
                color: band.$2,
                key: const Key('pq-confidence'),
              ),
            if (dup != null)
              DeskChip(
                dup['score'] == null
                    ? 'Possible duplicate'
                    : 'Possible duplicate · ${((dup['score'] as num) * 100).round()}% alike',
                color: DeskColors.info,
                key: const Key('pq-duplicate'),
              ),
            if (r['ocr'] == true)
              const DeskChip('Read from a scan', color: DeskColors.muted),
            for (final f in flags)
              DeskChip(_flagText(f), color: DeskColors.muted),
          ],
        ),
        if (topic != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  topic['confirmed'] == true
                      ? 'Topic: ${topic['name']} (confirmed)'
                      : 'Suggested topic: ${topic['name']}'
                            '${topic['confidence'] == null ? '' : ' (${((topic['confidence'] as num) * 100).round()}% sure)'}',
                  style: text.bodyMedium,
                ),
              ),
              if (widget.pending && topic['confirmed'] != true)
                TextButton(
                  key: const Key('pq-topic-accept'),
                  onPressed: _busy
                      ? null
                      : () async {
                          setState(() => _busy = true);
                          try {
                            await widget.onAcceptTopic('${topic['id']}');
                          } finally {
                            if (mounted) setState(() => _busy = false);
                          }
                        },
                  child: const Text('Accept topic'),
                ),
            ],
          ),
        ],
        if (other != null) ...[
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: const Key('pq-other-toggle'),
              onPressed: () => setState(() => _other = !_other),
              icon: Icon(_other ? Icons.expand_less : Icons.translate),
              label: Text(
                '${_other ? 'Hide' : 'Show'} '
                '${_scripts['${other['script']}'] ?? 'other language'} text',
              ),
            ),
          ),
          if (_other)
            Container(
              key: const Key('pq-other-text'),
              width: double.infinity,
              padding: const EdgeInsets.all(HmSpace.md),
              decoration: BoxDecoration(
                color: DeskColors.raised,
                borderRadius: BorderRadius.circular(HmRadius.sm),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SelectableText('${other['stem']}', style: text.bodyMedium),
                  for (final e in Map<String, dynamic>.from(
                    other['options'] as Map? ?? const {},
                  ).entries)
                    SelectableText(
                      '${e.key}. ${e.value}',
                      style: text.bodySmall,
                    ),
                ],
              ),
            ),
        ],
        if (paper != null) ...[
          const SizedBox(height: 8),
          _Stages(paper: paper),
        ],
      ],
    );
  }
}

class _Stages extends StatelessWidget {
  const _Stages({required this.paper});
  final Map<String, dynamic> paper;

  @override
  Widget build(BuildContext context) {
    final stages = Map<String, dynamic>.from(paper['stages'] as Map);
    final text = Theme.of(context).textTheme;
    const names = {'crawl': 'Crawl', 'ocr': 'OCR', 'parse': 'Parse'};
    (IconData, Color, String) look(String s) => switch (s) {
      'done' => (Icons.check_circle_outline, DeskColors.success, 'done'),
      'failed' => (Icons.error_outline, DeskColors.danger, 'failed'),
      'skipped' => (
        Icons.remove_circle_outline,
        DeskColors.muted,
        'not needed',
      ),
      _ => (Icons.hourglass_empty, DeskColors.warning, 'waiting'),
    };
    final read = paper['questionCount'];
    final expected = paper['expectedCount'];
    return Column(
      key: const Key('pq-stages'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 6,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final k in const ['crawl', 'ocr', 'parse']) ...[
              Builder(
                builder: (_) {
                  final (icon, color, word) = look('${stages[k]}');
                  return Semantics(
                    label: '${names[k]} $word',
                    excludeSemantics: true,
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(icon, size: 16, color: color),
                        const SizedBox(width: 4),
                        Text('${names[k]} $word', style: text.bodySmall),
                      ],
                    ),
                  );
                },
              ),
              if (k != 'parse')
                const Icon(
                  Icons.chevron_right,
                  size: 16,
                  color: DeskColors.muted,
                ),
            ],
          ],
        ),
        if (expected is num && expected > 0)
          Text(
            'Paper: $read of $expected questions read',
            style: text.bodySmall,
          ),
      ],
    );
  }
}
