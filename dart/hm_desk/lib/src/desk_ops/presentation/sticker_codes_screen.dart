// Stall sticker check (CLAUDE.md section 8): a visitor shows the code the app gave them; staff redeem it once.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';

import '../../home/presentation/desk_ui.dart';

/// Roles that may redeem sticker codes. The server checks again on every call.
const stickerCodeRoles = {'OPS', 'ADMIN', 'SUPPORT_AGENT'};

/// Redeems one code. Overridden in tests.
final stickerCodeRedeemerProvider = Provider<Future<void> Function(String)>((
  ref,
) {
  final api = ref.watch(hmApiProvider);
  return (code) async => api.deskRedeemStickerCode(code);
});

/// Looks a code up before redeeming (`GET /v1/desk/sticker-codes/{code}`): both checklist ticks and the post by
/// display name (D-2026-11-30-10). Overridden in tests.
final stickerCodeLookupProvider =
    Provider<Future<Map<String, dynamic>> Function(String)>((ref) {
      final api = ref.watch(hmApiProvider);
      return api.deskLookupStickerCode;
    });

/// Result of the last check: `null` before any check.
typedef StickerCheck = ({bool give, String message});

/// Plain reason for a refused code.
String stickerRefusal(HmApiException e) => switch (e.code) {
  'STICKER_CODE_NOT_FOUND' =>
    'No sticker. This code does not exist. Check the letters and try again.',
  'STICKER_CODE_ALREADY_REDEEMED' =>
    'No sticker. This code was already used for a sticker.',
  _ => 'No sticker yet. ${e.message}',
};

class StickerCodesScreen extends ConsumerStatefulWidget {
  const StickerCodesScreen({super.key});

  @override
  ConsumerState<StickerCodesScreen> createState() => _StickerCodesScreenState();
}

class _StickerCodesScreenState extends ConsumerState<StickerCodesScreen> {
  final _code = TextEditingController();
  StickerCheck? _result;
  Map<String, dynamic>? _look;
  bool _busy = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  /// Step one: show the checklist for the code. Nothing is redeemed yet.
  Future<void> _check() async {
    final code = _code.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() {
      _busy = true;
      _result = null;
      _look = null;
    });
    try {
      final look = await ref.read(stickerCodeLookupProvider)(code);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _look = look;
      });
    } on HmApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _result = (give: false, message: stickerRefusal(e));
      });
    }
  }

  /// Step two: staff confirm and the server burns the code (checks it again).
  Future<void> _redeem() async {
    final code = _code.text.trim();
    if (code.isEmpty || _busy) return;
    setState(() => _busy = true);
    StickerCheck result;
    try {
      await ref.read(stickerCodeRedeemerProvider)(code);
      result = (give: true, message: 'Give a sticker');
    } on HmApiException catch (e) {
      result = (give: false, message: stickerRefusal(e));
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _result = result;
      _look = null;
      if (result.give) _code.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final result = _result;
    final hm = context.hm;
    return DeskPage(
      title: 'Sticker codes',
      subtitle:
          "Type the code from the visitor's phone, for example HM-7KQX. Each code gets one sticker.",
      pic: HmPic.meyThumbs,
      children: [
        DeskCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('sticker-code-input'),
                controller: _code,
                textCapitalization: TextCapitalization.characters,
                autocorrect: false,
                autofocus: true,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 4,
                  color: DeskColors.text,
                ),
                decoration: const InputDecoration(
                  labelText: 'Sticker code',
                  hintText: 'HM-7KQX',
                ),
                onSubmitted: (_) => _check(),
              ),
              const SizedBox(height: 16),
              DeskButton(
                key: const Key('sticker-code-redeem'),
                label: _busy ? 'Checking...' : 'Check code',
                busy: _busy,
                onPressed: _check,
              ),
              const SizedBox(height: 24),
              if (_look case final look?) ...[
                _LookupCard(look: look),
                const SizedBox(height: 16),
                DeskButton(
                  key: const Key('sticker-code-confirm'),
                  label: 'Give sticker and mark used',
                  busy: _busy,
                  onPressed:
                      look['redeemed'] == true ||
                          look['challengeDone'] != true ||
                          look['postDone'] != true
                      ? null
                      : _redeem,
                ),
                const SizedBox(height: 16),
              ],
              if (result != null)
                Semantics(
                  liveRegion: true,
                  child: Container(
                    key: const Key('sticker-code-result'),
                    padding: const EdgeInsets.all(HmSpace.xl),
                    decoration: BoxDecoration(
                      color: result.give ? hm.successTint : hm.errorTint,
                      border: Border.all(
                        color: result.give ? hm.success : hm.error,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(HmRadius.md),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          result.give ? Icons.check_circle : Icons.cancel,
                          color: result.give ? hm.success : hm.error,
                          size: 48,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Text(
                            result.message,
                            style:
                                (result.give
                                        ? text.headlineMedium
                                        : text.titleMedium)
                                    ?.copyWith(
                                      color: result.give
                                          ? hm.onSuccessTint
                                          : hm.onErrorTint,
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
      ],
    );
  }
}

/// Both checklist items as ticks, and the post by display name, before staff give the sticker.
class _LookupCard extends StatelessWidget {
  const _LookupCard({required this.look});

  final Map<String, dynamic> look;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final hm = context.hm;
    final score = look['challengeScore'];
    final post = look['post'];
    Widget tick(String label, bool ok, String key) => Row(
      key: Key(key),
      children: [
        Icon(
          ok ? Icons.check_circle : Icons.cancel,
          color: ok ? hm.success : hm.error,
          semanticLabel: ok ? 'Done' : 'Not done',
        ),
        const SizedBox(width: 12),
        Expanded(child: Text(label, style: text.titleMedium)),
      ],
    );
    return Column(
      key: const Key('sticker-code-lookup'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        tick(
          score is Map
              ? 'Passed the Expo Challenge (${score['score']}/${score['total']})'
              : 'Has not passed the Expo Challenge',
          look['challengeDone'] == true,
          'lookup-challenge',
        ),
        const SizedBox(height: 8),
        tick(
          look['postDone'] == true
              ? 'Posted on the HeyMey feed'
              : 'No qualifying feed post yet',
          look['postDone'] == true,
          'lookup-post',
        ),
        if (post is Map) ...[
          const SizedBox(height: 8),
          Text('${post['displayName']} wrote:', style: text.labelLarge),
          Text(
            '${post['body']}',
            key: const Key('lookup-post-body'),
            style: text.bodyMedium,
          ),
        ],
        if (look['redeemed'] == true) ...[
          const SizedBox(height: 8),
          Text(
            'This code was already used for a sticker.',
            style: text.titleSmall?.copyWith(color: hm.error),
          ),
        ],
      ],
    );
  }
}
