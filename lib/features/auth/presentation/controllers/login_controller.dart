import 'package:finance/core/services/secure_storage_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'login_controller.g.dart';

@riverpod
class LoginController extends _$LoginController {
  @override
  FutureOr<void> build() {
    // No initial state implementation needed
  }

  Future<void> login(String apiKey) async {
    if (apiKey.trim().isEmpty) {
      throw Exception('API Key cannot be empty');
    }

    state = const AsyncLoading();

    try {
      // Simulate validation or actually validate with Gemini Check if desired
      // For now, straight to storage
      await ref.read(secureStorageServiceProvider).saveApiKey(apiKey.trim());

      // Delay for UX smoothness
      await Future.delayed(const Duration(milliseconds: 800));

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}
