import 'package:hm_core/hm_core.dart';
import 'package:hm_design/hm_design.dart';
import 'package:material_ui/material_ui.dart';

import '../../feed/domain/feed_models.dart' show FollowState;

/// Follow, Requested or Following. Used in search results, suggestions and lists. Tapping Follow asks (a private
/// account decides), tapping Requested takes the request back, tapping Following unfollows.
class FollowStateButton extends StatelessWidget {
  const FollowStateButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.busy = false,
    this.name,
    this.text,
  });

  final FollowState state;
  final VoidCallback? onPressed;
  final bool busy;

  /// Read aloud with the label ("Follow Kavi").
  final String? name;

  /// Replaces the default label ("Follow back" instead of "Follow").
  final String? text;

  static String label(FollowState s) => switch (s) {
    FollowState.none => 'Follow',
    FollowState.requested => 'Requested',
    FollowState.following => 'Following',
  };

  @override
  Widget build(BuildContext context) {
    final text = this.text ?? label(state);
    final tap = busy ? null : onPressed;
    final child = busy
        ? const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(text, maxLines: 1, overflow: TextOverflow.ellipsis);
    const style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(88, 40)),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: HmSpace.md),
      ),
    );
    return Semantics(
      button: true,
      label: name == null ? text : '$text $name',
      excludeSemantics: true,
      child: state == FollowState.none
          ? FilledButton(onPressed: tap, style: style, child: child)
          : OutlinedButton(onPressed: tap, style: style, child: child),
    );
  }
}

/// Follow or take back, the way the server decides it. Returns the new state: following, requested (private
/// account) or none. Throws what the API threw, for the caller to show.
Future<FollowState> toggleFollow(
  HmApi api,
  String userId,
  FollowState current,
) async {
  final on = current == FollowState.none;
  final r = await api.follow(userId, on);
  final s = r['followState'];
  if (s != null) return FollowState.parse(s);
  // An older server answers without a state: a follow it accepted is a follow.
  return on ? FollowState.following : FollowState.none;
}
