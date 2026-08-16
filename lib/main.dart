import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'screens/feed_screen.dart';
import 'screens/login_screen.dart';
import 'services/api_client.dart';
import 'theme/app_colors.dart';
import 'theme/app_theme.dart';
import 'widgets/app_loader.dart';
import 'widgets/mobile_shell.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MohallaHelpApp());
}

class MohallaHelpApp extends StatelessWidget {
  const MohallaHelpApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ApiClient();

    return MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (_) => AuthProvider(api)..bootstrap()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          // After logout, clear any pushed screens (Join Mohalla, etc.)
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!auth.loading && !auth.isLoggedIn) {
              appNavigatorKey.currentState?.popUntil((route) => route.isFirst);
            }
          });

          return MaterialApp(
            navigatorKey: appNavigatorKey,
            title: 'Mohalla Help',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            builder: (context, child) {
              return MobileShell(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    child ?? const SizedBox.shrink(),
                    if (auth.busy)
                      AppLoaderOverlay(message: auth.busyMessage ?? 'Please wait…'),
                  ],
                ),
              );
            },
            home: const RootGate(),
          );
        },
      ),
    );
  }
}

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.loading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }
    return auth.isLoggedIn ? const FeedScreen() : const LoginScreen();
  }
}
