// Calendar subscription (ADR 0016): a private link that Google Calendar, Apple Calendar, Outlook or any calendar app
// subscribes to. It keeps exam dates and the next 14 days of planned study blocks up to date. No Google sign-in.
import 'package:flutter/services.dart';

import '../common/feedback.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// `https://api.../v1/calendar/<token>.ics` as `webcal://...`, which calendar apps open as a subscription.
String webcalOf(String httpsUrl) =>
    httpsUrl.replaceFirst(RegExp('^https?://'), 'webcal://');

/// Google Calendar's "add by URL" page for a subscription link.
String googleAddUrl(String httpsUrl) =>
    'https://calendar.google.com/calendar/r?cid=${Uri.encodeComponent(webcalOf(httpsUrl))}';

class CalendarFeedScreen extends ConsumerStatefulWidget {
  const CalendarFeedScreen({super.key});
  @override
  ConsumerState<CalendarFeedScreen> createState() => _CalendarFeedScreenState();
}

class _CalendarFeedScreenState extends ConsumerState<CalendarFeedScreen> {
  String? _link;
  bool _busy = false;
  bool? _active;

  @override
  void initState() {
    super.initState();
    ref.read(hmApiProvider).calendarFeedStatus().then((s) {
      if (mounted) setState(() => _active = s['active'] == true);
    }, onError: (_) {});
  }

  Future<void> _make() async {
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final link = await ref.read(hmApiProvider).createCalendarFeed();
      if (mounted) setState(() => (_link = link, _active = true));
    } on Object catch (e) {
      messenger.failure(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _revoke() async {
    final messenger = HmToast.of(context);
    try {
      await ref.read(hmApiProvider).revokeCalendarFeed();
      if (mounted) setState(() => (_link = null, _active = false));
      messenger.success('Link turned off. Subscribed calendars stop updating.');
    } on Object catch (e) {
      messenger.failure(e);
    }
  }

  Future<void> _open(String url) async {
    final ok = await launchUrl(
      Uri.parse(url),
      mode: LaunchMode.externalApplication,
    );
    if (!ok && mounted) {
      HmToast.of(context).show(
        'Could not open it. Copy the link instead.',
        kind: HmToastKind.error,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final link = _link;
    Widget step(String n, String s) => Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$n.',
            style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(width: HmSpace.sm),
          Expanded(child: Text(s, style: text.bodyLarge)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: const Text('Calendar link'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          Text(
            'Add to Google Calendar or any calendar',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          Text(
            'Your calendar app subscribes to a private link. It shows your exam dates and your planned study for the next 14 days, and updates by itself a few times a day.',
            style: text.bodyLarge,
          ),
          const SizedBox(height: HmSpace.md),
          Text(
            'Anyone who has the link can see these dates and task names, so keep it to yourself. You can turn it off or make a new one any time.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          const SizedBox(height: HmSpace.lg),
          if (link == null) ...[
            HmPrimaryButton(
              key: const Key('calendar-feed-make'),
              label: _active == true
                  ? 'Make a new link'
                  : 'Make my calendar link',
              icon: Icons.link_rounded,
              onPressed: _busy ? null : _make,
            ),
            if (_active == true) ...[
              const SizedBox(height: HmSpace.sm),
              Text(
                'You already have a link. Making a new one turns the old one off.',
                style: text.bodySmall,
              ),
            ],
          ] else ...[
            HmCard(
              child: SelectableText(
                link,
                key: const Key('calendar-feed-link'),
                style: text.bodyMedium,
              ),
            ),
            const SizedBox(height: HmSpace.sm),
            Wrap(
              spacing: HmSpace.sm,
              runSpacing: HmSpace.sm,
              children: [
                FilledButton.icon(
                  key: const Key('calendar-feed-google'),
                  onPressed: () => _open(googleAddUrl(link)),
                  icon: const Icon(Icons.event_rounded),
                  label: const Text('Add to Google Calendar'),
                ),
                OutlinedButton.icon(
                  key: const Key('calendar-feed-webcal'),
                  onPressed: () => _open(webcalOf(link)),
                  icon: const Icon(Icons.calendar_month_rounded),
                  label: const Text('Open in calendar app'),
                ),
                TextButton.icon(
                  key: const Key('calendar-feed-copy'),
                  onPressed: () async {
                    await Clipboard.setData(ClipboardData(text: link));
                    if (context.mounted) {
                      HmToast.of(context).success('Link copied.');
                    }
                  },
                  icon: const Icon(Icons.copy_rounded),
                  label: const Text('Copy link'),
                ),
              ],
            ),
          ],
          const SizedBox(height: HmSpace.xl),
          Text(
            'Add it by hand in Google Calendar',
            style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.sm),
          step('1', 'Copy the link above.'),
          step('2', 'On a computer, open calendar.google.com.'),
          step('3', 'Next to "Other calendars", tap +, then "From URL".'),
          step('4', 'Paste the link and tap "Add calendar".'),
          Text(
            'On an iPhone: Settings, Calendar, Accounts, Add Account, Other, Add Subscribed Calendar.',
            style: text.bodyMedium?.copyWith(color: p.textMuted),
          ),
          if (_active == true) ...[
            const SizedBox(height: HmSpace.xl),
            HmSecondaryButton(
              key: const Key('calendar-feed-revoke'),
              label: 'Turn off my link',
              onPressed: _revoke,
            ),
          ],
        ],
      ),
    );
  }
}
