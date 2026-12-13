import 'package:flutter/material.dart';
import 'package:notice_101/features/notices/presentation/components/notices_app_bar.dart';
import 'package:notice_101/features/notices/presentation/components/notices_list.dart';

class NoticesPortraitView extends StatelessWidget {
  const NoticesPortraitView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(appBar: NoticesAppBar(), body: NoticesList());
  }
}
