import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_101/shared/widgets/screen.dart';

class _ProbeScreen extends Screen {
  const _ProbeScreen({this.withTablet = true});

  final bool withTablet;

  @override
  Widget buildMobilePortraitView(BuildContext context) =>
      const Text('portrait', textDirection: TextDirection.ltr);

  @override
  Widget? buildMobileLandscapeView(BuildContext context) =>
      const Text('landscape', textDirection: TextDirection.ltr);

  @override
  Widget? buildTabletView(BuildContext context) => withTablet
      ? const Text('tablet', textDirection: TextDirection.ltr)
      : null;
}

void main() {
  const cases = <String, (Size, ScreenLayout)>{
    'phone portrait': (Size(393, 852), ScreenLayout.mobilePortrait),
    'phone landscape': (Size(852, 393), ScreenLayout.mobileLandscape),
    'big phone landscape': (Size(956, 440), ScreenLayout.mobileLandscape),
    'tablet portrait': (Size(810, 1080), ScreenLayout.tablet),
    'tablet landscape': (Size(1180, 820), ScreenLayout.tablet),
    'tablet half window': (Size(507, 1194), ScreenLayout.mobilePortrait),
  };
  cases.forEach((name, c) {
    test('$name is ${c.$2.name}', () => expect(Screen.layoutOf(c.$1), c.$2));
  });

  Future<void> pumpAt(WidgetTester tester, Size size, Widget child) =>
      tester.pumpWidget(
        MediaQuery(
          data: MediaQueryData(size: size),
          child: child,
        ),
      );

  testWidgets('tablet builds the tablet view', (tester) async {
    await pumpAt(tester, const Size(1180, 820), const _ProbeScreen());
    expect(find.text('tablet'), findsOneWidget);
  });

  testWidgets('tablet falls back to landscape', (tester) async {
    await pumpAt(
      tester,
      const Size(1180, 820),
      const _ProbeScreen(withTablet: false),
    );
    expect(find.text('landscape'), findsOneWidget);
  });
}
