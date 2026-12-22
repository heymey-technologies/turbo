// Cam focus (Phase 5, honest v1): the learner's own front camera as a study mirror behind the timer.
// Off by default. Asked for only when tapped, with the reason first. Nothing is recorded, saved, uploaded or
// shown to anyone else; the camera closes when the session ends, the screen closes or the app goes to the back.
// Studying on camera with other people is the cam study room (squad/rooms_screens.dart, ADR 0016).
import 'package:camera/camera.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

/// Opens the front camera. A seam so tests never touch a real camera.
abstract interface class StudyMirrorCamera {
  Future<CameraController?> open();
}

class DeviceStudyMirrorCamera implements StudyMirrorCamera {
  const DeviceStudyMirrorCamera();

  @override
  Future<CameraController?> open() async {
    final cams = await availableCameras();
    if (cams.isEmpty) return null;
    final front = cams.firstWhere(
      (c) => c.lensDirection == CameraLensDirection.front,
      orElse: () => cams.first,
    );
    final c = CameraController(front, ResolutionPreset.low, enableAudio: false);
    await c.initialize();
    return c;
  }
}

final studyMirrorCameraProvider = Provider<StudyMirrorCamera>(
  (ref) => const DeviceStudyMirrorCamera(),
);

/// The reason screen before the camera permission. True when the learner chose to turn the camera on.
Future<bool> explainCamFocus(BuildContext context) async =>
    await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const CamFocusExplainer()),
    ) ??
    false;

class CamFocusExplainer extends StatelessWidget {
  const CamFocusExplainer({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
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
    return HmScreen(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HmSpace.lg),
          children: [
            const Center(
              child: ExcludeSemantics(child: HmMey(HmPic.meyReading, size: 96)),
            ),
            const SizedBox(height: HmSpace.lg),
            Semantics(
              header: true,
              child: Text(
                'Study in front of a mirror',
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: HmSpace.md),
            Text(
              'Cam focus shows your own front camera behind the timer. Seeing yourself at your desk can help you stay put.',
              style: text.bodyLarge,
            ),
            const SizedBox(height: HmSpace.lg),
            point(Icons.videocam_off_outlined, 'Nothing is recorded or saved.'),
            point(
              Icons.cloud_off_outlined,
              'Nothing is uploaded or shown to anyone else. Only you see it, on this screen.',
            ),
            point(
              Icons.power_settings_new_rounded,
              'The camera turns off when you end the session, leave this screen or tap Camera off.',
            ),
            const SizedBox(height: HmSpace.sm),
            Text(
              'Your phone will ask to allow the camera next.',
              style: text.bodyMedium?.copyWith(color: p.textMuted),
            ),
            const SizedBox(height: HmSpace.xl),
            HmPrimaryButton(
              key: const Key('cam-focus-allow'),
              label: 'Turn on camera',
              icon: Icons.videocam_rounded,
              onPressed: () => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: HmSpace.sm),
            HmSecondaryButton(
              key: const Key('cam-focus-not-now'),
              label: 'Not now',
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}

/// The mirror itself: a full-bleed camera preview with a soft scrim so the timer stays readable.
class StudyMirror extends StatelessWidget {
  const StudyMirror({super.key, required this.controller, required this.scrim});
  final CameraController controller;

  /// Laid over the picture so the timer stays readable (the theme background, part see-through).
  final Color scrim;

  @override
  Widget build(BuildContext context) {
    final ratio = controller.value.isInitialized
        ? controller.value.aspectRatio
        : 3 / 4;
    return ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          FittedBox(
            fit: BoxFit.cover,
            clipBehavior: Clip.hardEdge,
            child: SizedBox(
              width: 300,
              height: 300 * ratio,
              child: CameraPreview(controller),
            ),
          ),
          ColoredBox(color: scrim),
        ],
      ),
    );
  }
}
