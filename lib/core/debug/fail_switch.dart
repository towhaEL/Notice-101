import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'fail_switch.g.dart';

/// Debug switch that makes the next mock load or save fail exactly once, so
/// the error state and the rollback can be shown on demand (no random errors).
class FailSwitch {
  bool failNextLoad = false;
  bool failNextSave = false;

  /// Returns whether this load should fail, and resets the flag.
  bool takeLoad() {
    final fail = failNextLoad;
    failNextLoad = false;
    return fail;
  }

  /// Returns whether this save should fail, and resets the flag.
  bool takeSave() {
    final fail = failNextSave;
    failNextSave = false;
    return fail;
  }
}

@Riverpod(keepAlive: true)
FailSwitch failSwitch(Ref ref) => FailSwitch();
