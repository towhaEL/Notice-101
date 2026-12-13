import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/core/debug/fail_switch.dart';

void main() {
  test('takeLoad fails exactly once', () {
    final sw = FailSwitch()..failNextLoad = true;
    expect(sw.takeLoad(), isTrue);
    expect(sw.takeLoad(), isFalse);
  });

  test('takeSave fails exactly once', () {
    final sw = FailSwitch()..failNextSave = true;
    expect(sw.takeSave(), isTrue);
    expect(sw.takeSave(), isFalse);
  });

  test('flags are independent', () {
    final sw = FailSwitch()..failNextSave = true;
    expect(sw.takeLoad(), isFalse);
    expect(sw.takeSave(), isTrue);
  });
}
