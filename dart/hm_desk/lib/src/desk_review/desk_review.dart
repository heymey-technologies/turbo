/// Feature: desk_review - Review Desk: high-volume content review, Correction Log
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/review_screens.dart';
export 'presentation/paper_questions_screen.dart';
export 'presentation/paper_review_panel.dart';
