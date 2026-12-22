// Email and OTP usage (Admin): how many emails and codes went through Brevo and through SMTP, how much of each daily quota
// is used, what was refused by the abuse guard and what failed. Counts and error codes only: the server never sends an
// address, a code or a key. The server checks ADMIN on every call; hiding this item is never security.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../home/presentation/desk_ui.dart';

/// The SQL file that creates the send log. Named on screen while nothing has been recorded.
const emailLogSqlNumber = '083';

final emailUsageProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) => ref.watch(hmApiProvider).emailUsage(),
);

const _providerNames = {
  'brevo': 'Brevo',
  'smtp': 'SMTP (Gmail)',
  'resend': 'Resend',
};
const _purposeNames = {
  'login': 'Sign-up and sign-in',
  'password_reset': 'Password reset',
  'guardian': 'Guardian',
  'delete_account': 'Delete account',
  'desk': 'Desk',
  'other': 'Other mail',
};
const _reasonNames = {
  'blocked': 'Blocked client',
  'email_limit': 'Too many for one mailbox',
  'ip_limit': 'Too many from one address',
  'range_limit': 'Too many from one network range',
  'device_limit': 'Too many from one device',
  'cooldown': 'Asked again too soon',
  'disposable_domain': 'Throwaway mail domain',
  'no_mail_server': 'Domain has no mail server',
  'challenge_failed': 'Bot check failed',
  'challenge_missing': 'Bot check missing',
  'unverified_pattern': 'Many codes never used',
  'refusal_burst': 'Kept being refused',
  'bad_address_burst': 'Many bad addresses',
  'budget': 'Daily code budget used up',
};
const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

String _name(Map<String, String> names, Object? key) => names['$key'] ?? '$key';

String _err(Object e) => e is HmApiException
    ? (e.code == HmApiException.networkError
          ? 'You are offline. Reconnect and try again.'
          : e.message)
    : 'Something went wrong. Please try again.';

int _int(Object? v) => v is num ? v.toInt() : 0;
Map<String, dynamic> _m(Object? v) =>
    v is Map ? v.cast<String, dynamic>() : const {};
List<Map<String, dynamic>> _l(Object? v) => [
  for (final x in (v is List ? v : const [])) _m(x),
];

String _dayLabel(String dayKey) {
  final d = DateTime.tryParse(dayKey);
  return d == null ? dayKey : '${_weekdays[d.weekday - 1]} ${d.day}';
}

Color _levelColor(String level) => switch (level) {
  'full' => DeskColors.danger,
  'warn' => DeskColors.warning,
  'off' => DeskColors.muted,
  _ => DeskColors.success,
};

String _levelText(String level) => switch (level) {
  'full' => 'Quota used up',
  'warn' => 'Over 80%',
  'off' => 'Switched off',
  _ => 'Within quota',
};

class EmailUsageScreen extends ConsumerWidget {
  const EmailUsageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final data = ref.watch(emailUsageProvider);
    void refresh() => ref.invalidate(emailUsageProvider);
    return DeskPage(
      title: 'Email and OTP usage',
      subtitle:
          'How many emails and sign-in codes go out through Brevo and through SMTP, how much of each daily quota is used, and what the abuse guard refused. Counts only: no addresses and no codes are shown or stored.',
      pic: HmPic.meyReading,
      onRefresh: () async => refresh(),
      actions: [
        DeskButton(
          key: const Key('email-usage-refresh'),
          label: 'Refresh',
          icon: Icons.refresh,
          primary: false,
          onPressed: data.isLoading ? null : refresh,
        ),
      ],
      children: [
        data.when(
          loading: () => const DeskLoading(),
          error: (e, _) => DeskState.error(message: _err(e), onAction: refresh),
          data: (r) => _Report(report: r),
        ),
      ],
    );
  }
}

class _Report extends StatelessWidget {
  const _Report({required this.report});
  final Map<String, dynamic> report;

  @override
  Widget build(BuildContext context) {
    final recording = _m(report['recording']);
    final providers = _l(report['providers']);
    final hasData = recording['hasData'] == true;
    final tableReady = recording['tableReady'] != false;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hasData) ...[
          _RecordingNote(tableReady: tableReady),
          const SizedBox(height: 20),
        ],
        DeskGrid(
          minWidth: 380,
          children: [
            for (final p in providers.where((p) => p['provider'] != 'resend'))
              _ProviderTile(provider: p, hasData: hasData),
          ],
        ),
        for (final p in providers.where((p) => p['provider'] == 'resend')) ...[
          const SizedBox(height: 20),
          _ProviderTile(provider: p, hasData: hasData),
        ],
        const SizedBox(height: 20),
        DeskGrid(
          minWidth: 380,
          children: [
            _PurposeCard(rows: _l(report['purposesToday'])),
            _AbuseCard(abuse: _m(report['abuse'])),
          ],
        ),
        const SizedBox(height: 20),
        _FailuresCard(rows: _l(report['failures'])),
      ],
    );
  }
}

class _RecordingNote extends StatelessWidget {
  const _RecordingNote({required this.tableReady});
  final bool tableReady;

  @override
  Widget build(BuildContext context) => DeskCard(
    key: const Key('email-usage-empty'),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.info_outline, color: DeskColors.info),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            tableReady
                ? 'No sends recorded in the last 7 days yet. The quota bars below come from the live daily counters; the charts and lists fill in as mail goes out.'
                : 'Recording starts after SQL $emailLogSqlNumber is run. Until then the quota bars below still come from the live daily counters, but the charts, purposes and failures stay empty.',
            style: const TextStyle(color: DeskColors.text, height: 1.4),
          ),
        ),
      ],
    ),
  );
}

class _ProviderTile extends StatelessWidget {
  const _ProviderTile({required this.provider, required this.hasData});
  final Map<String, dynamic> provider;
  final bool hasData;

  @override
  Widget build(BuildContext context) {
    final key = '${provider['provider']}';
    final name = _name(_providerNames, key);
    final level = '${provider['level']}';
    final color = _levelColor(level);
    final used = _int(provider['used']);
    final limit = _int(provider['dailyLimit']);
    final percent = provider['percentUsed'];
    final today = _m(provider['today']);
    final role = switch ('${provider['role']}') {
      'primary' => 'First choice',
      'fallback' => 'Fallback',
      _ => 'Not in use',
    };
    final configured = provider['configured'] == true;
    return DeskCard(
      key: Key('email-usage-$key'),
      title: name,
      subtitle: '$role · ${configured ? 'Configured' : 'Not configured'}',
      trailing: DeskChip(_levelText(level), color: color),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            crossAxisAlignment: WrapCrossAlignment.end,
            spacing: 8,
            children: [
              Text(
                '$used',
                key: Key('email-usage-$key-used'),
                style: const TextStyle(
                  color: DeskColors.text,
                  fontSize: 36,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  limit > 0
                      ? 'of $limit today'
                      : 'sent today (no daily limit set)',
                  style: const TextStyle(color: DeskColors.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (limit > 0)
            HmProgressBar(
              value: (used / limit).clamp(0.0, 1.0),
              height: 12,
              color: color,
              semanticLabel:
                  '$name quota: $used of $limit used, $percent percent',
            ),
          const SizedBox(height: 8),
          Text(
            limit > 0
                ? '${_int(provider['remaining'])} left today · $percent% used. Amber from 80%, red at 100%.'
                : 'This provider is switched off by its daily limit of 0.',
            style: const TextStyle(color: DeskColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DeskChip(
                'Sent ${_int(today['sent'])}',
                color: DeskColors.success,
              ),
              DeskChip(
                'Failed ${_int(today['failed'])}',
                color: DeskColors.danger,
              ),
              DeskChip(
                'Quota stop ${_int(today['quotaExhausted'])}',
                color: DeskColors.warning,
              ),
              DeskChip(
                'Skipped ${_int(today['skipped'])}',
                color: DeskColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Last 7 days',
            style: TextStyle(
              color: DeskColors.muted,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (hasData)
            _DayChart(name: name, days: _l(provider['days']))
          else
            const Text(
              'Nothing recorded yet.',
              style: TextStyle(color: DeskColors.muted),
            ),
        ],
      ),
    );
  }
}

/// Seven bars, one per India day, oldest first. Sent is green; failed and quota stops stack on top in red. Each bar says its
/// number so colour is never the only signal.
class _DayChart extends StatelessWidget {
  const _DayChart({required this.name, required this.days});
  final String name;
  final List<Map<String, dynamic>> days;

  @override
  Widget build(BuildContext context) {
    var top = 1;
    for (final d in days) {
      final t = _int(d['sent']) + _int(d['failed']) + _int(d['quotaExhausted']);
      if (t > top) top = t;
    }
    const barArea = 96.0;
    final summary = [
      for (final d in days)
        '${_dayLabel('${d['dayKey']}')}: ${_int(d['sent'])} sent, ${_int(d['failed']) + _int(d['quotaExhausted'])} failed or stopped',
    ].join('. ');
    return Semantics(
      label: '$name sends over the last 7 days. $summary',
      child: ExcludeSemantics(
        child: Row(
          key: Key('email-usage-chart-$name'),
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            for (final d in days)
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          '${_int(d['sent'])}',
                          style: const TextStyle(
                            color: DeskColors.text,
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      SizedBox(
                        height: barArea,
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: _Bar(
                            sent: _int(d['sent']),
                            bad: _int(d['failed']) + _int(d['quotaExhausted']),
                            top: top,
                            area: barArea,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          _dayLabel('${d['dayKey']}'),
                          style: const TextStyle(
                            color: DeskColors.muted,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({
    required this.sent,
    required this.bad,
    required this.top,
    required this.area,
  });
  final int sent;
  final int bad;
  final int top;
  final double area;

  @override
  Widget build(BuildContext context) {
    double h(int n) => n == 0 ? 0 : (n * area / top).clamp(3.0, area);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: h(bad),
          decoration: const BoxDecoration(
            color: DeskColors.danger,
            borderRadius: BorderRadius.vertical(top: Radius.circular(4)),
          ),
        ),
        Container(
          height: h(sent),
          decoration: BoxDecoration(
            color: DeskColors.success,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(bad == 0 ? 4 : 0),
            ),
          ),
        ),
        if (sent == 0 && bad == 0)
          Container(height: 2, color: DeskColors.border),
      ],
    );
  }
}

class _PurposeCard extends StatelessWidget {
  const _PurposeCard({required this.rows});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) => DeskCard(
    key: const Key('email-usage-purposes'),
    title: 'By purpose, today',
    subtitle: 'Brevo and SMTP together.',
    child: rows.isEmpty
        ? const Text(
            'Nothing recorded today.',
            style: TextStyle(color: DeskColors.muted),
          )
        : Column(
            children: [
              for (final r in rows)
                _Line(
                  title: _name(_purposeNames, r['purpose']),
                  detail:
                      '${_int(r['sent'])} sent · ${_int(r['failed'])} failed · ${_int(r['quotaExhausted'])} quota stop',
                ),
            ],
          ),
  );
}

class _AbuseCard extends StatelessWidget {
  const _AbuseCard({required this.abuse});
  final Map<String, dynamic> abuse;

  @override
  Widget build(BuildContext context) {
    final budget = _m(abuse['budget']);
    final reasons = _l(abuse['refusedByReason']);
    final used = _int(budget['used']);
    final limit = _int(budget['limit']);
    final stopped = budget['signupStopped'] == true;
    final guardOn = abuse['guardEnabled'] != false;
    return DeskCard(
      key: const Key('email-usage-abuse'),
      title: 'Abuse guard',
      subtitle: guardOn
          ? 'Refused code requests and the daily code budget.'
          : 'The guard is switched off (OTP_ABUSE_GUARD=off). Only per-mailbox limits apply.',
      trailing: guardOn
          ? null
          : const DeskChip('Guard off', color: DeskColors.danger),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Daily code budget: $used of $limit',
            style: const TextStyle(
              color: DeskColors.text,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          if (limit > 0)
            HmProgressBar(
              value: (used / limit).clamp(0.0, 1.0),
              height: 10,
              color: used >= limit
                  ? DeskColors.danger
                  : stopped
                  ? DeskColors.warning
                  : DeskColors.success,
              semanticLabel: 'Code budget: $used of $limit used',
            ),
          const SizedBox(height: 8),
          Text(
            stopped
                ? 'New sign-up codes are paused (stop at ${_int(budget['signupStopAt'])}). Reset, guardian and delete codes still go out.'
                : 'Sign-up codes pause at ${_int(budget['signupStopAt'])} (80%).',
            style: const TextStyle(color: DeskColors.muted),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              DeskChip(
                'Refused today ${_int(abuse['refusedToday'])}',
                color: DeskColors.warning,
              ),
              DeskChip(
                'Blocked clients ${_int(abuse['blocksActive'])}',
                color: DeskColors.info,
              ),
              DeskChip(
                'Throwaway domains today ${_int(abuse['disposableRefusalsToday'])}',
                color: DeskColors.muted,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (reasons.isEmpty)
            const Text(
              'No refusals in the last 7 days.',
              style: TextStyle(color: DeskColors.muted),
            )
          else
            for (final r in reasons)
              _Line(
                title: _name(_reasonNames, r['reason']),
                detail:
                    'today ${_int(r['today'])} · 7 days ${_int(r['last7Days'])}',
              ),
        ],
      ),
    );
  }
}

class _FailuresCard extends StatelessWidget {
  const _FailuresCard({required this.rows});
  final List<Map<String, dynamic>> rows;

  @override
  Widget build(BuildContext context) => DeskCard(
    key: const Key('email-usage-failures'),
    title: 'Latest failures',
    subtitle: 'The last 20, newest first. Error codes only, never an address.',
    child: rows.isEmpty
        ? const Text(
            'No failures recorded.',
            style: TextStyle(color: DeskColors.muted),
          )
        : Column(
            children: [
              for (final r in rows)
                _Line(
                  title:
                      '${_name(_providerNames, r['provider'])} · ${_name(_purposeNames, r['purpose'])}',
                  subtitle: '${r['at']}'
                      .replaceFirst('T', ' ')
                      .split('.')
                      .first,
                  detail: '${r['errorCode']}',
                ),
            ],
          ),
  );
}

/// A list line that wraps instead of clipping, so it holds at 200% text.
class _Line extends StatelessWidget {
  const _Line({required this.title, this.subtitle, required this.detail});
  final String title;
  final String? subtitle;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
    decoration: const BoxDecoration(
      border: Border(bottom: BorderSide(color: DeskColors.border)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: DeskColors.text,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (subtitle != null)
          Text(
            subtitle!,
            style: const TextStyle(color: DeskColors.muted, fontSize: 13),
          ),
        Text(detail, style: const TextStyle(color: DeskColors.muted)),
      ],
    ),
  );
}
