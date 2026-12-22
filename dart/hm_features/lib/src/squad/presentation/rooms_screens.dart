// Cam study rooms (ADR 0016): study together on camera, up to 6 people, adults only. Video and audio go directly
// between phones; nothing is recorded. Camera and microphone start off and each is turned on with its own reason
// screen. The timer is the server's; the app only shows it.
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../profile/application/profile_controller.dart';
import '../../study_map/application/study_providers.dart';
import '../application/room_engine.dart';
import 'squads_screens.dart' show errorText;

/// Open rooms of my squads and rooms I started or am in.
final roomsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>(
  (ref) => ref.watch(hmApiProvider).listRooms(),
);

String _fmt(Duration d) {
  if (d.isNegative) return '0:00';
  final h = d.inHours;
  final m = d.inMinutes.remainder(60).toString().padLeft(h > 0 ? 2 : 1, '0');
  final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
  return h > 0 ? '$h:$m:$s' : '$m:$s';
}

/// The rooms list: from the Create sheet ("Start a study room") or from a squad ([squadId]).
class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key, this.squadId, this.squadName});

  final String? squadId;
  final String? squadName;

  @override
  Widget build(BuildContext context) =>
      RoomsPanel(squadId: squadId, squadName: squadName);
}

/// The rooms list and its actions. As a page it has its own bar; with [inline] it sits inside the Study screen.
class RoomsPanel extends ConsumerWidget {
  const RoomsPanel({
    super.key,
    this.squadId,
    this.squadName,
    this.inline = false,
  });

  /// Shown inside another scrolling screen: no Scaffold, and the actions are buttons instead of a floating one.
  final bool inline;

  /// Set when opened from a squad: new rooms are for that squad.
  final String? squadId;
  final String? squadName;

  Future<void> _open(
    BuildContext context,
    WidgetRef ref,
    Map<String, dynamic> room,
  ) async {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => RoomScreen(roomId: '${room['id']}')),
    );
    ref.invalidate(roomsProvider);
  }

  Future<void> _join(
    BuildContext context,
    WidgetRef ref, {
    String? roomId,
    String? code,
  }) async {
    final messenger = HmToast.of(context);
    try {
      final r = await ref
          .read(hmApiProvider)
          .joinRoom(roomId: roomId, inviteCode: code);
      if (context.mounted) await _open(context, ref, r);
    } on Object catch (e) {
      messenger.show(errorText(e), kind: HmToastKind.error);
    }
  }

  Future<void> _start(BuildContext context, WidgetRef ref) async {
    final r = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => StartRoomSheet(squadId: squadId, squadName: squadName),
    );
    if (r != null && context.mounted) await _open(context, ref, r);
  }

  Future<void> _code(BuildContext context, WidgetRef ref) async {
    final code = await showDialog<String>(
      context: context,
      builder: (_) => const _RoomCodeDialog(),
    );
    if (code != null && code.isNotEmpty && context.mounted) {
      await _join(context, ref, code: code);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final rooms = ref.watch(roomsProvider);
    final items = (rooms.value ?? const <Map<String, dynamic>>[])
        .where((r) => squadId == null || r['squadId'] == squadId)
        .toList();
    final intro = Text(
      'Study on camera with up to 5 others. Camera and mic start off. Nothing is recorded.',
      style: text.bodyMedium?.copyWith(color: p.textMuted),
    );
    final list = <Widget>[
      if (rooms.isLoading && rooms.value == null)
        const Center(child: HmSpinner())
      else if (rooms.hasError)
        HmErrorView(
          key: const Key('rooms-error'),
          message: errorText(rooms.error!),
          onRetry: () => ref.invalidate(roomsProvider),
        )
      else if (items.isEmpty)
        HmCard(
          key: const Key('rooms-empty'),
          child: Text(
            squadId == null
                ? "No open rooms right now. Start one, or join a friend's room with its code."
                : 'No open rooms in this squad right now. Start one and your squad can join.',
            style: text.bodyLarge,
          ),
        )
      else
        for (final r in items)
          Padding(
            padding: const EdgeInsets.only(bottom: HmSpace.sm),
            child: _RoomTile(
              room: r,
              onJoin: () => r['squadId'] == null && r['inviteCode'] != null
                  ? _join(context, ref, code: '${r['inviteCode']}')
                  : _join(context, ref, roomId: '${r['id']}'),
            ),
          ),
    ];
    if (inline) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          intro,
          const SizedBox(height: HmSpace.md),
          HmPrimaryButton(
            key: const Key('rooms-start'),
            label: 'Start a study room',
            icon: Icons.video_call_rounded,
            onPressed: () => _start(context, ref),
          ),
          const SizedBox(height: HmSpace.sm),
          HmSecondaryButton(
            key: const Key('rooms-join-code'),
            label: 'Join with a code',
            onPressed: () => _code(context, ref),
          ),
          const SizedBox(height: HmSpace.md),
          ...list,
        ],
      );
    }
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: Text(squadName == null ? 'Study rooms' : '$squadName rooms'),
        actions: [
          IconButton(
            key: const Key('rooms-join-code'),
            tooltip: 'Join with a code',
            icon: const Icon(Icons.vpn_key_outlined),
            onPressed: () => _code(context, ref),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('rooms-start'),
        onPressed: () => _start(context, ref),
        icon: const Icon(Icons.video_call_rounded),
        label: const Text('Start a study room'),
      ),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(roomsProvider),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            HmSpace.lg,
            HmSpace.md,
            HmSpace.lg,
            96,
          ),
          children: [
            intro,
            const SizedBox(height: HmSpace.md),
            ...list,
          ],
        ),
      ),
    );
  }
}

class _RoomTile extends StatelessWidget {
  const _RoomTile({required this.room, required this.onJoin});
  final Map<String, dynamic> room;
  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final ends = DateTime.tryParse('${room['endsAt']}')?.toLocal();
    final here = room['peopleNow'] as int? ?? 0;
    final max = room['maxPeople'] as int? ?? 6;
    final endsText = ends == null
        ? ''
        : ' · ends ${TimeOfDay.fromDateTime(ends).format(context)}';
    return HmCard(
      key: Key('room-${room['id']}'),
      child: Row(
        children: [
          Icon(Icons.videocam_outlined, color: p.textMuted),
          const SizedBox(width: HmSpace.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${room['title']}',
                  style: text.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '$here of $max here$endsText',
                  style: text.bodyMedium?.copyWith(color: p.textMuted),
                ),
              ],
            ),
          ),
          TextButton(
            key: Key('room-join-${room['id']}'),
            onPressed: onJoin,
            child: Text(room['joined'] == true ? 'Open' : 'Join'),
          ),
        ],
      ),
    );
  }
}

class _RoomCodeDialog extends StatefulWidget {
  const _RoomCodeDialog();
  @override
  State<_RoomCodeDialog> createState() => _RoomCodeDialogState();
}

class _RoomCodeDialogState extends State<_RoomCodeDialog> {
  final _c = TextEditingController();
  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => HmDialog(
    title: const Text('Join with a code'),
    content: TextField(
      key: const Key('room-code-field'),
      controller: _c,
      autofocus: true,
      textCapitalization: TextCapitalization.characters,
      decoration: const InputDecoration(labelText: 'Room code'),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
      TextButton(
        key: const Key('room-code-join'),
        onPressed: () =>
            Navigator.of(context).pop(_c.text.trim().toUpperCase()),
        child: const Text('Join'),
      ),
    ],
  );
}

/// Start a room: a title and how long. A squad room is for the squad; any other room gets a code to share.
/// Room length presets in minutes: 1h, 2h, 4h, 8h, 12h. Anything from 15 minutes to 15 hours is allowed via Custom.
const roomPresetMinutes = [60, 120, 240, 480, 720];

String roomMinutesLabel(int m) =>
    m < 60 ? '$m min' : '${m ~/ 60} h${m % 60 == 0 ? '' : ' ${m % 60} min'}';

class StartRoomSheet extends ConsumerStatefulWidget {
  const StartRoomSheet({super.key, this.squadId, this.squadName});
  final String? squadId;
  final String? squadName;
  @override
  ConsumerState<StartRoomSheet> createState() => _StartRoomSheetState();
}

class _StartRoomSheetState extends ConsumerState<StartRoomSheet> {
  final _title = TextEditingController(text: 'Study together');
  int _minutes = 60;
  bool _custom = false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    setState(() => _busy = true);
    final messenger = HmToast.of(context);
    try {
      final r = await ref
          .read(hmApiProvider)
          .createRoom(
            title: _title.text.trim(),
            minutes: _minutes,
            squadId: widget.squadId,
          );
      if (mounted) Navigator.of(context).pop(r);
    } on Object catch (e) {
      messenger.show(errorText(e), kind: HmToastKind.error);
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        HmSpace.lg,
        0,
        HmSpace.lg,
        HmSpace.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Start a study room',
            style: text.titleLarge?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: HmSpace.sm),
          Text(
            widget.squadName == null
                ? 'You get a code to share. Only people with the code can join.'
                : 'Members of ${widget.squadName} can join.',
            style: text.bodyMedium,
          ),
          const SizedBox(height: HmSpace.md),
          TextField(
            key: const Key('room-title'),
            controller: _title,
            maxLength: 60,
            decoration: const InputDecoration(labelText: 'Room name'),
          ),
          Text('How long', style: text.titleSmall),
          const SizedBox(height: HmSpace.xs),
          Wrap(
            spacing: HmSpace.sm,
            runSpacing: HmSpace.xs,
            children: [
              for (final m in roomPresetMinutes)
                ChoiceChip(
                  key: Key('room-minutes-$m'),
                  label: Text(roomMinutesLabel(m)),
                  selected: !_custom && _minutes == m,
                  onSelected: (_) => setState(() {
                    _custom = false;
                    _minutes = m;
                  }),
                ),
              ChoiceChip(
                key: const Key('room-minutes-custom'),
                label: const Text('Custom'),
                selected: _custom,
                onSelected: (_) => setState(() => _custom = true),
              ),
            ],
          ),
          if (_custom) ...[
            Text(
              roomMinutesLabel(_minutes),
              key: const Key('room-custom-label'),
              style: text.titleMedium,
            ),
            Slider(
              key: const Key('room-custom-slider'),
              value: _minutes.toDouble(),
              min: 15,
              max: 900,
              divisions: 59,
              label: roomMinutesLabel(_minutes),
              semanticFormatterCallback: (v) => roomMinutesLabel(v.round()),
              onChanged: (v) => setState(() => _minutes = v.round()),
            ),
          ],
          const SizedBox(height: HmSpace.lg),
          HmPrimaryButton(
            key: const Key('room-create'),
            label: 'Start room',
            icon: Icons.video_call_rounded,
            onPressed: _busy ? null : _go,
          ),
        ],
      ),
    );
  }
}

/// The reason screen before the phone asks for the camera or the microphone. True when the learner agrees.
Future<bool> explainRoomMedia(
  BuildContext context, {
  required bool camera,
}) async =>
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => RoomMediaExplainer(camera: camera)),
    ) ??
    false;

class RoomMediaExplainer extends StatelessWidget {
  const RoomMediaExplainer({super.key, required this.camera});
  final bool camera;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final what = camera ? 'camera' : 'microphone';
    Widget point(IconData icon, String s) => Padding(
      padding: const EdgeInsets.only(bottom: HmSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: p.success, size: 22),
          const SizedBox(width: HmSpace.md),
          Expanded(child: Text(s, style: text.bodyLarge)),
        ],
      ),
    );
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(backgroundColor: p.background),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            Semantics(
              header: true,
              child: Text(
                camera ? 'Show your desk to the room' : 'Talk to the room',
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Text(
              camera
                  ? 'The people in this room will see your front camera while it is on.'
                  : 'The people in this room will hear you while your mic is on.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: HmSpace.lg),
            point(
              Icons.videocam_off_outlined,
              'Nothing is recorded or saved by HeyMey.',
            ),
            point(
              Icons.devices_rounded,
              'It goes straight to the other phones in the room, not through HeyMey.',
            ),
            point(
              Icons.power_settings_new_rounded,
              'Turn it off any time. It turns off when you leave the room.',
            ),
            const SizedBox(height: HmSpace.sm),
            Text(
              'Your phone will ask to allow the $what next.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            const SizedBox(height: HmSpace.xl),
            HmPrimaryButton(
              key: const Key('room-media-allow'),
              label: camera ? 'Turn on camera' : 'Turn on mic',
              icon: camera ? Icons.videocam_rounded : Icons.mic_rounded,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('room-media-not-now'),
              label: 'Not now',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// One room: a grid of video tiles (or names only in audio-only mode), the shared timer and the controls.
class RoomScreen extends ConsumerStatefulWidget {
  const RoomScreen({super.key, required this.roomId});
  final String roomId;
  @override
  ConsumerState<RoomScreen> createState() => _RoomScreenState();
}

class _RoomScreenState extends ConsumerState<RoomScreen> {
  late final RoomEngine _engine;
  Timer? _clock;
  bool _askedCamera = false;
  bool _askedMic = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final calm = ref.read(meProvider).value?.calmMode ?? false;
    final lite = ref.read(liteModeProvider);
    _engine = RoomEngine(
      api: ref.read(hmApiProvider),
      roomId: widget.roomId,
      receiveVideo: !(calm || lite),
    )..addListener(_changed);
    unawaited(
      _engine.start().catchError((Object e) {
        if (mounted) setState(() => _error = errorText(e));
      }),
    );
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _clock?.cancel();
    _engine.removeListener(_changed);
    unawaited(_engine.leave().whenComplete(_engine.dispose));
    super.dispose();
  }

  Future<void> _toggleCamera() async {
    if (!_engine.cameraOn && !_askedCamera) {
      if (!await explainRoomMedia(context, camera: true)) return;
      _askedCamera = true;
    }
    await _guard(() => _engine.setCamera(!_engine.cameraOn));
  }

  Future<void> _toggleMic() async {
    if (!_engine.micOn && !_askedMic) {
      if (!await explainRoomMedia(context, camera: false)) return;
      _askedMic = true;
    }
    await _guard(() => _engine.setMic(!_engine.micOn));
  }

  Future<void> _guard(Future<void> Function() f) async {
    final messenger = HmToast.of(context);
    try {
      await f();
    } on Object catch (e) {
      messenger.show(
        e is HmApiException
            ? errorText(e)
            : 'Your phone did not allow this. You can allow it in Settings.',
      );
    }
  }

  Future<void> _report() async {
    final reason = await showHmSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final r in const {
              'harassment': 'Bullying or harassment',
              'hate': 'Hate',
              'spam': 'Spam',
              'self_harm': 'Someone may be at risk',
              'other': 'Something else',
            }.entries)
              ListTile(
                title: Text(r.value),
                onTap: () => Navigator.of(c).pop(r.key),
              ),
          ],
        ),
      ),
    );
    if (reason == null || !mounted) return;
    final nav = Navigator.of(context);
    await _guard(
      () => ref.read(hmApiProvider).reportRoom(widget.roomId, reason),
    );
    if (mounted) {
      HmToast.of(
        context,
      ).success('Thanks. A moderator will look at this room.');
      nav.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final room = _engine.room;
    final isOwner = room?['isOwner'] == true;
    final ends = DateTime.tryParse('${room?['endsAt']}');
    final left = ends?.difference(_engine.serverNow);
    final code = room?['inviteCode'];
    final tiles = <Widget>[
      _Tile(
        name: 'You',
        renderer: _engine.cameraOn ? _engine.localRenderer : null,
        mirror: true,
        muted: !_engine.micOn,
      ),
      for (final v in _engine.peers.values)
        _Tile(
          name: v.displayName,
          renderer: v.hasVideo && _engine.receiveVideo ? v.renderer : null,
          connecting: !v.connected,
          muted: v.mutedByMe,
          onMenu: (action) async {
            if (action == 'mute') {
              await _engine.setMutedByMe(v.userId, !v.mutedByMe);
            }
            if (action == 'remove') {
              await _guard(
                () => ref
                    .read(hmApiProvider)
                    .removeRoomPeer(widget.roomId, v.userId),
              );
            }
          },
          canRemove: isOwner,
        ),
    ];
    return Scaffold(
      backgroundColor: p.background,
      appBar: AppBar(
        backgroundColor: p.background,
        title: Text('${room?['title'] ?? 'Study room'}'),
        actions: [
          PopupMenuButton<String>(
            key: const Key('room-menu'),
            onSelected: (v) async {
              if (v == 'report') await _report();
              if (v == 'audio') {
                setState(() => _engine.receiveVideo = !_engine.receiveVideo);
              }
              if (v == 'close') {
                await _guard(
                  () => ref.read(hmApiProvider).closeRoom(widget.roomId),
                );
                if (context.mounted) Navigator.of(context).pop();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'audio',
                child: Text(
                  _engine.receiveVideo
                      ? 'Audio only (hide video)'
                      : 'Show video',
                ),
              ),
              const PopupMenuItem(
                value: 'report',
                child: Text('Report this room'),
              ),
              if (isOwner)
                const PopupMenuItem(
                  value: 'close',
                  child: Text('End room for everyone'),
                ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: _error != null || _engine.closed
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(HmSpace.lg),
                  child: Text(
                    _error ??
                        (_engine.closedReason == 'ROOM_CLOSED'
                            ? 'This study room has ended.'
                            : 'You are no longer in this room.'),
                    style: text.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            : Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: HmSpace.lg,
                      vertical: HmSpace.sm,
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          label: 'Time left',
                          child: Text(
                            left == null ? '' : _fmt(left),
                            style: text.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                        const Spacer(),
                        if (code is String && code.isNotEmpty)
                          TextButton.icon(
                            key: const Key('room-copy-code'),
                            onPressed: () =>
                                Clipboard.setData(ClipboardData(text: code)),
                            icon: const Icon(Icons.copy_rounded, size: 18),
                            label: Text('Code $code'),
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: GridView.count(
                      padding: const EdgeInsets.all(HmSpace.sm),
                      crossAxisCount: tiles.length <= 2 ? 1 : 2,
                      childAspectRatio: tiles.length <= 2 ? 4 / 3 : 3 / 4,
                      mainAxisSpacing: HmSpace.sm,
                      crossAxisSpacing: HmSpace.sm,
                      children: tiles,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(HmSpace.md),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        IconButton.filledTonal(
                          key: const Key('room-camera'),
                          tooltip: _engine.cameraOn
                              ? 'Camera off'
                              : 'Camera on',
                          icon: Icon(
                            _engine.cameraOn
                                ? Icons.videocam_rounded
                                : Icons.videocam_off_rounded,
                          ),
                          onPressed: _toggleCamera,
                        ),
                        IconButton.filledTonal(
                          key: const Key('room-mic'),
                          tooltip: _engine.micOn ? 'Mic off' : 'Mic on',
                          icon: Icon(
                            _engine.micOn
                                ? Icons.mic_rounded
                                : Icons.mic_off_rounded,
                          ),
                          onPressed: _toggleMic,
                        ),
                        IconButton.filled(
                          key: const Key('room-leave'),
                          tooltip: 'Leave room',
                          style: IconButton.styleFrom(backgroundColor: p.error),
                          icon: const Icon(Icons.call_end_rounded),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.name,
    this.renderer,
    this.mirror = false,
    this.connecting = false,
    this.muted = false,
    this.onMenu,
    this.canRemove = false,
  });
  final String name;
  final RTCVideoRenderer? renderer;
  final bool mirror;
  final bool connecting;
  final bool muted;
  final Future<void> Function(String action)? onMenu;
  final bool canRemove;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(HmRadius.md),
      child: ColoredBox(
        color: p.surface,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (renderer != null)
              RTCVideoView(
                renderer!,
                mirror: mirror,
                objectFit: RTCVideoViewObjectFit.RTCVideoViewObjectFitCover,
              )
            else
              Center(
                child: Icon(Icons.person_rounded, size: 48, color: p.textMuted),
              ),
            Positioned(
              left: HmSpace.sm,
              right: HmSpace.sm,
              bottom: HmSpace.sm,
              child: Row(
                children: [
                  if (muted)
                    Icon(Icons.mic_off_rounded, size: 16, color: p.textMuted),
                  Expanded(
                    child: Text(
                      connecting ? '$name · connecting' : name,
                      overflow: TextOverflow.ellipsis,
                      style: text.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  if (onMenu != null)
                    PopupMenuButton<String>(
                      tooltip: 'Options for $name',
                      onSelected: (v) => onMenu?.call(v),
                      itemBuilder: (_) => [
                        PopupMenuItem(
                          value: 'mute',
                          child: Text(muted ? 'Unmute for me' : 'Mute for me'),
                        ),
                        if (canRemove)
                          const PopupMenuItem(
                            value: 'remove',
                            child: Text('Remove from room'),
                          ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
