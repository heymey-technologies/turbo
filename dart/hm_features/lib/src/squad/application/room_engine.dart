// Cam study rooms (ADR 0016): a WebRTC mesh of up to 6 people. Video and audio go directly between phones; the API
// only relays signalling text (offer, answer, ICE candidates) which this engine polls every 1 to 2 seconds while the
// room screen is open. Camera and microphone start off; nothing is recorded.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:hm_core/hm_core.dart';

/// One other person in the room, as this phone sees them.
class RoomPeerView {
  RoomPeerView({
    required this.userId,
    required this.displayName,
    required this.isOwner,
  });
  final String userId;
  String displayName;
  bool isOwner;

  /// True once media flows between the two phones (not just "in the room").
  bool connected = false;
  bool mutedByMe = false;
  RTCVideoRenderer? renderer;
  bool hasVideo = false;
}

/// Runs one room: polls state and signals, keeps one peer connection per other person, and switches the local
/// camera and microphone. A [ChangeNotifier] so the screen redraws when people come, go or connect.
class RoomEngine extends ChangeNotifier {
  RoomEngine({
    required this.api,
    required this.roomId,
    this.receiveVideo = true,
  });

  final HmApi api;
  final String roomId;

  /// False in Calm or Lite mode, or when the learner picks audio only: other people's video is not shown.
  bool receiveVideo;

  String? myId;
  Map<String, dynamic>? room;
  Duration clockOffset = Duration.zero;
  final peers = <String, RoomPeerView>{};
  final _pcs = <String, RTCPeerConnection>{};
  final _pendingIce = <String, List<RTCIceCandidate>>{};
  List<Map<String, dynamic>> _iceServers = const [];
  Timer? _timer;
  int _ticks = 0;
  bool _busy = false;
  bool closed = false;
  String? closedReason;

  MediaStreamTrack? _camTrack;
  MediaStreamTrack? _micTrack;
  MediaStream? _localStream;
  final localRenderer = RTCVideoRenderer();
  bool get cameraOn => _camTrack != null;
  bool get micOn => _micTrack != null;

  /// Server time now, for the shared timer (never the phone clock alone).
  DateTime get serverNow => DateTime.now().add(clockOffset);

  Future<void> start() async {
    await localRenderer.initialize();
    await _refreshState();
    final pollMs = (room?['pollMs'] as int?) ?? 1500;
    _timer = Timer.periodic(Duration(milliseconds: pollMs), (_) => _tick());
  }

  Future<void> _tick() async {
    if (_busy || closed) return;
    _busy = true;
    try {
      await _pollSignals();
      if (++_ticks % 4 == 0) await _refreshState();
    } on HmApiException catch (e) {
      if (e.code == 'ROOM_CLOSED' ||
          e.code == 'ROOM_NOT_IN' ||
          e.code == 'ROOM_NOT_FOUND') {
        closed = true;
        closedReason = e.code;
        await _teardown();
        notifyListeners();
      }
    } on Object {
      // A dropped poll is retried on the next tick.
    } finally {
      _busy = false;
    }
  }

  Future<void> _refreshState() async {
    final s = await api.roomState(roomId);
    room = (s['room'] as Map).cast<String, dynamic>()..['pollMs'] = s['pollMs'];
    final server = DateTime.tryParse('${s['serverNow']}');
    if (server != null) clockOffset = server.difference(DateTime.now());
    _iceServers = [
      for (final i in (s['iceServers'] as List? ?? const []))
        {
          'urls': (i as Map)['urls'],
          if (i['username'] != null) 'username': i['username'],
          if (i['credential'] != null) 'credential': i['credential'],
        },
    ];
    final present = <String>{};
    for (final raw in (s['peers'] as List? ?? const [])) {
      final p = (raw as Map).cast<String, dynamic>();
      final id = '${p['userId']}';
      if (p['isMe'] == true) {
        myId = id;
        continue;
      }
      present.add(id);
      final view = peers.putIfAbsent(
        id,
        () => RoomPeerView(
          userId: id,
          displayName: '${p['displayName']}',
          isOwner: p['isOwner'] == true,
        ),
      );
      view
        ..displayName = '${p['displayName']}'
        ..isOwner = p['isOwner'] == true;
      // The person with the smaller id makes the offer, so two phones never offer to each other at once.
      if (!_pcs.containsKey(id) && myId != null && myId!.compareTo(id) < 0) {
        await _offerTo(id);
      }
    }
    for (final gone in peers.keys.where((k) => !present.contains(k)).toList()) {
      await _dropPeer(gone);
    }
    notifyListeners();
  }

  Future<void> _pollSignals() async {
    final r = await api.roomSignals(roomId);
    final server = DateTime.tryParse('${r['serverNow']}');
    if (server != null) clockOffset = server.difference(DateTime.now());
    for (final raw in (r['items'] as List? ?? const [])) {
      final s = (raw as Map).cast<String, dynamic>();
      await _onSignal('${s['fromUserId']}', '${s['kind']}', '${s['payload']}');
    }
  }

  Future<RTCPeerConnection> _connection(
    String peerId, {
    required bool offerer,
  }) async {
    final existing = _pcs[peerId];
    if (existing != null) return existing;
    final pc = await createPeerConnection({
      'iceServers': _iceServers,
      'sdpSemantics': 'unified-plan',
    });
    _pcs[peerId] = pc;
    pc.onIceCandidate = (c) {
      if (c.candidate == null) return;
      unawaited(_send(peerId, 'ice', jsonEncode(c.toMap())));
    };
    pc.onConnectionState = (state) {
      final v = peers[peerId];
      if (v == null) return;
      v.connected =
          state == RTCPeerConnectionState.RTCPeerConnectionStateConnected;
      notifyListeners();
    };
    pc.onTrack = (event) => unawaited(_onRemoteTrack(peerId, event));
    if (offerer) {
      // Send and receive slots exist from the start, so turning the camera or mic on later needs no new offer.
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeVideo,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv),
      );
      await pc.addTransceiver(
        kind: RTCRtpMediaType.RTCRtpMediaTypeAudio,
        init: RTCRtpTransceiverInit(direction: TransceiverDirection.SendRecv),
      );
      await _attachLocal(pc);
    }
    return pc;
  }

  Future<void> _attachLocal(RTCPeerConnection pc) async {
    for (final t in await pc.getTransceivers()) {
      final kind = t.receiver.track?.kind;
      if (kind == 'video') await t.sender.replaceTrack(_camTrack);
      if (kind == 'audio') await t.sender.replaceTrack(_micTrack);
    }
  }

  Future<void> _onRemoteTrack(String peerId, RTCTrackEvent event) async {
    final v = peers[peerId];
    if (v == null) return;
    final track = event.track;
    if (track.kind == 'audio') {
      track.enabled = !v.mutedByMe;
      return;
    }
    if (!receiveVideo) {
      track.enabled = false;
      return;
    }
    final renderer = v.renderer ?? RTCVideoRenderer();
    if (v.renderer == null) {
      await renderer.initialize();
      v.renderer = renderer;
    }
    final stream = event.streams.isNotEmpty
        ? event.streams.first
        : await createLocalMediaStream('r-$peerId');
    if (event.streams.isEmpty) await stream.addTrack(track);
    renderer.srcObject = stream;
    v.hasVideo = true;
    notifyListeners();
  }

  Future<void> _offerTo(String peerId) async {
    final pc = await _connection(peerId, offerer: true);
    final offer = await pc.createOffer();
    await pc.setLocalDescription(offer);
    await _send(peerId, 'offer', jsonEncode(offer.toMap()));
  }

  Future<void> _onSignal(String from, String kind, String payload) async {
    switch (kind) {
      case 'offer':
        await _dropConnection(from);
        final pc = await _connection(from, offerer: false);
        final m = jsonDecode(payload) as Map<String, dynamic>;
        await pc.setRemoteDescription(
          RTCSessionDescription(m['sdp'] as String?, m['type'] as String?),
        );
        await _attachLocal(pc);
        await _flushIce(from, pc);
        final answer = await pc.createAnswer();
        await pc.setLocalDescription(answer);
        await _send(from, 'answer', jsonEncode(answer.toMap()));
      case 'answer':
        final pc = _pcs[from];
        if (pc == null) return;
        final m = jsonDecode(payload) as Map<String, dynamic>;
        await pc.setRemoteDescription(
          RTCSessionDescription(m['sdp'] as String?, m['type'] as String?),
        );
        await _flushIce(from, pc);
      case 'ice':
        final m = jsonDecode(payload) as Map<String, dynamic>;
        final c = RTCIceCandidate(
          m['candidate'] as String?,
          m['sdpMid'] as String?,
          m['sdpMLineIndex'] as int?,
        );
        final pc = _pcs[from];
        if (pc == null || await pc.getRemoteDescription() == null) {
          (_pendingIce[from] ??= []).add(c);
        } else {
          await pc.addCandidate(c);
        }
      case 'bye':
        await _dropPeer(from);
        notifyListeners();
    }
  }

  Future<void> _flushIce(String peerId, RTCPeerConnection pc) async {
    for (final c in _pendingIce.remove(peerId) ?? const <RTCIceCandidate>[]) {
      await pc.addCandidate(c);
    }
  }

  Future<void> _send(String to, String kind, String payload) =>
      api.sendRoomSignal(roomId, toUserId: to, kind: kind, payload: payload);

  Future<void> _dropConnection(String peerId) async {
    final pc = _pcs.remove(peerId);
    _pendingIce.remove(peerId);
    await pc?.close();
  }

  Future<void> _dropPeer(String peerId) async {
    await _dropConnection(peerId);
    final v = peers.remove(peerId);
    v?.renderer?.srcObject = null;
    await v?.renderer?.dispose();
  }

  /// Turns the camera on or off. The phone asks for camera permission the first time (Android runtime permission).
  Future<void> setCamera(bool on) async {
    if (on == cameraOn) return;
    if (on) {
      final s = await navigator.mediaDevices.getUserMedia({
        'audio': false,
        'video': {
          'facingMode': 'user',
          'width': 320,
          'height': 240,
          'frameRate': 15,
        },
      });
      _camTrack = s.getVideoTracks().first;
      _localStream = s;
      localRenderer.srcObject = s;
    } else {
      await _camTrack?.stop();
      _camTrack = null;
      localRenderer.srcObject = null;
      await _localStream?.dispose();
      _localStream = null;
    }
    for (final pc in _pcs.values) {
      await _attachLocal(pc);
    }
    notifyListeners();
  }

  /// Turns the microphone on or off. The phone asks for microphone permission the first time.
  Future<void> setMic(bool on) async {
    if (on == micOn) return;
    if (on) {
      final s = await navigator.mediaDevices.getUserMedia({
        'audio': true,
        'video': false,
      });
      _micTrack = s.getAudioTracks().first;
    } else {
      await _micTrack?.stop();
      _micTrack = null;
    }
    for (final pc in _pcs.values) {
      await _attachLocal(pc);
    }
    notifyListeners();
  }

  /// Mutes one person on this phone only. They are not told.
  Future<void> setMutedByMe(String peerId, bool muted) async {
    final v = peers[peerId];
    final pc = _pcs[peerId];
    if (v == null) return;
    v.mutedByMe = muted;
    for (final r in await pc?.getReceivers() ?? const <RTCRtpReceiver>[]) {
      if (r.track?.kind == 'audio') r.track!.enabled = !muted;
    }
    notifyListeners();
  }

  Future<void> leave() async {
    for (final id in _pcs.keys.toList()) {
      try {
        await _send(id, 'bye', '{}');
      } catch (e, st) {
        // The peer may already be gone; leaving must still finish, but the failure is kept for diagnosis.
        debugPrint('room bye to $id failed: $e\n$st');
      }
    }
    try {
      await api.leaveRoom(roomId);
    } on Object {
      // One retry: a dropped request must not leave the learner in the room.
      try {
        await api.leaveRoom(roomId);
      } on Object {
        // The server times the room out; local teardown still runs.
      }
    }
    await _teardown();
  }

  Future<void> _teardown() async {
    _timer?.cancel();
    _timer = null;
    for (final id in peers.keys.toList()) {
      await _dropPeer(id);
    }
    await setCamera(false);
    await setMic(false);
  }

  bool _disposed = false;

  @override
  void notifyListeners() {
    if (!_disposed) super.notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    unawaited(_teardown().whenComplete(localRenderer.dispose));
    super.dispose();
  }
}
