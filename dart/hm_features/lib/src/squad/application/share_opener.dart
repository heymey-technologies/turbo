import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'chat_models.dart';

/// Returns true when it opened the object.
typedef ChatShareOpener = Future<bool> Function(BuildContext, ChatShare);

/// Opens a shared object (post, doubt, topic...) from a chat card. The app shell overrides this with the real
/// navigation; when it is not set the card tells the learner it cannot be opened from here.
final chatShareOpenerProvider = Provider<ChatShareOpener?>((ref) => null);
