import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../common/ports.dart';

/// There is no dedicated paper-request route, so "Tell us which paper" opens a normal support ticket. Staff see it
/// in Desk Support and add the paper from the official source.
Future<void> showRequestPaperSheet(BuildContext context, String examCode) =>
    showHmSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => RequestPaperSheet(examCode: examCode),
    );

/// A request card for the foot of the PYQ Vault.
class RequestPaperCard extends StatelessWidget {
  const RequestPaperCard({super.key, required this.examCode});

  final String examCode;

  @override
  Widget build(BuildContext context) => HmCard(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Missing a paper?',
          style: Theme.of(
            context,
          ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: HmSpace.xs),
        const Text(
          'Tell us the exam, year and paper. We add it from the official source when we can.',
        ),
        const SizedBox(height: HmSpace.md),
        HmSecondaryButton(
          key: const Key('request-paper-open'),
          label: 'Request this paper',
          icon: Icons.mail_outline_rounded,
          onPressed: () => showRequestPaperSheet(context, examCode),
        ),
      ],
    ),
  );
}

class RequestPaperSheet extends ConsumerStatefulWidget {
  const RequestPaperSheet({super.key, required this.examCode});

  final String examCode;

  @override
  ConsumerState<RequestPaperSheet> createState() => _RequestPaperSheetState();
}

class _RequestPaperSheetState extends ConsumerState<RequestPaperSheet> {
  late final _which = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _which.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final which = _which.text.trim();
    if (which.length < 3) {
      setState(() => _error = 'Say which exam, year and paper.');
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    final toast = HmToast.of(context);
    final nav = Navigator.of(context);
    try {
      await ref
          .read(hmApiProvider)
          .openTicket(
            subject: 'Paper request: ${widget.examCode}',
            category: 'other',
            body: 'Please add this paper (${widget.examCode}): $which',
          );
      nav.pop();
      toast.show('Thanks. We will look for it.', kind: HmToastKind.success);
    } on Object catch (e) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = messageOf(e);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      HmSpace.lg,
      0,
      HmSpace.lg,
      HmSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Tell us which paper',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: HmSpace.md),
          HmTextField(
            key: const Key('request-paper-field'),
            label: 'Exam, year and paper',
            hint: 'Exam name, year, paper',
            controller: _which,
            maxLength: 200,
            error: _error,
            enabled: !_busy,
          ),
          const SizedBox(height: HmSpace.md),
          HmPrimaryButton(
            key: const Key('request-paper-send'),
            label: _busy ? 'Sending' : 'Send request',
            onPressed: _busy ? null : _send,
          ),
          HmGhostButton(
            label: 'Not now',
            onPressed: _busy ? null : () => Navigator.of(context).pop(),
          ),
        ],
      ),
    ),
  );
}
