import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/auth/vault_pin_screen.dart';
import 'screens/home/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: FamilyVaultApp()));
}

class FamilyVaultApp extends ConsumerStatefulWidget {
  const FamilyVaultApp({super.key});

  @override
  ConsumerState<FamilyVaultApp> createState() => _FamilyVaultAppState();
}

class _FamilyVaultAppState extends ConsumerState<FamilyVaultApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // Re-lock secondary password whenever app goes to background
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      ref.read(isVaultUnlockedProvider.notifier).state = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isPrimaryLoggedIn = ref.watch(isPrimaryLoggedInProvider);
    final isVaultUnlocked = ref.watch(isVaultUnlockedProvider);

    Widget currentScreen;
    if (!isPrimaryLoggedIn) {
      currentScreen = const LoginScreen();
    } else if (!isVaultUnlocked) {
      currentScreen = const VaultPinScreen();
    } else {
      currentScreen = const HomeScreen();
    }

    return MaterialApp(
      title: 'Family Vault',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: currentScreen,
    );
  }
}
