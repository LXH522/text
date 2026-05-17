import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../services/socket_service.dart';

final authProvider = StateNotifierProvider<AuthNotifier, AsyncValue<User?>>((ref) {
  return AuthNotifier();
});

class AuthNotifier extends StateNotifier<AsyncValue<User?>> {
  AuthNotifier() : super(const AsyncValue.loading()) {
    checkAuth();
  }

  Future<void> checkAuth() async {
    try {
      final token = await ApiService.getToken();
      if (token != null) {
        final response = await ApiService.get('/auth/verify', withAuth: true);
        if (response['valid'] == true) {
          state = AsyncValue.data(User.fromJson(response['user']));
          SocketService.connect();
        } else {
          state = const AsyncValue.data(null);
        }
      } else {
        state = const AsyncValue.data(null);
      }
    } catch (e) {
      state = const AsyncValue.data(null);
    }
  }

  Future<void> login(String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiService.post('/auth/login', {
        'email': email,
        'password': password,
      }, withAuth: false);

      await ApiService.setToken(response['token']);
      final user = User.fromJson(response['user']);
      state = AsyncValue.data(user);
      SocketService.connect();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> register(String username, String email, String password) async {
    state = const AsyncValue.loading();
    try {
      final response = await ApiService.post('/auth/register', {
        'username': username,
        'email': email,
        'password': password,
      }, withAuth: false);

      await ApiService.setToken(response['token']);
      final user = User.fromJson(response['user']);
      state = AsyncValue.data(user);
      SocketService.connect();
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> logout() async {
    await ApiService.removeToken();
    SocketService.disconnect();
    state = const AsyncValue.data(null);
  }

  Future<void> updateProfile(User updatedUser) async {
    try {
      await ApiService.put('/users/profile', updatedUser.toJson());
      state = AsyncValue.data(updatedUser);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> updateInterests(List<String> interests) async {
    try {
      await ApiService.put('/users/interests', {'interests': interests});
      final currentUser = state.value;
      if (currentUser != null) {
        state = AsyncValue.data(currentUser.copyWith(interests: interests));
      }
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }
}
