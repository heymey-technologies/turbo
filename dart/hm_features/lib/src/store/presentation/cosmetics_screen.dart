import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';
import '../../profile/application/profile_controller.dart';
import '../application/cosmetics_controller.dart';
import '../domain/cosmetic_models.dart';
import 'store_screens.dart';

/// The three shelves of the store and the catalogue kinds each one holds.
enum CosmeticShelf {
  frames('Frames', ['frame']),
  skins('Skins', ['skin', 'theme', 'map_skin']),
  backgrounds('Backgrounds', ['background']);

  const CosmeticShelf(this.label, this.kinds);
  final String label;
  final List<String> kinds;
}

/// What the one button on a card or in the try-on sheet does right now.
enum CosmeticAction { equipped, equip, buy, short, getPro, locked }

/// Works out the one action for [item]. Pure, so the card, the sheet and the tests agree.
CosmeticAction cosmeticActionFor(
  CosmeticItemView item,
  CosmeticCatalogueView cat,
) {
  if (item.owned) {
    return item.equipped ? CosmeticAction.equipped : CosmeticAction.equip;
  }
  if (item.proOnly) return CosmeticAction.getPro;
  if (!item.canBuy) return CosmeticAction.locked;
  final need = item.paidWithSparks
      ? (item.priceSparks ?? 0) - cat.sparks
      : (item.pricePoints ?? 0) - cat.points;
  return need > 0 ? CosmeticAction.short : CosmeticAction.buy;
}

/// The label on the button for [a].
String cosmeticActionLabel(CosmeticAction a) => switch (a) {
  CosmeticAction.equipped => 'Equipped',
  CosmeticAction.equip => 'Equip',
  CosmeticAction.buy || CosmeticAction.short => 'Get',
  CosmeticAction.getPro => 'Get Pro',
  CosmeticAction.locked => 'Locked',
};

/// One short line about the price: Free, Points, Sparks, Part of Pro or how to unlock it.
String cosmeticPriceLine(CosmeticItemView i) {
  if (i.owned) return 'Yours';
  if (i.proOnly) return 'Part of Pro';
  return switch (i.unlockRule) {
    'free' => 'Free',
    'points' => '${i.pricePoints ?? 0} Points',
    'sparks' => '${i.priceSparks ?? 0} Sparks',
    _ => i.lockedReason ?? 'Locked',
  };
}

/// Rarest first, then A to Z.
List<CosmeticItemView> sortedByRarity(Iterable<CosmeticItemView> items) {
  final list = items.toList();
  list.sort((a, b) {
    final r = HmRarity.parse(
      b.rarity,
    ).index.compareTo(HmRarity.parse(a.rarity).index);
    return r != 0 ? r : a.name.toLowerCase().compareTo(b.name.toLowerCase());
  });
  return list;
}

/// Skins and frames. A live preview of your avatar on top, three shelves (Frames, Skins, Backgrounds) and an even grid
/// of cards. Tap a card to try the item on your avatar; the button on a card does the one thing that fits (Get, Equip,
/// Equipped, Get Pro). Cosmetics only: Sparks are bought with money and never won, and Pro items say Part of Pro.
class CosmeticsScreen extends ConsumerStatefulWidget {
  const CosmeticsScreen({super.key});

  @override
  ConsumerState<CosmeticsScreen> createState() => _CosmeticsScreenState();
}

class _CosmeticsScreenState extends ConsumerState<CosmeticsScreen> {
  CosmeticShelf _shelf = CosmeticShelf.frames;

  Future<void> _askPro(CosmeticItemView item) async {
    final see = await showDialog<bool>(
      context: context,
      builder: (_) => HmDialog(
        title: Text('${item.name} is part of Pro'),
        content: const Text(
          'Pro unlocks avatar backgrounds, premium frames and skins. You can '
          'still try it on your avatar first.',
        ),
        actions: [
          TextButton(
            key: const Key('pro-ask-not-now'),
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Not now'),
          ),
          FilledButton(
            key: const Key('pro-ask-see'),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('See Pro'),
          ),
        ],
      ),
    );
    if (see != true || !mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const StoreScreen()));
  }

  Future<void> _buy(CosmeticItemView item, CosmeticCatalogueView cat) async {
    final toast = HmToast.of(context);
    if (item.paidWithSparks) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => _SparksConfirm(item: item, balance: cat.sparks),
      );
      if (ok != true || !mounted) return;
    }
    final result = await ref.read(cosmeticActionsProvider.notifier).buy(item);
    if (!mounted) return;
    if (result.ok) {
      unawaited(HapticFeedback.mediumImpact());
      toast.show(
        '${item.name} is yours. Equip it whenever you like.',
        kind: HmToastKind.success,
      );
    } else {
      toast.show(result.message!, kind: HmToastKind.error);
    }
  }

  Future<void> _equip(CosmeticItemView item, {required bool on}) async {
    final toast = HmToast.of(context);
    if (on && item.proOnly && !item.owned) return _askPro(item);
    final result = await ref
        .read(cosmeticActionsProvider.notifier)
        .equip(item.kind, on ? item : null);
    if (!mounted) return;
    if (!result.ok && result.message!.contains('Pro')) return _askPro(item);
    if (result.ok) {
      unawaited(HapticFeedback.selectionClick());
      toast.show(
        on ? '${item.name} is on.' : '${item.name} is off.',
        kind: HmToastKind.success,
      );
    } else {
      toast.show(result.message!, kind: HmToastKind.error);
    }
  }

  /// Runs the one action of [a] for [item].
  Future<void> _run(
    CosmeticItemView item,
    CosmeticAction a,
    CosmeticCatalogueView cat,
  ) async {
    switch (a) {
      case CosmeticAction.buy:
        await _buy(item, cat);
      case CosmeticAction.equip:
        await _equip(item, on: true);
      case CosmeticAction.getPro:
        await _askPro(item);
      case CosmeticAction.equipped:
      case CosmeticAction.short:
      case CosmeticAction.locked:
        break;
    }
  }

  void _open(CosmeticItemView item) {
    final me = ref.read(meProvider).value;
    showHmSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheet) => Consumer(
        builder: (context, ref, _) {
          // Read the live catalogue so the sheet follows a purchase or an equip.
          final cat = ref.watch(cosmeticsProvider).value;
          final live = cat == null
              ? item
              : cat.items.firstWhere(
                  (i) => i.key == item.key,
                  orElse: () => item,
                );
          return TryOnSheet(
            item: live,
            catalogue: cat,
            avatarKey: me?.avatarKey,
            name: me?.nickname ?? '',
            busy: ref.watch(cosmeticActionsProvider) == live.key,
            onAct: (a) async {
              if (a == CosmeticAction.equipped) {
                await _equip(live, on: false);
              } else if (cat != null) {
                await _run(live, a, cat);
              }
              if (sheet.mounted &&
                  (a == CosmeticAction.equip || a == CosmeticAction.equipped)) {
                Navigator.of(sheet).pop();
              }
            },
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cosmetics = ref.watch(cosmeticsProvider);
    return HmScreen(
      title: 'Skins and frames',
      onRefresh: () async => ref.refresh(cosmeticsProvider.future),
      body: cosmetics.when(
        loading: () => const HmSkeletonList(label: 'Loading skins and frames'),
        error: (e, _) => HmErrorView(
          message: messageOf(e),
          onRetry: () => ref.invalidate(cosmeticsProvider),
        ),
        data: (cat) => _Body(
          catalogue: cat,
          shelf: _shelf,
          onShelf: (s) => setState(() => _shelf = s),
          onOpen: _open,
          onAct: (i, a) => _run(i, a, cat),
        ),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({
    required this.catalogue,
    required this.shelf,
    required this.onShelf,
    required this.onOpen,
    required this.onAct,
  });

  final CosmeticCatalogueView catalogue;
  final CosmeticShelf shelf;
  final ValueChanged<CosmeticShelf> onShelf;
  final ValueChanged<CosmeticItemView> onOpen;
  final void Function(CosmeticItemView item, CosmeticAction a) onAct;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final busy = ref.watch(cosmeticActionsProvider);
    final me = ref.watch(meProvider).value;
    final scale = MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.5);
    final width = MediaQuery.sizeOf(context).width;
    final columns = scale >= 1.6 ? 1 : (width >= 720 ? 3 : 2);
    final shown = sortedByRarity([
      for (final i in catalogue.items)
        if (shelf.kinds.contains(i.kind)) i,
    ]);
    final frame = catalogue.equippedFrame;
    final bg = catalogue.equippedBackground;
    final on = [?frame?.name, ?bg?.name];
    return ListView(
      padding: const EdgeInsets.all(HmSpace.lg),
      children: [
        _Header(
          key: const Key('cosmetics-header'),
          avatar: Semantics(
            label: 'Your avatar with what you have on',
            child: HmAvatar(
              key: const Key('cosmetics-hero-avatar'),
              avatarKey: me?.avatarKey,
              name: me?.nickname ?? '',
              size: 96,
              decor: decorOf(frame, bg),
            ),
          ),
          line: on.isEmpty ? 'Nothing on yet' : 'On now: ${on.join(', ')}',
          points: catalogue.points,
          sparks: catalogue.sparks,
          level: catalogue.level,
        ),
        const SizedBox(height: HmSpace.md),
        Text(
          'Looks only. Points come from checking in, studying and games. '
          'Sparks are bought with money and never won.',
          key: const Key('cosmetics-honest'),
          style: text.bodySmall?.copyWith(color: p.textMuted),
        ),
        const SizedBox(height: HmSpace.lg),
        Wrap(
          spacing: HmSpace.sm,
          runSpacing: HmSpace.sm,
          children: [
            for (final s in CosmeticShelf.values)
              ConstrainedBox(
                constraints: const BoxConstraints(
                  minHeight: HmSizes.minTapTarget,
                ),
                child: ChoiceChip(
                  key: Key('shelf-${s.name}'),
                  label: Text(s.label),
                  selected: shelf == s,
                  onSelected: (_) => onShelf(s),
                ),
              ),
          ],
        ),
        const SizedBox(height: HmSpace.lg),
        AnimatedSwitcher(
          duration: hmMotionOff(context)
              ? Duration.zero
              : const Duration(milliseconds: 200),
          child: shown.isEmpty
              ? HmEmptyView(
                  key: ValueKey('empty-${shelf.name}'),
                  title: 'Nothing here yet',
                  message:
                      'We have not added any ${shelf.label.toLowerCase()} yet. Check back after the next update.',
                )
              : GridView.builder(
                  key: ValueKey('grid-${shelf.name}'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: shown.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: HmSpace.md,
                    crossAxisSpacing: HmSpace.md,
                    // Every card is the same height. It grows with the text size so 200% text still fits.
                    mainAxisExtent: 250 + 90 * (scale - 1),
                  ),
                  itemBuilder: (_, n) {
                    final item = shown[n];
                    final a = cosmeticActionFor(item, catalogue);
                    return CosmeticCard(
                      key: Key('item-${item.key}'),
                      item: item,
                      action: a,
                      avatarKey: me?.avatarKey,
                      name: me?.nickname ?? '',
                      busy: busy == item.key,
                      enabled: busy == null,
                      onOpen: () => onOpen(item),
                      onAct: () => onAct(item, a),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    super.key,
    required this.avatar,
    required this.line,
    required this.points,
    required this.sparks,
    required this.level,
  });

  final Widget avatar;
  final String line;
  final int points;
  final int sparks;
  final int level;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(HmSpace.lg),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(HmRadius.xl),
        border: Border.all(color: p.outline),
      ),
      child: Row(
        children: [
          avatar,
          const SizedBox(width: HmSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line,
                  key: const Key('cosmetics-on-now'),
                  style: text.titleSmall?.copyWith(fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: HmSpace.sm),
                Wrap(
                  spacing: HmSpace.sm,
                  runSpacing: HmSpace.sm,
                  children: [
                    HmTag(
                      key: const Key('cosmetics-points'),
                      label: '$points Points',
                      icon: Icons.stars_rounded,
                    ),
                    HmTag(
                      key: const Key('cosmetics-sparks'),
                      label: '$sparks Sparks',
                      icon: Icons.auto_awesome_rounded,
                    ),
                    HmTag(label: 'Level $level'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// One store card. Every card has the same size, radius, preview area, name, rarity chip, price line and one button.
class CosmeticCard extends StatelessWidget {
  const CosmeticCard({
    super.key,
    required this.item,
    required this.action,
    required this.avatarKey,
    required this.name,
    required this.busy,
    required this.enabled,
    required this.onOpen,
    required this.onAct,
  });

  final CosmeticItemView item;
  final CosmeticAction action;
  final String? avatarKey;
  final String name;
  final bool busy;
  final bool enabled;
  final VoidCallback onOpen;
  final VoidCallback onAct;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final rarity = HmRarity.parse(item.rarity);
    final equipped = action == CosmeticAction.equipped;
    final live =
        action == CosmeticAction.buy ||
        action == CosmeticAction.equip ||
        action == CosmeticAction.getPro;
    final price = cosmeticPriceLine(item);
    return Semantics(
      container: true,
      label:
          '${item.name}, ${cosmeticKindSingular[item.kind] ?? item.kind}, '
          '${cosmeticRarityLabels[item.rarity] ?? item.rarity}. $price.'
          '${equipped ? ' Equipped.' : ''}',
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HmRadius.lg),
          side: BorderSide(
            color: equipped ? p.primary : p.outline,
            width: equipped ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(HmSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: InkWell(
                  key: Key('open-${item.key}'),
                  borderRadius: BorderRadius.circular(HmRadius.md),
                  onTap: onOpen,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 84,
                        child: Center(
                          child: CosmeticPreview(
                            item: item,
                            avatarKey: avatarKey,
                            name: name,
                            size: 72,
                          ),
                        ),
                      ),
                      const SizedBox(height: HmSpace.sm),
                      Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: text.titleSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Center(
                        child: HmTag(
                          label:
                              cosmeticRarityLabels[item.rarity] ?? item.rarity,
                          dense: true,
                          icon: rarity.animated
                              ? Icons.auto_awesome_rounded
                              : null,
                        ),
                      ),
                      const SizedBox(height: HmSpace.xs),
                      Text(
                        price,
                        key: Key('price-${item.key}'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: text.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: HmSpace.sm),
              HmChunkyButton(
                key: Key('act-${item.key}'),
                label: cosmeticActionLabel(action),
                tone: live ? HmButtonTone.primary : HmButtonTone.secondary,
                busy: busy,
                icon: item.proOnly && action == CosmeticAction.getPro
                    ? Icons.workspace_premium_rounded
                    : equipped
                    ? Icons.check_rounded
                    : null,
                onPressed: enabled && live ? onAct : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Try the item on your own avatar. One clear button; drag down to close. Nothing is bought or saved by looking.
class TryOnSheet extends StatelessWidget {
  const TryOnSheet({
    super.key,
    required this.item,
    required this.catalogue,
    required this.avatarKey,
    required this.name,
    required this.busy,
    required this.onAct,
  });

  final CosmeticItemView item;
  final CosmeticCatalogueView? catalogue;
  final String? avatarKey;
  final String name;
  final bool busy;
  final ValueChanged<CosmeticAction> onAct;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final cat = catalogue;
    final a = cat == null
        ? CosmeticAction.locked
        : cosmeticActionFor(item, cat);
    final wearable = item.kind == 'frame' || item.kind == 'background';
    // The item on top of whatever else is on now.
    final decor = !wearable
        ? null
        : item.kind == 'frame'
        ? decorOf(item, cat?.equippedBackground)
        : decorOf(cat?.equippedFrame, item);
    final need = a == CosmeticAction.short
        ? (item.paidWithSparks
              ? 'You need ${(item.priceSparks ?? 0) - (cat?.sparks ?? 0)} more Sparks. Sparks are bought with money and never won.'
              : 'You need ${(item.pricePoints ?? 0) - (cat?.points ?? 0)} more Points. Check in daily and study to earn them.')
        : null;
    final label = a == CosmeticAction.equipped
        ? 'Take off'
        : a == CosmeticAction.locked
        ? 'Close'
        : a == CosmeticAction.short
        ? 'Close'
        : cosmeticActionLabel(a);
    final VoidCallback? press =
        a == CosmeticAction.locked || a == CosmeticAction.short
        ? () => Navigator.of(context).pop()
        : (busy ? null : () => onAct(a));
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(HmSpace.lg, 0, HmSpace.lg, HmSpace.xl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: wearable
                ? Semantics(
                    label: 'Your avatar with ${item.name} on',
                    child: HmAvatar(
                      key: const Key('tryon-avatar'),
                      avatarKey: avatarKey,
                      name: name,
                      size: 144,
                      decor: decor,
                    ),
                  )
                : CosmeticPreview(
                    item: item,
                    avatarKey: avatarKey,
                    name: name,
                    size: 144,
                  ),
          ),
          const SizedBox(height: HmSpace.md),
          Text(
            item.name,
            textAlign: TextAlign.center,
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: HmSpace.xs,
            runSpacing: HmSpace.xs,
            children: [
              HmTag(
                label: cosmeticRarityLabels[item.rarity] ?? item.rarity,
                dense: true,
              ),
              HmTag(
                label: cosmeticKindSingular[item.kind] ?? item.kind,
                dense: true,
              ),
              HmTag(
                key: const Key('tryon-price'),
                label: cosmeticPriceLine(item),
                dense: true,
                icon: item.proOnly ? Icons.workspace_premium_rounded : null,
              ),
            ],
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: HmSpace.md),
            Text(
              item.description,
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ],
          if (a == CosmeticAction.locked && item.lockedReason != null) ...[
            const SizedBox(height: HmSpace.md),
            Text(
              item.lockedReason!,
              key: Key('locked-${item.key}'),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ],
          if (need != null) ...[
            const SizedBox(height: HmSpace.md),
            Text(
              need,
              key: Key('short-${item.key}'),
              textAlign: TextAlign.center,
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
          ],
          const SizedBox(height: HmSpace.lg),
          HmChunkyButton(
            key: const Key('tryon-action'),
            label: label,
            busy: busy,
            tone:
                a == CosmeticAction.equipped ||
                    a == CosmeticAction.locked ||
                    a == CosmeticAction.short
                ? HmButtonTone.secondary
                : HmButtonTone.primary,
            onPressed: press,
          ),
        ],
      ),
    );
  }
}

/// A small picture of what the item looks like: a frame around your own avatar, a lamp, a theme swatch or a map strip.
/// Drawn from the item's colours, or its artwork when staff added one.
class CosmeticPreview extends StatelessWidget {
  const CosmeticPreview({
    super.key,
    required this.item,
    this.avatarKey,
    this.name = '',
    this.size = 88,
  });

  final CosmeticItemView item;
  final String? avatarKey;
  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colours = item.palette.length >= 2
        ? item.palette
        : [context.hm.primary, context.hm.gold];
    final art = item.artworkUrl;
    if (art != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(HmRadius.md),
        child: Image.network(
          art,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _drawn(context, colours),
        ),
      );
    }
    return _drawn(context, colours);
  }

  Widget _drawn(BuildContext context, List<Color> colours) {
    switch (item.kind) {
      case 'frame':
        return HmAvatar(
          avatarKey: avatarKey,
          name: name,
          size: size,
          decor: HmAvatarDecor(
            frame: colours,
            rarity: HmRarity.parse(item.rarity),
          ),
        );
      case 'background':
        return HmAvatar(
          avatarKey: avatarKey,
          name: name,
          size: size,
          decor: HmAvatarDecor(
            background: HmAvatarBackground(
              pattern: item.collection ?? 'gradient',
              colors: colours,
              rarity: HmRarity.parse(item.rarity),
            ),
          ),
        );
      case 'skin':
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [colours.last, colours.first]),
            boxShadow: HmRarity.parse(item.rarity).animated
                ? [
                    BoxShadow(
                      color: colours.last.withValues(alpha: 0.5),
                      blurRadius: size * 0.22,
                    ),
                  ]
                : null,
          ),
          child: Icon(
            Icons.local_fire_department_rounded,
            size: size * 0.5,
            color: Colors.white,
          ),
        );
      case 'theme':
        final dark = colours.first.computeLuminance() < 0.4;
        return Container(
          width: size,
          height: size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(HmRadius.md),
            gradient: LinearGradient(
              colors: colours,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Text(
            'Aa',
            style: TextStyle(
              fontSize: size * 0.34,
              fontWeight: FontWeight.w900,
              color: dark ? Colors.white : const Color(0xFF1A1E45),
            ),
          ),
        );
      default:
        return ClipRRect(
          borderRadius: BorderRadius.circular(HmRadius.md),
          child: SizedBox(
            width: size,
            height: size,
            child: Stack(
              children: [
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: colours,
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ),
                for (final (dx, dy) in const [
                  (0.22, 0.62),
                  (0.5, 0.36),
                  (0.76, 0.58),
                ])
                  Positioned(
                    left: size * dx - 6,
                    top: size * dy - 6,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.9),
                        border: Border.all(color: colours.first, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        );
    }
  }
}

class _SparksConfirm extends StatelessWidget {
  const _SparksConfirm({required this.item, required this.balance});

  final CosmeticItemView item;
  final int balance;

  @override
  Widget build(BuildContext context) => HmDialog(
    title: Text('Buy ${item.name}?'),
    content: Text(
      'This uses ${item.priceSparks} of your $balance Sparks. Sparks cannot be '
      'cashed out. The item only changes how things look; it does not change '
      'what you can study.',
    ),
    actions: [
      TextButton(
        key: const Key('sparks-not-now'),
        onPressed: () => Navigator.pop(context, false),
        child: const Text('Not now'),
      ),
      FilledButton(
        key: const Key('sparks-confirm'),
        onPressed: () => Navigator.pop(context, true),
        child: const Text('Buy'),
      ),
    ],
  );
}
