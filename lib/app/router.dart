import 'package:go_router/go_router.dart';
import 'package:notice_101/features/notices/presentation/notices_screen.dart';

// Single screen by design: a notice opens in place, there is no detail route.
final appRouter = GoRouter(
  routes: [GoRoute(path: '/', builder: (_, _) => const NoticesScreen())],
);
