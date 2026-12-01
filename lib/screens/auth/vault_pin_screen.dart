import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/auth_provider.dart';

class VaultPinScreen extends ConsumerStatefulWidget {
  const VaultPinScreen({super.key});

  @override
  ConsumerState<VaultPinScreen> createState() => _VaultPinScreenState();
}

class _VaultPinScreenState extends ConsumerState<VaultPinScreen> {
  final _pinController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _hasPin = false;
  bool _isLoading = true;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _checkPin();
  }

  Future<void> _checkPin() async {
    final exists = await ref.read(localAuthServiceProvider).hasSecondaryPin();
    if (mounted) {
      setState(() {
        _hasPin = exists;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSubmit() async {
    final entered = _pinController.text.trim();
    if (entered.length < 4) {
      _showSnack('Secondary password must be at least 4 characters.');
      return;
    }

    final authService = ref.read(localAuthServiceProvider);

    if (!_hasPin) {
      if (entered != _confirmController.text.trim()) {
        _showSnack('Passwords do not match.');
        return;
      }
      await authService.setSecondaryPin(entered);
      ref.read(isVaultUnlockedProvider.notifier).state = true;
    } else {
      final isValid = await authService.verifySecondaryPin(entered);
      if (isValid) {
        ref.read(isVaultUnlockedProvider.notifier).state = true;
      } else {
        _pinController.clear();
        _showSnack('Wrong Secondary Vault Password!');
      }
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red.shade700),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        actions: [
          TextButton.icon(
            onPressed: () {
              ref.read(isPrimaryLoggedInProvider.notifier).state = false;
            },
            icon: const Icon(Icons.arrow_back, size: 18),
            label: const Text('Back to Login'),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: colors.primaryContainer,
                    child: Icon(Icons.vpn_key_rounded,
                        size: 36, color: colors.primary),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    _hasPin
                        ? 'Enter Secondary Password'
                        : 'Create Secondary Password',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _hasPin
                        ? 'Step 2: Enter your Vault Security Password to enter Home.'
                        : 'Set an extra security password required before opening Home.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                  const SizedBox(height: 28),
                  TextField(
                    controller: _pinController,
                    obscureText: _obscure,
                    autofocus: true,
                    onSubmitted: (_) => _handleSubmit(),
                    decoration: InputDecoration(
                      labelText: 'Vault Security Password',
                      prefixIcon: const Icon(Icons.password),
                      suffixIcon: IconButton(
                        icon: Icon(
                            _obscure ? Icons.visibility_off : Icons.visibility),
                        onPressed: () => setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  if (!_hasPin) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _confirmController,
                      obscureText: _obscure,
                      onSubmitted: (_) => _handleSubmit(),
                      decoration: const InputDecoration(
                        labelText: 'Confirm Vault Password',
                        prefixIcon: Icon(Icons.check_circle_outline),
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _handleSubmit,
                    icon: const Icon(Icons.lock_open),
                    label: Text(_hasPin ? 'Unlock Home' : 'Save & Open Home'),
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
