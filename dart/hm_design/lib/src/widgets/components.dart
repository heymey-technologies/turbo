import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'buttons.dart';

/// The compact button for dense screens (Desk, settings rows, dialog actions). The chunky buttons stay
/// the one big action on a learner screen; this is everything else, with the same colours, radius and
/// 48 dp target, so the app and Desk press the same way.
class HmButton extends StatelessWidget {
  const HmButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tone = HmButtonTone.primary,
    this.outlined = false,
    this.busy = false,
    this.semanticLabel,
  });

  /// A quiet outlined action ("Cancel", "Export CSV").
  const HmButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.semanticLabel,
  }) : tone = HmButtonTone.secondary,
       outlined = true;

  /// A destructive action ("Remove", "Refund"). Filled red, so it never looks like the main action.
  const HmButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.busy = false,
    this.semanticLabel,
  }) : tone = HmButtonTone.danger,
       outlined = false;

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final HmButtonTone tone;
  final bool outlined;

  /// Shows a spinner in place of the icon and ignores taps while work runs.
  final bool busy;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final (Color bg, Color fg) = switch (tone) {
      HmButtonTone.primary => (p.primary, p.onPrimary),
      HmButtonTone.gold => (p.gold, p.onGold),
      HmButtonTone.danger => (p.error, const Color(0xFF1C0A08)),
      HmButtonTone.secondary => (p.surface2, p.text),
    };
    final ink = outlined ? p.text : fg;
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (busy)
          HmSpinner(size: 16, color: ink)
        else if (icon != null)
          Icon(icon, size: 18, color: ink),
        if (busy || icon != null) const SizedBox(width: HmSpace.sm),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HmRadius.md),
    );
    const pad = EdgeInsets.symmetric(
      horizontal: HmSpace.lg + HmSpace.xs,
      vertical: HmSpace.md,
    );
    final text = Theme.of(context).textTheme.labelLarge;
    final tap = busy ? null : onPressed;
    final Widget button = outlined
        ? OutlinedButton(
            onPressed: tap,
            style: OutlinedButton.styleFrom(
              padding: pad,
              shape: shape,
              foregroundColor: p.text,
              textStyle: text,
              side: BorderSide(
                color: p.textMuted.withValues(alpha: 0.55),
                width: HmBauhaus.strokeSmall,
              ),
            ),
            child: child,
          )
        : FilledButton(
            onPressed: tap,
            style: FilledButton.styleFrom(
              padding: pad,
              shape: shape,
              backgroundColor: bg,
              foregroundColor: fg,
              disabledBackgroundColor: p.disabled,
              disabledForegroundColor: p.onDisabled,
              textStyle: text,
            ),
            child: child,
          );
    return Semantics(
      button: true,
      enabled: tap != null,
      label: semanticLabel ?? label,
      excludeSemantics: true,
      onTap: tap,
      child: button,
    );
  }
}

/// The one inline progress spinner: small, in the theme's action colour, labelled for screen readers.
class HmSpinner extends StatelessWidget {
  const HmSpinner({super.key, this.size = 24, this.color, this.label});

  final double size;
  final Color? color;

  /// Read out by screen readers; null keeps the spinner silent (when the button label already says it).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final spinner = SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: size <= 20 ? 2 : 3,
        color: color ?? context.hm.primary,
        strokeCap: StrokeCap.round,
      ),
    );
    return label == null
        ? ExcludeSemantics(child: spinner)
        : Semantics(label: label, liveRegion: true, child: spinner);
  }
}

/// A text field with a visible label above it, helper or error text under it, and the theme's input
/// look. Use it for every form field so labels never live only in the placeholder.
class HmTextField extends StatelessWidget {
  const HmTextField({
    super.key,
    required this.label,
    this.controller,
    this.hint,
    this.helper,
    this.error,
    this.icon,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.obscure = false,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;
  final TextEditingController? controller;
  final String? hint, helper, error;
  final IconData? icon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int? maxLines;
  final int? minLines;
  final int? maxLength;
  final bool obscure, enabled, autofocus;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final t = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: HmSpace.xs + HmSpace.xxs),
          child: Text(
            label,
            style: t.labelMedium?.copyWith(color: p.textMuted),
          ),
        ),
        TextField(
          controller: controller,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          maxLines: obscure ? 1 : maxLines,
          minLines: minLines,
          maxLength: maxLength,
          obscureText: obscure,
          enabled: enabled,
          autofocus: autofocus,
          style: t.bodyLarge,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helper,
            errorText: error,
            helperMaxLines: 3,
            errorMaxLines: 3,
            prefixIcon: icon == null ? null : Icon(icon, color: p.textMuted),
          ),
        ),
      ],
    );
  }
}

/// A list row with an optional icon badge, a title, one supporting line and a trailing widget. At least
/// 56 dp tall, the whole row is one tap target and one screen-reader node.
class HmListTile extends StatelessWidget {
  const HmListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.iconColor,
    this.leading,
    this.trailing,
    this.onTap,
    this.destructive = false,
    this.dense = false,
  });

  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? iconColor;

  /// Overrides [icon] (an avatar, a checkbox).
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;

  /// Paints the title red (Delete account, Sign out everywhere).
  final bool destructive;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final t = Theme.of(context).textTheme;
    final tint = destructive ? p.onErrorTint : (iconColor ?? p.primaryText);
    final lead =
        leading ??
        (icon == null
            ? null
            : Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Color.alphaBlend(
                    tint.withValues(alpha: 0.14),
                    p.surface,
                  ),
                  borderRadius: BorderRadius.circular(HmRadius.sm + 4),
                ),
                child: Icon(icon, size: 22, color: tint),
              ));
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: dense ? HmSizes.minTapTarget : 56),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: HmSpace.lg,
          vertical: dense ? HmSpace.xs : HmSpace.sm,
        ),
        child: Row(
          children: [
            if (lead != null) ...[
              ExcludeSemantics(child: lead),
              const SizedBox(width: HmSpace.md),
            ],
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: t.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: destructive ? p.onErrorTint : p.text,
                    ),
                  ),
                  if (subtitle != null)
                    Padding(
                      padding: const EdgeInsets.only(top: HmSpace.xxs),
                      child: Text(
                        subtitle!,
                        style: t.bodySmall?.copyWith(color: p.textMuted),
                      ),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: HmSpace.md),
              trailing!,
            ] else if (onTap != null)
              Icon(Icons.chevron_right_rounded, color: p.textMuted),
          ],
        ),
      ),
    );
    if (onTap == null) return MergeSemantics(child: row);
    return MergeSemantics(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, child: row),
      ),
    );
  }
}

/// A small status pill ("Pending", "Live", "Refunded"). [color] is the accent; the fill is a tint of it
/// so the text stays readable in light and dark.
class HmStatusChip extends StatelessWidget {
  const HmStatusChip(
    this.label, {
    super.key,
    this.color,
    this.solid = false,
    this.icon,
  });

  final String label;
  final Color? color;
  final bool solid;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final c = color ?? p.primary;
    final fg = solid
        ? (c.computeLuminance() > 0.35
              ? const Color(0xFF1C1C1E)
              : const Color(0xFFFFFFFF))
        : (p.brightness == Brightness.light
              ? Color.lerp(c, const Color(0xFF000000), 0.45)!
              : c);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: HmSpace.md,
        vertical: HmSpace.xs,
      ),
      decoration: BoxDecoration(
        color: solid ? c : c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(HmRadius.pill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: HmSpace.xs),
          ],
          Flexible(
            child: Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled panel: the card Desk and settings use for a group of controls. Surface fill, hairline
/// border, 20 dp corners, optional title row with one trailing action.
class HmPanel extends StatelessWidget {
  const HmPanel({
    super.key,
    required this.child,
    this.title,
    this.subtitle,
    this.trailing,
    this.padding = const EdgeInsets.all(HmSpace.xl),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final String? title, subtitle;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final t = Theme.of(context).textTheme;
    final radius = BorderRadius.circular(HmRadius.lg);
    Widget body = Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null) ...[
            Row(
              children: [
                Expanded(
                  child: Semantics(
                    header: true,
                    child: Text(title!, style: t.titleLarge),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.only(top: HmSpace.xs),
                child: Text(
                  subtitle!,
                  style: t.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ),
            const SizedBox(height: HmSpace.md + HmSpace.xxs),
          ],
          child,
        ],
      ),
    );
    if (onTap != null) {
      body = InkWell(borderRadius: radius, onTap: onTap, child: body);
    }
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      child: Material(
        color: p.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: p.outline),
        ),
        clipBehavior: Clip.antiAlias,
        child: body,
      ),
    );
  }
}

/// The one dialog. Same arguments as Material's AlertDialog, so call sites read the same, but with the
/// system's radius, padding, title weight and action spacing, and actions that wrap at 200% text.
class HmDialog extends StatelessWidget {
  const HmDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.icon,
    this.scrollable = false,
    this.contentPadding,
    this.insetPadding,
    this.backgroundColor,
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final Widget? icon;
  final bool scrollable;
  final EdgeInsetsGeometry? contentPadding;
  final EdgeInsets? insetPadding;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final t = Theme.of(context).textTheme;
    return AlertDialog(
      icon: icon,
      title: title,
      content: content,
      actions: actions,
      scrollable: scrollable,
      backgroundColor: backgroundColor ?? p.surface,
      surfaceTintColor: Colors.transparent,
      titleTextStyle: t.titleLarge,
      contentTextStyle: t.bodyMedium?.copyWith(color: p.text),
      titlePadding: title == null
          ? null
          : const EdgeInsets.fromLTRB(
              HmSpace.xl,
              HmSpace.xl,
              HmSpace.xl,
              HmSpace.sm,
            ),
      contentPadding:
          contentPadding ??
          const EdgeInsets.fromLTRB(HmSpace.xl, 0, HmSpace.xl, HmSpace.lg),
      actionsPadding: const EdgeInsets.fromLTRB(
        HmSpace.lg,
        0,
        HmSpace.lg,
        HmSpace.lg,
      ),
      actionsOverflowButtonSpacing: HmSpace.sm,
      insetPadding:
          insetPadding ??
          const EdgeInsets.symmetric(
            horizontal: HmSpace.xl,
            vertical: HmSpace.xl,
          ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(HmRadius.xl),
        side: BorderSide(color: p.outline),
      ),
    );
  }
}

/// Asks one yes/no question. Returns true only when the learner or staff member picks [confirm].
Future<bool> showHmConfirm(
  BuildContext context, {
  required String title,
  required String message,
  required String confirm,
  String cancel = 'Cancel',
  bool destructive = false,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => HmDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        HmButton.secondary(
          label: cancel,
          onPressed: () => Navigator.of(c).pop(false),
        ),
        destructive
            ? HmButton.danger(
                label: confirm,
                onPressed: () => Navigator.of(c).pop(true),
              )
            : HmButton(
                label: confirm,
                onPressed: () => Navigator.of(c).pop(true),
              ),
      ],
    ),
  );
  return ok ?? false;
}

/// The one bottom sheet: drag handle, 28 dp top corners, safe area, scroll-aware. Same arguments as
/// showModalBottomSheet for the ones the app uses.
Future<T?> showHmSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isScrollControlled = false,
  bool showDragHandle = true,
  bool useSafeArea = true,
  bool isDismissible = true,
  Color? backgroundColor,
  BoxConstraints? constraints,
}) => showModalBottomSheet<T>(
  context: context,
  builder: builder,
  isScrollControlled: isScrollControlled,
  showDragHandle: showDragHandle,
  useSafeArea: useSafeArea,
  isDismissible: isDismissible,
  backgroundColor: backgroundColor ?? context.hm.surface,
  constraints: constraints ?? const BoxConstraints(maxWidth: 640),
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(HmRadius.xl)),
  ),
);

/// One column of an [HmDataTable].
class HmColumn<T> {
  const HmColumn({
    required this.label,
    required this.cell,
    this.flex = 1,
    this.numeric = false,
  });

  final String label;
  final Widget Function(T row) cell;
  final int flex;

  /// Right-aligns the header and cells (amounts, counts).
  final bool numeric;
}

/// A Desk data table: sticky-looking header, hairline rows, hover and tap per row, and the empty state
/// built in. Rows become stacked cards under [stackBelow] so it still reads on a phone or at 200% text.
class HmDataTable<T> extends StatelessWidget {
  const HmDataTable({
    super.key,
    required this.columns,
    required this.rows,
    this.onTap,
    this.empty = 'Nothing here yet.',
    this.stackBelow = 640,
    this.rowLabel,
  });

  final List<HmColumn<T>> columns;
  final List<T> rows;
  final ValueChanged<T>? onTap;
  final String empty;
  final double stackBelow;

  /// What a screen reader says for a row; defaults to the cells read left to right.
  final String Function(T row)? rowLabel;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final t = Theme.of(context).textTheme;
    if (rows.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: HmSpace.xl),
        child: Center(
          child: Text(
            empty,
            textAlign: TextAlign.center,
            style: t.bodyMedium?.copyWith(color: p.textMuted),
          ),
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, c) {
        final scale = MediaQuery.textScalerOf(context).scale(1);
        final stacked = c.maxWidth / scale < stackBelow;
        Widget tap(T row, Widget child) => onTap == null
            ? child
            : Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: () => onTap!(row), child: child),
              );
        Widget wrapLabel(T row, Widget child) => rowLabel == null
            ? MergeSemantics(child: child)
            : Semantics(
                label: rowLabel!(row),
                button: onTap != null,
                excludeSemantics: true,
                child: child,
              );
        final divider = Divider(height: 1, thickness: 1, color: p.outline);
        if (stacked) {
          return Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) divider,
                wrapLabel(
                  rows[i],
                  tap(
                    rows[i],
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: HmSpace.md,
                        horizontal: HmSpace.xs,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final col in columns)
                            Padding(
                              padding: const EdgeInsets.only(
                                bottom: HmSpace.xs,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 120,
                                    child: Text(
                                      col.label,
                                      style: t.labelMedium?.copyWith(
                                        color: p.textMuted,
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: col.cell(rows[i]),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        }
        Widget line(List<Widget> cells) => Row(
          children: [
            for (var i = 0; i < columns.length; i++)
              Expanded(
                flex: columns[i].flex,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: HmSpace.sm),
                  child: Align(
                    alignment: columns[i].numeric
                        ? Alignment.centerRight
                        : Alignment.centerLeft,
                    child: cells[i],
                  ),
                ),
              ),
          ],
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
              decoration: BoxDecoration(
                color: p.surface2,
                borderRadius: BorderRadius.circular(HmRadius.sm),
              ),
              child: ExcludeSemantics(
                child: line([
                  for (final col in columns)
                    Text(
                      col.label.toUpperCase(),
                      style: t.labelSmall?.copyWith(
                        color: p.textMuted,
                        letterSpacing: 0.6,
                      ),
                    ),
                ]),
              ),
            ),
            for (var i = 0; i < rows.length; i++) ...[
              if (i > 0) divider,
              wrapLabel(
                rows[i],
                tap(
                  rows[i],
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: HmSizes.minTapTarget,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: HmSpace.sm),
                      child: line([
                        for (final col in columns) col.cell(rows[i]),
                      ]),
                    ),
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}
