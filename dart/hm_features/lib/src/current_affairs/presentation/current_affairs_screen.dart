import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// Current affairs. Daily cards are written from official sources (PIB, the Gazette, state press releases) and
/// checked by staff before they show. There is no API for them yet, so this screen says so plainly and points to
/// Exam Alerts, which already carries official exam news.
class CurrentAffairsScreen extends StatelessWidget {
  const CurrentAffairsScreen({super.key, this.onOpenAlerts});

  final VoidCallback? onOpenAlerts;

  @override
  Widget build(BuildContext context) {
    return HmScreen(
      title: 'Current affairs',
      body: HmEmptyView(
        key: const Key('current-affairs-empty'),
        kind: HmIllustrationKind.book,
        title: 'Daily cards are not published yet',
        message:
            'We will write each card from official sources such as PIB and the Gazette, and a person '
            'checks it before it shows here. For official exam news, open Exam Alerts.',
        actionLabel: onOpenAlerts == null ? null : 'Open Exam Alerts',
        onAction: onOpenAlerts,
      ),
    );
  }
}
