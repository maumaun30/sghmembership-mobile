import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/api/dio_client.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/providers/auth_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: SghApp()));
}

class SghApp extends ConsumerStatefulWidget {
  const SghApp({super.key});

  @override
  ConsumerState<SghApp> createState() => _SghAppState();
}

class _SghAppState extends ConsumerState<SghApp> {
  @override
  void initState() {
    super.initState();
    // Route to sign-in whenever any API call returns 401.
    DioClient.onUnauthorized = () {
      ref.read(authProvider.notifier).forceSignOut();
    };
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'SGH Membership',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
    );
  }
}
