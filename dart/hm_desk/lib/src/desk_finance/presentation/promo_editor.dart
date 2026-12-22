// Finance > Plans and prices > Promo. A promo is real: the original price, the current price, an optional label and an
// optional end time. The learner screens show a struck-through price, "N% off" and "Ends ..." only while this is set,
// so nothing here can be faked: the percentage is worked out from the two prices below, the same way the server does.
// Only ADMIN edits. The API checks every rule again and audits every change.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

/// The Desk promo calls, replaceable in tests.
typedef PromoApi = ({
  Future<Map<String, dynamic>> Function({
    required String id,
    required int listPaise,
    required int pricePaise,
    required String confirm,
    String? label,
    DateTime? endsAt,
  })
  set,
  Future<Map<String, dynamic>> Function(String id) end,
});

final promoApiProvider = Provider<PromoApi>((ref) {
  final api = ref.watch(hmApiProvider);
  return (
    set:
        ({
          required id,
          required listPaise,
          required pricePaise,
          required confirm,
          label,
          endsAt,
        }) => api.setDeskProductPromo(
          id,
          listPricePaise: listPaise,
          pricePaise: pricePaise,
          confirm: confirm,
          label: label,
          endsAt: endsAt,
        ),
    end: api.endDeskProductPromo,
  );
});

/// Rupees typed by staff ("129", "129.5", "129.50") as paise, or null when it is not a price.
int? parseRupees(String text) {
  final t = text.trim();
  if (!RegExp(r'^\d{1,7}(\.\d{1,2})?$').hasMatch(t)) return null;
  return (double.parse(t) * 100).round();
}

const promoMinPaise = 100;
const promoMaxPaise = 10000000;
const promoLabelMax = 30;

/// What staff typed, with the same rules the API enforces. Pure, so the form and the tests share one source.
class PromoDraft {
  const PromoDraft({
    required this.listPaise,
    required this.pricePaise,
    required this.label,
    required this.endsAt,
  });

  final int? listPaise;
  final int? pricePaise;
  final String label;

  /// Null means no end time.
  final DateTime? endsAt;

  /// Whole percent off, rounded down, from the two prices. Null until both are valid and the list price is higher.
  int? get percentOff {
    final l = listPaise;
    final p = pricePaise;
    if (l == null || p == null || l <= p || l <= 0) return null;
    return ((l - p) * 100) ~/ l;
  }

  /// The first thing wrong, in plain words, or null when this can be saved.
  String? validate(DateTime now) {
    final l = listPaise;
    final p = pricePaise;
    if (l == null) return 'Enter the original price in rupees.';
    if (p == null) return 'Enter the promo price in rupees.';
    if (l < promoMinPaise || l > promoMaxPaise) {
      return 'The original price must be between ₹1 and ₹1,00,000.';
    }
    if (p < promoMinPaise || p > promoMaxPaise) {
      return 'The promo price must be between ₹1 and ₹1,00,000.';
    }
    if (l <= p) {
      return 'The original price must be higher than the promo price.';
    }
    if (percentOff! < 1) return 'A promo must be at least 1% off.';
    if (label.trim().length > promoLabelMax) {
      return 'Keep the label to $promoLabelMax characters.';
    }
    final e = endsAt;
    if (e != null && !e.isAfter(now)) {
      return 'The end time must be in the future.';
    }
    return null;
  }
}

String promoRupees(int paise) =>
    '₹${(paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';

String promoEndText(DateTime d) {
  const m = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  final l = d.toLocal();
  final h = l.hour % 12 == 0 ? 12 : l.hour % 12;
  return '${l.day} ${m[l.month - 1]} ${l.year}, $h:${l.minute.toString().padLeft(2, '0')} ${l.hour < 12 ? 'am' : 'pm'}';
}

class PromoEditor extends ConsumerStatefulWidget {
  const PromoEditor({super.key, required this.product, this.clock});

  final Map<String, dynamic> product;

  /// Replaceable in tests.
  final DateTime Function()? clock;

  @override
  ConsumerState<PromoEditor> createState() => _PromoEditorState();
}

class _PromoEditorState extends ConsumerState<PromoEditor> {
  late final _list = TextEditingController(text: _initialList());
  late final _price = TextEditingController(text: _initialPrice());
  late final _label = TextEditingController(
    text: '${widget.product['promoLabel'] ?? ''}',
  );
  final _confirm = TextEditingController();
  late DateTime? _ends = DateTime.tryParse(
    '${widget.product['promoEndsAt'] ?? ''}',
  )?.toLocal();
  String? _error;
  bool _busy = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  String _rupeesText(num? paise) => paise == null
      ? ''
      : (paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2);

  // With a promo already set, start from it; otherwise the stored price is the usual "original" price.
  String _initialList() {
    final l = widget.product['listPricePaise'] as num?;
    return _rupeesText(l ?? widget.product['pricePaise'] as num?);
  }

  String _initialPrice() => widget.product['listPricePaise'] == null
      ? ''
      : _rupeesText(widget.product['pricePaise'] as num?);

  @override
  void dispose() {
    _list.dispose();
    _price.dispose();
    _label.dispose();
    _confirm.dispose();
    super.dispose();
  }

  PromoDraft get _draft => PromoDraft(
    listPaise: parseRupees(_list.text),
    pricePaise: parseRupees(_price.text),
    label: _label.text,
    endsAt: _ends,
  );

  bool get _hasPromo => widget.product['listPricePaise'] != null;

  Future<void> _pickEnd() async {
    final now = _now();
    final start = _ends ?? now.add(const Duration(days: 1));
    final date = await showDatePicker(
      context: context,
      initialDate: start.isBefore(now) ? now : start,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(start),
    );
    if (time == null || !mounted) return;
    setState(
      () => _ends = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _run(Future<void> Function() call) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await call();
      if (mounted) Navigator.pop(context, true);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = e is HmApiException
              ? e.message
              : 'Could not save. Check your connection and try again.';
        });
      }
    }
  }

  Future<void> _save() {
    final d = _draft;
    final problem = d.validate(_now());
    if (problem != null) {
      setState(() => _error = problem);
      return Future.value();
    }
    final id = '${widget.product['id']}';
    if (_confirm.text.trim() != id) {
      setState(() => _error = 'Type $id to confirm the price.');
      return Future.value();
    }
    return _run(
      () => ref
          .read(promoApiProvider)
          .set(
            id: id,
            listPaise: d.listPaise!,
            pricePaise: d.pricePaise!,
            label: d.label.trim().isEmpty ? null : d.label.trim(),
            endsAt: d.endsAt,
            confirm: _confirm.text.trim(),
          )
          .then((_) {}),
    );
  }

  Future<void> _end() => _run(
    () =>
        ref.read(promoApiProvider).end('${widget.product['id']}').then((_) {}),
  );

  @override
  Widget build(BuildContext context) {
    final d = _draft;
    final valid = d.validate(_now()) == null;
    final off = d.percentOff;
    final text = Theme.of(context).textTheme;
    final id = '${widget.product['id']}';
    return HmDialog(
      title: Text('Promo for $id'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Learners see a struck-through price, the percentage and the '
              'end time only while this promo runs. When it ends, the price '
              'goes back to the original price. People who already bought or '
              'subscribed keep what they paid.',
            ),
            TextField(
              key: const Key('promo-list'),
              controller: _list,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Original price in rupees (the real price)',
              ),
            ),
            TextField(
              key: const Key('promo-price'),
              controller: _price,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Promo price in rupees (what the learner pays)',
              ),
            ),
            TextField(
              key: const Key('promo-label'),
              controller: _label,
              maxLength: promoLabelMax,
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Label (optional), for example Launch price',
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    _ends == null
                        ? 'No end time'
                        : 'Ends ${promoEndText(_ends!)}',
                    key: const Key('promo-end-text'),
                  ),
                ),
                TextButton(
                  key: const Key('promo-pick-end'),
                  onPressed: _busy ? null : _pickEnd,
                  child: Text(_ends == null ? 'Set end time' : 'Change'),
                ),
                if (_ends != null)
                  TextButton(
                    key: const Key('promo-clear-end'),
                    onPressed: _busy
                        ? null
                        : () => setState(() => _ends = null),
                    child: const Text('No end time'),
                  ),
              ],
            ),
            const SizedBox(height: HmSpace.sm),
            Container(
              key: const Key('promo-preview'),
              padding: const EdgeInsets.all(HmSpace.md),
              decoration: BoxDecoration(
                border: Border.all(color: DeskColors.border),
                borderRadius: BorderRadius.circular(HmRadius.md),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What learners will see', style: text.labelMedium),
                  const SizedBox(height: HmSpace.xs),
                  if (!valid)
                    const Text('Fix the form to see the preview.')
                  else ...[
                    Wrap(
                      spacing: HmSpace.sm,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          promoRupees(d.pricePaise!),
                          style: text.titleLarge?.copyWith(
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        Text(
                          promoRupees(d.listPaise!),
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        Text('$off% off', key: const Key('promo-preview-off')),
                      ],
                    ),
                    if (d.label.trim().isNotEmpty) Text(d.label.trim()),
                    if (_ends != null) Text('Ends ${promoEndText(_ends!)}'),
                  ],
                ],
              ),
            ),
            TextField(
              key: const Key('promo-confirm'),
              controller: _confirm,
              onChanged: (_) => setState(() => _error = null),
              decoration: InputDecoration(
                labelText: 'Type $id to confirm the price',
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: HmSpace.sm),
                child: Text(
                  _error!,
                  key: const Key('promo-error'),
                  style: const TextStyle(color: DeskColors.danger),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _busy ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        if (_hasPromo)
          TextButton(
            key: const Key('promo-end'),
            onPressed: _busy ? null : _end,
            child: const Text('End promo now'),
          ),
        FilledButton(
          key: const Key('promo-save'),
          onPressed: _busy || !valid ? null : _save,
          child: const Text('Save promo'),
        ),
      ],
    );
  }
}
