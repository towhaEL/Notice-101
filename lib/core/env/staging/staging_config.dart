import 'package:notice_101/core/env/app_environment.dart';
import 'package:notice_101/core/env/env.dart';

class StagingConfig extends Env {
  @override
  String name = AppEnvironment.staging;
  @override
  String baseUrl = 'https://api.example.com';
}
