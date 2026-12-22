// Finance > Plans and prices: products live in the database. Everyone in Finance sees them; only ADMIN edits.
// A price change asks for the product code to be typed back. Every edit is audited by the API.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';
import 'promo_editor.dart';

final deskProductsProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).deskProducts(),
);

String _rupees(num paise) =>
    '₹${(paise / 100).toStringAsFixed(paise % 100 == 0 ? 0 : 2)}';

class PlansCard extends ConsumerWidget {
  const PlansCard({super.key, required this.isAdmin});
  final bool isAdmin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(deskProductsProvider);
    return DeskCard(
      title: 'Plans and prices',
      subtitle: isAdmin
          ? 'Prices are in rupees and final: nothing is added at checkout. Changing a price asks you '
                'to type the product code.'
          : 'Only Admins change plans and prices.',
      child: data.when(
        loading: () => const DeskLoading(),
        error: (e, _) => DeskState.error(
          message: e is HmApiException ? e.message : 'Something went wrong.',
          onAction: () => ref.invalidate(deskProductsProvider),
        ),
        data: (d) {
          final items = [
            for (final p in (d['items'] as List? ?? const []))
              if (p is Map) Map<String, dynamic>.from(p),
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${d['priceNote'] ?? ''}'),
              for (final p in items)
                ListTile(
                  key: Key('product-${p['id']}'),
                  contentPadding: EdgeInsets.zero,
                  title: Text('${p['title']}'),
                  subtitle: Text(
                    '${p['id']} · '
                    '${p['active'] == true ? 'on sale' : 'switched off'}'
                    '${p['recurring'] == true ? ' · auto-renew · Razorpay plan: ${p['razorpayPlanId'] ?? 'created on first sale'}' : ''}'
                    '${_promoLine(p)}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _rupees(
                          (p['effectivePricePaise'] as num?) ??
                              (p['pricePaise'] as num?) ??
                              0,
                        ),
                      ),
                      if (isAdmin)
                        IconButton(
                          key: Key('promo-${p['id']}'),
                          tooltip: 'Promo for ${p['id']}',
                          icon: const Icon(Icons.sell_outlined),
                          onPressed: () => showDialog<bool>(
                            context: context,
                            builder: (_) => PromoEditor(product: p),
                          ).then((_) => ref.invalidate(deskProductsProvider)),
                        ),
                    ],
                  ),
                  onTap: isAdmin
                      ? () => showDialog<void>(
                          context: context,
                          builder: (_) => _EditProduct(product: p),
                        ).then((_) => ref.invalidate(deskProductsProvider))
                      : null,
                ),
            ],
          );
        },
      ),
    );
  }
}

/// "· promo 23% off until 9 Dec" while a promo runs, or "· promo ended, back at the original price" after it.
String _promoLine(Map<String, dynamic> p) {
  final list = (p['listPricePaise'] as num?)?.toInt();
  if (list == null) return '';
  if (p['promoActive'] == true) {
    final price = (p['pricePaise'] as num).toInt();
    final off = ((list - price) * 100) ~/ list;
    final end = DateTime.tryParse('${p['promoEndsAt'] ?? ''}');
    return ' · promo $off% off ${end == null ? 'with no end time' : 'until ${promoEndText(end)}'}';
  }
  return ' · promo ended, charging the original ${_rupees(list)}';
}

class _EditProduct extends ConsumerStatefulWidget {
  const _EditProduct({required this.product});
  final Map<String, dynamic> product;
  @override
  ConsumerState<_EditProduct> createState() => _EditProductState();
}

class _EditProductState extends ConsumerState<_EditProduct> {
  late final _title = TextEditingController(text: '${widget.product['title']}');
  late final _desc = TextEditingController(
    text: '${widget.product['description']}',
  );
  late final _price = TextEditingController(
    text: (((widget.product['pricePaise'] as num?) ?? 0) / 100).toString(),
  );
  final _confirm = TextEditingController();
  late bool _active = widget.product['active'] == true;
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    _confirm.dispose();
    super.dispose();
  }

  int? get _newPaise {
    final r = double.tryParse(_price.text.trim());
    return r == null ? null : (r * 100).round();
  }

  bool get _priceChanged => _newPaise != widget.product['pricePaise'];

  Future<void> _save() async {
    final paise = _newPaise;
    if (paise == null) {
      setState(() => _error = 'Enter the price in rupees.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final p = widget.product;
    try {
      await ref
          .read(hmApiProvider)
          .updateDeskProduct(
            '${p['id']}',
            title: _title.text.trim() == p['title'] ? null : _title.text.trim(),
            description: _desc.text.trim() == p['description']
                ? null
                : _desc.text.trim(),
            pricePaise: _priceChanged ? paise : null,
            active: _active == (p['active'] == true) ? null : _active,
            confirm: _priceChanged ? _confirm.text.trim() : null,
          );
      if (mounted) Navigator.pop(context);
    } on Object catch (e) {
      setState(() {
        _busy = false;
        _error = e is HmApiException ? e.message : 'Something went wrong.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text('Edit ${widget.product['id']}'),
    content: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('product-title'),
            controller: _title,
            decoration: const InputDecoration(labelText: 'Title'),
          ),
          TextField(
            key: const Key('product-description'),
            controller: _desc,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          TextField(
            key: const Key('product-price'),
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Price in rupees (what the learner pays)',
            ),
          ),
          if (_priceChanged)
            TextField(
              key: const Key('product-confirm'),
              controller: _confirm,
              decoration: InputDecoration(
                labelText: 'Type ${widget.product['id']} to confirm the price',
              ),
            ),
          SwitchListTile(
            key: const Key('product-active'),
            contentPadding: EdgeInsets.zero,
            title: const Text('On sale'),
            value: _active,
            onChanged: (v) => setState(() => _active = v),
          ),
          if (_error != null)
            Text(_error!, style: const TextStyle(color: DeskColors.danger)),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: _busy ? null : () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      FilledButton(onPressed: _busy ? null : _save, child: const Text('Save')),
    ],
  );
}
