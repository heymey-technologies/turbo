import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../tokens.dart';
import 'bento.dart';
import 'buttons.dart';
import 'mey.dart';

/// The uniform screen system (plan v2 section 5, Premium feel): every mobile screen uses one
/// scaffold, one hero, one section header and one set of empty, error and loading states, so the
/// app reads as one product.

/// Mey's moods, as listed in the plan's mascot table. Each mood has one job.
enum HmMood {
  /// Greeting, onboarding, story cards, friendly empty states.
  wave(HmPic.meyWave),

  /// Doubts, AI help, loading that takes a while, hard questions.
  think(HmPic.meyThink),

  /// Lamp lit, Gold, level up, mock finished, weekly goal done.
  cheer(HmPic.meyCheer),

  /// The big wins: level up, Gold.
  fired(HmPic.meyFired),

  /// Chest prizes, game wins, trophies, a friend joined.
  wow(HmPic.meyWow),

  /// A wink: trophies and small wins.
  wink(HmPic.meyWink),

  /// Errors and offline. Kind, never mocking.
  oops(HmPic.meyOops),

  /// Worried: a wrong answer explained, something needs attention.
  worried(HmPic.meyWorried),

  /// Calm Mode, night study, a focus break, nothing to do yet.
  sleep(HmPic.meySleep),

  /// Props: Map, lessons, plan, alerts, practice, groups.
  lamp(HmPic.meyHoldLamp),
  reading(HmPic.meyReading),
  calendar(HmPic.meyCalendar),
  bell(HmPic.meyBell),
  pencil(HmPic.meyPencil),
  squad(HmPic.meySquad);

  const HmMood(this.pic);
  final HmPic pic;
}

/// Page padding on every screen.
const double kHmScreenPadding = 20;

/// Widest content column. Wider windows (tablets, the web app) centre it.
const double kHmScreenMaxWidth = 640;

/// The standard screen: a calm app bar with the title in Nunito ExtraBold, the theme background,
/// 20 px padding, a centred 640 px column and safe areas. Give it [children] for a scrolling list
/// of sections, or [body] for a screen that lays itself out. [onRefresh] adds pull to refresh.
class HmScreen extends StatelessWidget {
  const HmScreen({
    super.key,
    this.title,
    this.children,
    this.body,
    this.onRefresh,
    this.actions,
    this.leading,
    this.floatingActionButton,
    this.bottomBar,
    this.appBarBottom,
    this.showAppBar = true,
    this.padding,
    this.scrollController,
  }) : assert(
         (children == null) != (body == null),
         'Give HmScreen either children or body.',
       );

  /// The app bar title. Null shows an app bar with only the back button.
  final String? title;

  /// Sections of a scrolling screen. Wrapped in a padded, centred ListView.
  final List<Widget>? children;

  /// A screen that lays itself out (lists with builders, forms, tabs). Centred and width-limited,
  /// but not padded: use [HmScreenBody] or [kHmScreenPadding] inside it.
  final Widget? body;
  final Future<void> Function()? onRefresh;
  final List<Widget>? actions;
  final Widget? leading;
  final Widget? floatingActionButton;

  /// A pinned bar under the content, e.g. one primary action. It sits above the safe area.
  final Widget? bottomBar;
  final PreferredSizeWidget? appBarBottom;
  final bool showAppBar;

  /// Overrides the list padding for [children].
  final EdgeInsetsGeometry? padding;
  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    Widget content =
        body ??
        HmScreenBody(
          controller: scrollController,
          padding: padding,
          children: children!,
        );
    if (body != null) {
      content = HmContentColumn(child: content);
    }
    if (onRefresh != null) {
      content = RefreshIndicator(
        color: p.primary,
        onRefresh: onRefresh!,
        child: content,
      );
    }
    return Scaffold(
      backgroundColor: p.background,
      appBar: showAppBar
          ? AppBar(
              backgroundColor: p.background,
              surfaceTintColor: Colors.transparent,
              scrolledUnderElevation: 0,
              elevation: 0,
              centerTitle: false,
              leading: leading,
              title: title == null
                  ? null
                  : Text(
                      title!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: p.text,
                      ),
                    ),
              actions: actions,
              bottom: appBarBottom,
            )
          : null,
      floatingActionButton: floatingActionButton,
      body: SafeArea(top: !showAppBar, child: content),
      bottomNavigationBar: bottomBar == null
          ? null
          : SafeArea(
              child: Align(
                heightFactor: 1,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: kHmScreenMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      kHmScreenPadding,
                      HmSpace.sm,
                      kHmScreenPadding,
                      HmSpace.md,
                    ),
                    child: bottomBar,
                  ),
                ),
              ),
            ),
    );
  }
}

/// The scrolling column of [HmScreen], for screens that live inside another scaffold (tabs).
/// Always scrollable, so pull to refresh works even when the content is short.
class HmScreenBody extends StatelessWidget {
  const HmScreenBody({
    super.key,
    required this.children,
    this.padding,
    this.controller,
  });

  final List<Widget> children;
  final EdgeInsetsGeometry? padding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return HmContentColumn(
      child: ListView(
        controller: controller,
        physics: const AlwaysScrollableScrollPhysics(),
        padding:
            padding ??
            const EdgeInsets.fromLTRB(
              kHmScreenPadding,
              HmSpace.sm,
              kHmScreenPadding,
              HmSpace.xxxl,
            ),
        children: children,
      ),
    );
  }
}

/// Centres [child] in a column at most [kHmScreenMaxWidth] wide and gives it the full height, with
/// tight constraints so a screen body lays out exactly as it would full width on a phone.
class HmContentColumn extends StatelessWidget {
  const HmContentColumn({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth.isFinite && box.maxWidth > kHmScreenMaxWidth
          ? kHmScreenMaxWidth
          : box.maxWidth;
      if (w == box.maxWidth) return child;
      return Align(
        alignment: Alignment.topCenter,
        child: SizedBox(
          width: w,
          height: box.maxHeight.isFinite ? box.maxHeight : null,
          child: child,
        ),
      );
    },
  );
}

/// The one hero tile of a screen: Mey in a [mood], a title, a short line and at most one action.
/// Inside the Exam Hall ([HmPlain]) it renders flat with no mascot.
class HmHero extends StatelessWidget {
  const HmHero({
    super.key,
    required this.title,
    this.mood = HmMood.wave,
    this.eyebrow,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.actionKey,
    this.actionIcon,
    this.footer,
    this.color,
  });

  final String title;
  final HmMood mood;
  final String? eyebrow;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Key? actionKey;
  final IconData? actionIcon;
  final Widget? footer;
  final Color? color;

  @override
  Widget build(BuildContext context) => HmBentoHero(
    title: title,
    eyebrow: eyebrow,
    message: subtitle,
    pic: mood.pic,
    picSize: 112,
    actionLabel: actionLabel,
    onAction: onAction,
    actionKey: actionKey,
    actionIcon: actionIcon,
    footer: footer,
    color: color,
  );
}

/// A section header: a title (a heading for screen readers), an optional short line under it and
/// an optional trailing action such as "See all". Put [child] under it, or use it alone.
class HmSection extends StatelessWidget {
  const HmSection({
    super.key,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.trailing,
    this.child,
  });

  final String title;
  final String? subtitle;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Widget? trailing;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final text = Theme.of(context).textTheme;
    final header = Padding(
      padding: const EdgeInsets.only(top: HmSpace.xl, bottom: HmSpace.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: HmSpace.xxs),
                  Text(
                    subtitle!,
                    style: text.bodyMedium?.copyWith(color: p.textMuted),
                  ),
                ],
              ],
            ),
          ),
          ?trailing,
          if (trailing == null && actionLabel != null && onAction != null)
            HmGhostButton(label: actionLabel!, onPressed: onAction),
        ],
      ),
    );
    if (child == null) return header;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, child!],
    );
  }
}

/// Mey and a message, centred: the shared body of the empty, error and loading states.
class HmMoodMessage extends StatelessWidget {
  const HmMoodMessage({
    super.key,
    required this.mood,
    this.title,
    this.message,
    this.actionLabel,
    this.onAction,
    this.liveRegion = false,
    this.meySize = 132,
    this.primaryAction = false,
  });

  final HmMood mood;
  final String? title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool liveRegion;
  final double meySize;

  /// True draws the action as the screen's primary button (empty states that start something).
  final bool primaryAction;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final p = context.hm;
    final plain = HmPlain.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(HmSpace.xl),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!plain) HmMey(mood.pic, size: meySize),
              const SizedBox(height: HmSpace.lg),
              if (title != null)
                Semantics(
                  header: true,
                  child: Text(
                    title!,
                    style: text.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              if (message != null) ...[
                const SizedBox(height: HmSpace.sm),
                Semantics(
                  liveRegion: liveRegion,
                  child: Text(
                    message!,
                    textAlign: TextAlign.center,
                    style: text.bodyLarge?.copyWith(color: p.textMuted),
                  ),
                ),
              ],
              if (onAction != null && actionLabel != null) ...[
                const SizedBox(height: HmSpace.xl),
                if (primaryAction)
                  HmPrimaryButton(
                    label: actionLabel!,
                    onPressed: onAction,
                    expand: false,
                  )
                else
                  HmSecondaryButton(
                    label: actionLabel!,
                    onPressed: onAction,
                    expand: false,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// A loading state that stays a quiet spinner for 2 seconds, then shows Mey thinking with a
/// short line, as the plan's mascot table says. Screen readers hear [label] at once.
class HmMoodLoading extends StatefulWidget {
  const HmMoodLoading({
    super.key,
    this.label = 'Loading',
    this.slowMessage = 'Still working on it. Thanks for waiting.',
    this.slowAfter = const Duration(seconds: 2),
  });

  final String label;
  final String slowMessage;
  final Duration slowAfter;

  @override
  State<HmMoodLoading> createState() => _HmMoodLoadingState();
}

class _HmMoodLoadingState extends State<HmMoodLoading> {
  Timer? _timer;
  bool _slow = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer(widget.slowAfter, () {
      if (mounted) setState(() => _slow = true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.hm;
    final spinner = CircularProgressIndicator(
      color: p.primary,
      strokeWidth: 4,
      strokeCap: StrokeCap.round,
    );
    return Semantics(
      label: widget.label,
      liveRegion: true,
      child: ExcludeSemantics(
        child: _slow && !HmPlain.of(context)
            ? HmMoodMessage(
                key: const Key('hm-loading-slow'),
                mood: HmMood.think,
                meySize: 104,
                message: widget.slowMessage,
              )
            : Center(child: spinner),
      ),
    );
  }
}
