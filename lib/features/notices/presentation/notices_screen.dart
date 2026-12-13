import 'package:flutter/material.dart';
import 'package:notice_101/features/notices/presentation/notices_landscape_view.dart';
import 'package:notice_101/features/notices/presentation/notices_portrait_view.dart';
import 'package:notice_101/shared/widgets/screen.dart';

class NoticesScreen extends Screen {
  const NoticesScreen({super.key});

  @override
  Widget buildMobilePortraitView(BuildContext context) =>
      const NoticesPortraitView();

  @override
  Widget buildMobileLandscapeView(BuildContext context) =>
      const NoticesLandscapeView();
}
