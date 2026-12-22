/// Feature: desk_ops - Ops Desk: exam data, alerts, events, odds publishing
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/exam_changes_screen.dart';
export 'presentation/sticker_codes_screen.dart';
export 'presentation/expo_bank_screen.dart';
export 'presentation/stall_screen.dart';
export 'presentation/challenges_screen.dart';
export 'presentation/ops_screens.dart';
export 'presentation/papers_desk_screen.dart';
export 'presentation/paper_coverage_screen.dart';
export 'presentation/paper_sources_screen.dart';
export 'presentation/content_coverage_screen.dart';
export 'presentation/mocks_screen.dart';
export 'presentation/automation_log_screen.dart';
export 'presentation/app_updates_card.dart';
export 'presentation/settings_card.dart';
export 'presentation/focus_apps_screen.dart';
export 'presentation/sparks_skins_screen.dart';
