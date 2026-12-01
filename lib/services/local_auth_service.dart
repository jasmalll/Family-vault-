import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../core/constants/app_constants.dart';

class LocalAuthService {
  final FlutterSecureStorage _storage;

  LocalAuthService(this._storage);

  Future<bool> hasRegisteredAccount() async {
    final email = await _storage.read(key: AppConstants.keyUserEmail);
    final pass = await _storage.read(key: AppConstants.keyAccountPassword);
    return email != null && pass != null;
  }

  Future<String?> getRegisteredEmail() async {
    return await _storage.read(key: AppConstants.keyUserEmail);
  }

  Future<void> registerAccount(String email, String password) async {
    await _storage.write(
        key: AppConstants.keyUserEmail, value: email.trim().toLowerCase());
    await _storage.write(
        key: AppConstants.keyAccountPassword, value: password.trim());
  }

  Future<bool> verifyPrimaryLogin(String email, String password) async {
    final savedEmail = await _storage.read(key: AppConstants.keyUserEmail);
    final savedPass = await _storage.read(key: AppConstants.keyAccountPassword);
    return savedEmail == email.trim().toLowerCase() &&
        savedPass == password.trim();
  }

  Future<bool> hasSecondaryPin() async {
    final pin = await _storage.read(key: AppConstants.keySecondaryPin);
    return pin != null && pin.isNotEmpty;
  }

  Future<void> setSecondaryPin(String pin) async {
    await _storage.write(key: AppConstants.keySecondaryPin, value: pin.trim());
  }

  Future<bool> verifySecondaryPin(String pin) async {
    final savedPin = await _storage.read(key: AppConstants.keySecondaryPin);
    return savedPin == pin.trim();
  }
}
