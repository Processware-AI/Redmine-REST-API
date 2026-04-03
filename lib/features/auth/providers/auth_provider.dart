import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../core/api/redmine_api_service.dart';
import '../../../core/api/redmine_client.dart';
import '../../../core/models/user.dart';

const _keyBaseUrl = 'redmine_base_url';
const _keyApiKey = 'redmine_api_key';

final secureStorageProvider = Provider((_) => const FlutterSecureStorage());

final authStateProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier(ref);
});

final authControllerProvider = Provider<AuthController>((ref) {
  return AuthController(ref);
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  final Ref ref;

  AuthNotifier(this.ref) : super(const AsyncValue.data(null)) {
    _tryAutoLogin();
  }

  Future<void> _tryAutoLogin() async {
    final storage = ref.read(secureStorageProvider);
    final baseUrl = await storage.read(key: _keyBaseUrl);
    final apiKey = await storage.read(key: _keyApiKey);

    if (baseUrl != null && apiKey != null) {
      ref.read(redmineConfigProvider.notifier).state =
          RedmineConfig(baseUrl: baseUrl, apiKey: apiKey);
      try {
        final data = await ref.read(redmineApiServiceProvider).getCurrentUser();
        state = AsyncValue.data(User.fromJson(data['user']));
      } catch (_) {
        ref.read(redmineConfigProvider.notifier).state = null;
        state = const AsyncValue.data(null);
      }
    }
  }

  void setUser(User? user) {
    state = AsyncValue.data(user);
  }

  void setLoading() {
    state = const AsyncValue.loading();
  }

  void setError(Object error, StackTrace stackTrace) {
    state = AsyncValue.error(error, stackTrace);
  }
}

class AuthController {
  final Ref ref;

  AuthController(this.ref);

  Future<void> login(String baseUrl, String apiKey) async {
    final notifier = ref.read(authStateProvider.notifier);
    notifier.setLoading();

    // Normalize base URL
    String normalizedUrl = baseUrl.trim();
    if (normalizedUrl.endsWith('/')) {
      normalizedUrl = normalizedUrl.substring(0, normalizedUrl.length - 1);
    }

    ref.read(redmineConfigProvider.notifier).state =
        RedmineConfig(baseUrl: normalizedUrl, apiKey: apiKey.trim());

    try {
      final data = await ref.read(redmineApiServiceProvider).getCurrentUser();
      final user = User.fromJson(data['user']);

      final storage = ref.read(secureStorageProvider);
      await storage.write(key: _keyBaseUrl, value: normalizedUrl);
      await storage.write(key: _keyApiKey, value: apiKey.trim());

      notifier.setUser(user);
    } catch (e, st) {
      ref.read(redmineConfigProvider.notifier).state = null;
      notifier.setError(e, st);
    }
  }

  Future<void> logout() async {
    final storage = ref.read(secureStorageProvider);
    await storage.delete(key: _keyBaseUrl);
    await storage.delete(key: _keyApiKey);
    ref.read(redmineConfigProvider.notifier).state = null;
    ref.read(authStateProvider.notifier).setUser(null);
  }
}
