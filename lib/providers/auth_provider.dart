import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../services/local_auth_service.dart';

final secureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

final localAuthServiceProvider = Provider<LocalAuthService>((ref) {
  return LocalAuthService(ref.read(secureStorageProvider));
});

// Step 1: Primary Email/Password login state
final isPrimaryLoggedInProvider = StateProvider<bool>((ref) => false);

// Step 2: Secondary Vault Password unlock state
final isVaultUnlockedProvider = StateProvider<bool>((ref) => false);
