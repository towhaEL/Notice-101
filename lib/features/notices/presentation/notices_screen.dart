import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:notice_101/shared/widgets/screen.dart';

class NoticesScreen extends Screen {
  const NoticesScreen({super.key});

  @override
  Widget buildMobilePortraitView(BuildContext context) =>
      Scaffold(appBar: AppBar(title: Text('notices.title'.tr())));
}
