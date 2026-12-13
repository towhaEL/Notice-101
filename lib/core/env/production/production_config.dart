import 'package:notice_101/core/env/app_environment.dart';
import 'package:notice_101/core/env/env.dart';

class ProductionConfig extends Env {
  @override
  String name = AppEnvironment.production;
  @override
  String baseUrl = 'https://api.example.com';
}
