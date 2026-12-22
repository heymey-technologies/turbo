/// Feature: staff_quick_actions - Mobile quick actions for creators/reviewers/partners/staff + emergency switch (needs 2FA)
///
/// Layers (blueprint §35), created as the feature is built:
///   presentation/  widgets + screens (no logic beyond layout)
///   application/   Riverpod controllers (state + intents)
///   domain/        feature models
///   data/          repositories over hm_api (online) + hm_data (offline)
library;

export 'presentation/staff_quick_actions_screen.dart';
