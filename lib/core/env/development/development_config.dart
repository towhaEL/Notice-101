import 'package:notice_101/core/env/app_environment.dart';
import 'package:notice_101/core/env/env.dart';

class DevelopmentConfig extends Env {
  @override
  String name = AppEnvironment.development;
  @override
  String baseUrl = 'https://api.example.com';
}
