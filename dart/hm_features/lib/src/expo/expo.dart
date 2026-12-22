/// Feature: Expo Challenge (BOLT-0111) - a timed quiz for stall visitors. The one-time sticker code
/// (CLAUDE.md §8) comes after a checklist: pass the challenge, then post about it (D-2026-11-30-10).
///
///   presentation/  challenge and sticker screens
///   application/   Riverpod controller
///   domain/        models and JSON parsing
///   data/          repository over HmApi
library;

export 'application/expo_controller.dart';
export 'data/expo_repository.dart';
export 'domain/expo_models.dart';
export 'presentation/expo_challenge_screen.dart';
export 'presentation/expo_checklist_screen.dart';
export 'presentation/expo_first_gate.dart';
export 'presentation/sticker_screen.dart';
