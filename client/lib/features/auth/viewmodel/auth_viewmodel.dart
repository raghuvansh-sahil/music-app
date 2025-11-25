import 'package:client/core/providers/current_user_notifier.dart';
import 'package:client/core/model/user_model.dart';
import 'package:client/features/auth/repositories/auth_local_repository.dart';
import 'package:client/features/auth/repositories/auth_remote_repository.dart';
import 'package:fpdart/fpdart.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_viewmodel.g.dart';

@riverpod
class AuthViewModel extends _$AuthViewModel {
  late AuthRemoteRepository _authRemoteRepository;
  late AuthLocalRepository _authLocalRepository;
  late CurrentUserNotifier _currentUserNotifier;

  @override
  AsyncValue<UserModel>? build() {
    _authRemoteRepository = ref.watch(authRemoteRepositoryProvider);
    _authLocalRepository = ref.watch(authLocalRepositoryProvider);
    _currentUserNotifier = ref.watch(currentUserNotifierProvider.notifier);
    return null;
  }

  Future<void> initSharedPreferences() async {
    await _authLocalRepository.init();
  }

  Future<void> signUpUser({
    required String name,
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    final response = await _authRemoteRepository.signUp(
      name: name,
      email: email,
      password: password,
    );

    final value = switch (response) {
      Left(value: final left) => state = AsyncValue.error(
        left.message,
        StackTrace.current,
      ),
      Right(value: final right) => state = AsyncValue.data(right),
    };

    print(value);
  }

  Future<void> signInUser({
    required String email,
    required String password,
  }) async {
    state = const AsyncValue.loading();

    final response = await _authRemoteRepository.signIn(
      email: email,
      password: password,
    );

    final value = switch (response) {
      Left(value: final left) => state = AsyncValue.error(
        left.message,
        StackTrace.current,
      ),
      Right(value: final right) => state = _loginSuccess(right),
    };

    print(value);
  }

  AsyncValue<UserModel>? _loginSuccess(UserModel user) {
    _authLocalRepository.setToken(user.token);
    _currentUserNotifier.addUser(user);
    return state = AsyncValue.data(user);
  }

  Future<UserModel?> getData() async {
    state = const AsyncValue.loading();
    final token = _authLocalRepository.getToken();

    if (token != null) {
      final res = await _authRemoteRepository.getCurrentUserData(token: token);
      final val = switch (res) {
        Left(value: final left) => state = AsyncValue.error(
          left.message,
          StackTrace.current,
        ),
        Right(value: final right) => _getDataSuccess(right),
      };

      return val.value;
    }

    return null;
  }

  AsyncValue<UserModel> _getDataSuccess(UserModel user) {
    _currentUserNotifier.addUser(user);
    return state = AsyncValue.data(user);
  }
}
