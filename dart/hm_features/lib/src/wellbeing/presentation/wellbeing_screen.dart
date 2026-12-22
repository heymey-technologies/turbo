import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/feedback.dart';
import '../../common/ports.dart';
import '../../profile/application/profile_controller.dart';

/// Tele-MANAS, the Government of India's free mental health helpline. Always on screen here.
const teleManasShort = '14416';
const teleManasLong = '1-800-891-4416';

/// Wellbeing Corner: the Tele-MANAS helpline, Calm Mode, and plain advice for hard study days.
class WellbeingScreen extends ConsumerWidget {
  const WellbeingScreen({super.key});

  Future<void> _call(BuildContext context, WidgetRef ref, String number) async {
    final toast = HmToast.of(context);
    final ok = await ref
        .read(linkOpenerProvider)
        .open('tel:${number.replaceAll('-', '')}');
    if (!ok) {
      toast.show(
        'This device cannot place calls. Dial $number from any phone.',
        kind: HmToastKind.info,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final me = ref.watch(meProvider);
    final calm = me.value?.calmMode ?? false;
    return HmScreen(
      title: 'Wellbeing',
      body: ListView(
        key: const Key('wellbeing'),
        padding: const EdgeInsets.all(HmSpace.lg),
        children: [
          HmCard(
            key: const Key('wellbeing-telemanas'),
            highlighted: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    'Talk to someone now',
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: HmSpace.xs),
                Text(
                  "Tele-MANAS is the Government of India's free mental health helpline. "
                  'You can call any time, day or night, and speak in your own language.',
                  style: text.bodyMedium,
                ),
                const SizedBox(height: HmSpace.md),
                HmPrimaryButton(
                  key: const Key('wellbeing-call-short'),
                  label: 'Call $teleManasShort',
                  icon: Icons.call_rounded,
                  onPressed: () => _call(context, ref, teleManasShort),
                ),
                const SizedBox(height: HmSpace.sm),
                HmSecondaryButton(
                  key: const Key('wellbeing-call-long'),
                  label: 'Call $teleManasLong',
                  onPressed: () => _call(context, ref, teleManasLong),
                ),
                const SizedBox(height: HmSpace.sm),
                Text(
                  'If you are in danger right now, call 112.',
                  style: text.bodySmall?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(height: HmSpace.lg),
          const HmSectionTitle('Make the app quieter'),
          SwitchListTile(
            key: const Key('wellbeing-calm'),
            title: const Text(
              'Calm Mode',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: const Text(
              'No celebrations, sounds or moving pictures. Your study stays the same.',
            ),
            activeTrackColor: p.primary,
            value: calm,
            onChanged: me.value == null
                ? null
                : (on) async {
                    try {
                      await ref.read(meProvider.notifier).setCalmMode(on);
                    } on Object catch (e) {
                      if (context.mounted) showFailure(context, e);
                    }
                  },
          ),
          const SizedBox(height: HmSpace.lg),
          const HmSectionTitle('On a hard day'),
          for (final line in const [
            'Missing a day resets nothing. Your lamps and plan wait for you.',
            'A two-minute recall still counts.',
            'Sleep helps memory more than one more late hour of study.',
            'Compare yourself with last month, not with other people.',
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: HmSpace.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Icon(
                      Icons.favorite_border_rounded,
                      size: 18,
                      color: p.primaryText,
                    ),
                  ),
                  const SizedBox(width: HmSpace.sm),
                  Expanded(child: Text(line, style: text.bodyMedium)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
