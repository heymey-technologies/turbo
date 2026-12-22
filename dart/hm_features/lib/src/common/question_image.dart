import 'package:material_ui/material_ui.dart';
import 'package:hm_design/hm_design.dart';

/// A picture or diagram on a question or an option (release 2.1). Tap to open it full screen and pinch to zoom.
/// The description is read by screen readers and shown in place of the picture when it cannot load (offline),
/// so the question can still be answered. The widget itself lives in hm_design ([HmZoomImage]) so lessons
/// and Desk previews use the same one.
class QuestionImage extends StatelessWidget {
  const QuestionImage({
    super.key,
    required this.url,
    this.alt,
    this.maxHeight = 240,
  });

  final String url;
  final String? alt;
  final double maxHeight;

  @override
  Widget build(BuildContext context) => HmZoomImage(
    url: url,
    alt: alt,
    fallbackLabel: 'Picture for this question',
    maxHeight: maxHeight,
  );
}
