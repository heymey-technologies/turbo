import '../../store/domain/store_models.dart';

/// The everyday comparison on the plan screen. One place to edit; the founder owns these words and this number.
///
/// [typicalPaise] is the price the founder says the item costs. The line shows only when the real monthly price
/// is below it, so the sentence "costs more" is never false against the catalogue.
abstract final class ProComparison {
  static const item = 'a single chicken biryani';
  static const typicalPaise = 15000;
  static const closing =
      'Your preparation is worth more than one biryani a month.';
}

/// "All Pro features for ₹129 a month. A single chicken biryani costs more. Your preparation is worth more than
/// one biryani a month." Null when there is no one-month plan, or it is not below the comparison price.
String? proValueLine(List<ProPlan> plans) {
  final monthly = monthlyPlan(plans);
  if (monthly == null) return null;
  final price = monthly.any.chargePaise;
  if (price <= 0 || price >= ProComparison.typicalPaise) return null;
  return 'All Pro features for ${rupees(price)} a month. '
      '${_capital(ProComparison.item)} costs more. ${ProComparison.closing}';
}

String _capital(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// The one-month Pro plan, from the catalogue. Null when none is sold.
ProPlan? monthlyPlan(List<ProPlan> plans) {
  for (final p in plans) {
    final d = p.days;
    if (p.any.kind != 'exam_pass' && d != null && monthsIn(d) == 1) return p;
  }
  return null;
}

/// A longer plan that really costs less per month than the one the learner picked.
class ProDownsell {
  const ProDownsell({
    required this.plan,
    required this.months,
    required this.perMonthPaise,
    required this.savedPaise,
  });

  final ProPlan plan;
  final int months;

  /// Whole rupees per month, the same rounding the plan cards use.
  final int perMonthPaise;

  /// Against paying the monthly price for the same number of months.
  final int savedPaise;

  String get headline => 'Before you pay';

  String get line =>
      'The $months-month plan costs ${rupees(perMonthPaise)} a month. '
      'You save ${rupees(savedPaise)}.';

  String get detail =>
      'You pay ${rupees(plan.any.chargePaise)} once for $months months, '
      'instead of paying the monthly price $months times.';
}

/// The next longer plan, only when [selected] is the one-month plan and a longer plan is genuinely cheaper per
/// month. Every figure comes from the catalogue; nothing is invented. Null means "show nothing".
ProDownsell? findDownsell(List<ProPlan> plans, ProPlan selected) {
  final monthly = monthlyPlan(plans);
  if (monthly == null || selected.key != monthly.key) return null;
  final price = monthly.any.chargePaise;
  final longer =
      plans
          .where(
            (p) =>
                p.any.kind != 'exam_pass' &&
                p.days != null &&
                p.days! > monthly.days!,
          )
          .toList()
        ..sort((a, b) => a.days!.compareTo(b.days!));
  for (final p in longer) {
    final months = monthsIn(p.days!);
    if (months <= 1) continue;
    final perMonth = ((p.any.chargePaise / months) / 100).round() * 100;
    final saved = price * months - p.any.chargePaise;
    if (perMonth < price && saved > 0) {
      return ProDownsell(
        plan: p,
        months: months,
        perMonthPaise: perMonth,
        savedPaise: saved,
      );
    }
  }
  return null;
}
