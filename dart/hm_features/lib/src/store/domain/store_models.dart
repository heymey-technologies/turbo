import 'package:flutter/foundation.dart';

/// The clock the store screens use for promo end times. Tests replace it; the app uses the device clock, corrected by the
/// server time the catalogue sends (see [StoreCatalogue.fromJson]).
DateTime Function() storeClock = DateTime.now;

@immutable
class ProductView {
  const ProductView({
    required this.id,
    required this.kind,
    required this.title,
    required this.description,
    required this.pricePaise,
    this.days,
    this.sparks,
    this.badge,
    this.recurring = false,
    this.listPricePaise,
    this.percentOff,
    this.promoLabel,
    this.promoEndsAt,
    this.listPerMonthPaise,
    this.serverOffset = Duration.zero,
  });

  final String id;

  /// pro | exam_pass | sparks | pro_sub | track_addon
  final String kind;
  final String title;
  final String description;
  final int pricePaise;
  final int? days;
  final int? sparks;
  final String? badge;

  /// Auto-renews by UPI Autopay or card until stopped (Razorpay subscription).
  final bool recurring;

  /// The real original price, sent only while the server has a promo running. Null means: show the price alone.
  final int? listPricePaise;

  /// Whole percent off, worked out on the server from the two prices.
  final int? percentOff;
  final String? promoLabel;

  /// When the promo ends. Null when it has no end time.
  final DateTime? promoEndsAt;
  final int? listPerMonthPaise;

  /// Server time minus device time when the catalogue was fetched, so a wrong phone clock cannot start or stop a promo.
  final Duration serverOffset;

  DateTime get _now => storeClock().add(serverOffset);

  /// A real promo is running now: the server sent a list price above the price, and the end time (if any) has not passed.
  bool get promoActive {
    final l = listPricePaise;
    if (l == null || l <= pricePaise) return false;
    final e = promoEndsAt;
    return e == null || e.isAfter(_now);
  }

  /// What the server will charge now. When the promo has ended on screen this is the list price, the same rule the
  /// server applies when the order is created.
  int get chargePaise {
    final l = listPricePaise;
    if (promoActive || l == null || l <= pricePaise) return pricePaise;
    return l;
  }

  /// "₹169" for the struck-through original price, or null when no promo is active.
  String? get listPrice => promoActive ? rupees(listPricePaise!) : null;

  /// Time left, only when the promo has an end time that has not passed.
  Duration? get promoRemaining {
    final e = promoEndsAt;
    if (!promoActive || e == null) return null;
    return e.difference(_now);
  }

  bool get isPro => kind == 'pro' || kind == 'exam_pass' || kind == 'pro_sub';

  /// "₹149" or "₹149.50".
  String get price => rupees(chargePaise);

  /// Per-month figure for longer Pro plans, from the price charged now.
  String? get perMonth {
    if ((kind != 'pro' && kind != 'pro_sub') || days == null || days! <= 31) {
      return null;
    }
    return '${rupees(_wholeRupees(chargePaise / monthsIn(days!)))} a month';
  }

  static ProductView fromJson(
    Map<String, dynamic> j, {
    Duration serverOffset = Duration.zero,
  }) {
    final promo = j['promo'] is Map
        ? Map<String, dynamic>.from(j['promo'] as Map)
        : null;
    return ProductView(
      id: '${j['id']}',
      kind: '${j['kind']}',
      title: '${j['title']}',
      description: '${j['description']}',
      pricePaise: (j['pricePaise'] as num?)?.toInt() ?? 0,
      days: (j['days'] as num?)?.toInt(),
      sparks: (j['sparks'] as num?)?.toInt(),
      badge: j['badge'] as String?,
      recurring: j['recurring'] == true,
      listPricePaise: (promo?['listPricePaise'] as num?)?.toInt(),
      percentOff: (promo?['percentOff'] as num?)?.toInt(),
      promoLabel: promo?['label'] as String?,
      promoEndsAt: DateTime.tryParse('${promo?['endsAt']}'),
      listPerMonthPaise: (promo?['listPerMonthPaise'] as num?)?.toInt(),
      serverOffset: serverOffset,
    );
  }
}

/// Whole months a plan of [days] covers: 30 is 1, 90 is 3, 365 is 12.
int monthsIn(int days) => (days / 30.4375).round().clamp(1, 1200);

/// Paise rounded to the nearest whole rupee, for hints (the real price is always shown in full).
int _wholeRupees(double paise) => (paise / 100).round() * 100;

String rupees(int paise) {
  final r = paise ~/ 100;
  final p = paise % 100;
  return p == 0 ? '₹$r' : '₹$r.${p.toString().padLeft(2, '0')}';
}

@immutable
class ReceiptView {
  const ReceiptView({
    required this.id,
    required this.title,
    required this.status,
    required this.createdAt,
    this.productId = '',
    this.amountPaise,
    this.paymentRef,
    this.refund,
  });

  final String id;
  final String title;
  final String productId;

  /// pending | paid | refunded | failed
  final String status;
  final DateTime createdAt;
  final int? amountPaise;
  final String? paymentRef;

  /// Self-serve refund state from the server; null when no refund from the app applies.
  final RefundOffer? refund;

  static ReceiptView fromJson(Map<String, dynamic> j) => ReceiptView(
    id: '${j['id']}',
    title: '${j['title']}',
    productId: '${j['productId'] ?? ''}',
    status: '${j['status']}',
    createdAt: DateTime.tryParse('${j['createdAt']}') ?? DateTime.now(),
    amountPaise: (j['amountPaise'] as num?)?.toInt(),
    paymentRef: j['paymentRef'] as String?,
    refund: j['refund'] is Map
        ? RefundOffer.fromJson(Map<String, dynamic>.from(j['refund'] as Map))
        : null,
  );
}

/// Whether the learner can refund a purchase from the app (7-day rule), until when, and why not.
@immutable
class RefundOffer {
  const RefundOffer({required this.eligible, this.until, this.reason});

  final bool eligible;
  final DateTime? until;
  final String? reason;

  static RefundOffer fromJson(Map<String, dynamic> j) => RefundOffer(
    eligible: j['eligible'] == true,
    until: DateTime.tryParse('${j['until']}'),
    reason: j['reason'] as String?,
  );
}

@immutable
class SubscriptionView {
  const SubscriptionView({
    required this.isPro,
    required this.sparks,
    required this.receipts,
    this.proUntil,
    this.addonUntil,
    this.autopay = const [],
    this.preDebitNotice = '',
  });

  final bool isPro;
  final DateTime? proUntil;
  final DateTime? addonUntil;

  /// Auto-renewing plans that were set up (newest first).
  final List<AutopayView> autopay;

  /// RBI e-mandate pre-debit notice, shown under auto-renewing plans.
  final String preDebitNotice;
  final int sparks;
  final List<ReceiptView> receipts;

  /// The auto-renew plan that is running (or set up and waiting for its first charge), if any.
  AutopayView? get liveAutopay {
    for (final a in autopay) {
      if (a.status == 'active' || a.status == 'authenticated') return a;
    }
    return null;
  }

  /// A payment went through at checkout but Pro is not on yet. The buy button never shows in this state.
  bool get paidPending => !isPro && liveAutopay != null;

  /// What the learner is on, for "You are Pro": the running plan, else the latest paid Pro purchase.
  String get planName {
    final live = liveAutopay;
    if (live != null) return live.title;
    for (final r in receipts) {
      if (r.status == 'paid' &&
          (r.productId.startsWith('pro') || r.productId.startsWith('exam'))) {
        return r.title;
      }
    }
    return 'HeyMey Pro';
  }

  static SubscriptionView fromJson(Map<String, dynamic> j) => SubscriptionView(
    isPro: j['plan'] == 'pro',
    proUntil: DateTime.tryParse('${j['proUntil']}'),
    addonUntil: DateTime.tryParse('${j['addonUntil']}'),
    preDebitNotice: '${j['preDebitNotice'] ?? ''}',
    autopay: [
      for (final a in (j['autopay'] as List? ?? const []))
        AutopayView.fromJson(Map<String, dynamic>.from(a as Map)),
    ],
    sparks: (j['sparks'] as num?)?.toInt() ?? 0,
    receipts: [
      for (final r in (j['purchases'] as List? ?? const []))
        ReceiptView.fromJson(Map<String, dynamic>.from(r as Map)),
    ],
  );
}

@immutable
class StoreCatalogue {
  const StoreCatalogue({
    required this.products,
    required this.priceNote,
    required this.live,
    this.proFeatures = const [],
  });

  final List<ProductView> products;

  /// The line under prices (setting billing.price_note): the price is final.
  final String priceNote;

  /// What Pro gives, one line each. Set in Desk (setting billing.pro_features), so the screen never hard-codes it.
  final List<String> proFeatures;

  /// False while Razorpay runs in test mode. The screen says so plainly.
  final bool live;

  static StoreCatalogue fromJson(Map<String, dynamic> j) {
    final serverNow = DateTime.tryParse('${j['serverNow']}');
    final offset = serverNow == null
        ? Duration.zero
        : serverNow.difference(storeClock());
    return _catalogue(j, offset);
  }

  static StoreCatalogue _catalogue(Map<String, dynamic> j, Duration offset) =>
      StoreCatalogue(
        products: [
          for (final p in (j['items'] as List? ?? const []))
            ProductView.fromJson(
              Map<String, dynamic>.from(p as Map),
              serverOffset: offset,
            ),
        ],
        priceNote: '${j['priceNote'] ?? ''}',
        live: j['live'] == true,
        proFeatures: [
          for (final f in (j['proFeatures'] as List? ?? const [])) '$f',
        ],
      );
}

/// One auto-renewing plan (Razorpay subscription with a UPI Autopay or card mandate).
@immutable
class AutopayView {
  const AutopayView({
    required this.id,
    required this.title,
    required this.status,
    required this.amountPaise,
    required this.canCancel,
    this.cancelAtCycleEnd = false,
    this.nextChargeAt,
    this.currentPeriodEnd,
  });

  final String id;
  final String title;

  /// authenticated | active | pending | halted | cancelled | completed | expired | paused
  final String status;
  final int amountPaise;

  /// Null once auto-renew is stopped or the mandate ended.
  final DateTime? nextChargeAt;
  final DateTime? currentPeriodEnd;

  /// Show "Stop auto-renew".
  final bool canCancel;

  /// Stopped by the learner; access already paid for runs to the period end.
  final bool cancelAtCycleEnd;

  static AutopayView fromJson(Map<String, dynamic> j) => AutopayView(
    id: '${j['id']}',
    title: '${j['title']}',
    status: '${j['status']}',
    amountPaise: (j['amountPaise'] as num?)?.toInt() ?? 0,
    nextChargeAt: DateTime.tryParse('${j['nextChargeAt']}'),
    currentPeriodEnd: DateTime.tryParse('${j['currentPeriodEnd']}'),
    canCancel: j['canCancel'] == true,
    cancelAtCycleEnd: j['cancelAtCycleEnd'] == true,
  );
}

/// One Pro plan length as the learner sees it: the same days sold prepaid (pays once) and, when the server offers it,
/// auto-renewing by UPI Autopay. The screen shows one card and one switch, never two separate flows.
@immutable
class ProPlan {
  const ProPlan({required this.key, this.prepaid, this.renewing});

  /// `d30`, `d90`, `d365`, or the product id for Exam Pass.
  final String key;
  final ProductView? prepaid;
  final ProductView? renewing;

  ProductView get any => (prepaid ?? renewing)!;
  int? get days => any.days;
  bool get canRenew => renewing != null;
  bool get canPrepay => prepaid != null;

  /// The server badge on either product (for example "Best value"). Never made up here.
  String? get badge => prepaid?.badge ?? renewing?.badge;

  String get title {
    final d = days;
    if (d == null || any.kind == 'exam_pass') return any.title;
    final m = monthsIn(d);
    return m == 1 ? '1 month' : '$m months';
  }

  /// "month" or "3 months", for "renews every ...".
  String get every => title == '1 month' ? 'month' : title.toLowerCase();

  /// The product to buy for the switch position. Falls back to whichever exists.
  ProductView productFor({required bool autoRenew}) =>
      autoRenew ? (renewing ?? prepaid!) : (prepaid ?? renewing!);

  /// Per-month figure for plans longer than a month, from the stored price.
  String? get perMonth {
    final d = days;
    if (d == null || any.kind == 'exam_pass' || monthsIn(d) <= 1) return null;
    return '${rupees(_wholeRupees(any.chargePaise / monthsIn(d)))} a month';
  }
}

/// Groups the catalogue into Pro plans by length, shortest first, with Exam Pass last. Prices stay as stored.
List<ProPlan> proPlans(List<ProductView> products) {
  final byDays = <int, (ProductView?, ProductView?)>{};
  for (final p in products) {
    if ((p.kind != 'pro' && p.kind != 'pro_sub') || p.days == null) continue;
    final cur = byDays[p.days!] ?? (null, null);
    byDays[p.days!] = p.recurring ? (cur.$1, p) : (p, cur.$2);
  }
  final days = byDays.keys.toList()..sort();
  return [
    for (final d in days)
      ProPlan(key: 'd$d', prepaid: byDays[d]!.$1, renewing: byDays[d]!.$2),
    for (final p in products.where((x) => x.kind == 'exam_pass'))
      ProPlan(key: p.id, prepaid: p),
  ];
}

/// Rupees saved by buying [plan] instead of its length in single months, from stored prices only. Null when the
/// shortest plan is missing or the longer plan is not cheaper.
int? savingsPaise(ProPlan plan, ProPlan? monthly) {
  final d = plan.days;
  final m = monthly?.any.chargePaise;
  if (d == null || m == null || plan.any.kind == 'exam_pass') return null;
  final months = monthsIn(d);
  if (months <= 1) return null;
  final saved = m * months - plan.any.chargePaise;
  return saved > 0 ? saved : null;
}
