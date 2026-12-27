import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import '../infrastructure/repositories/auth_repository.dart';
import '../infrastructure/auth_storage.dart';
import '../domain/models/user.dart';
import '../domain/models/session.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;
  final AuthStorage _storage;

  AuthBloc({AuthRepository? repository, AuthStorage? storage})
      : _repository = repository ?? AuthRepository(),
        _storage = storage ?? AuthStorage(),
        super(const AuthState()) {
    on<LoginRequested>(_onLogin);
    on<RegisterRequested>(_onRegister);
    on<SendRecoveryRequested>(_onSendRecovery);
    on<VerifyOtpRequested>(_onVerifyOtp);
    on<ResetPasswordRequested>(_onResetPassword);
    on<LogoutRequested>(_onLogout);

    // Hydrate saved session on startup (similar to web auto-login)
    _hydrateFromStorage();
  }

  Future<void> _hydrateFromStorage() async {
    final saved = await _storage.getSession();
    print('[AuthBloc] Hydrate: saved=$saved');
    if (saved != null) {
      try {
        final userMap = saved['user'] as Map<String, dynamic>?;
        print('[AuthBloc] Hydrate: userMap=$userMap');
        print('[AuthBloc] Hydrate: userMap roles=${userMap?['roles']}');
        
        final session = saved['accessToken'] != null
            ? Session(
          accessToken: saved['accessToken'] as String,
          refreshToken: saved['refreshToken'] as String?,
          expiresAt: saved['expiresAt'] as DateTime?,
        )
            : null;

        if (session != null && userMap != null) {
          final roles = (userMap['roles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
              [];
          print('[AuthBloc] Hydrate: Parsed roles=$roles');
          
          final user = User(
            id: userMap['id']?.toString() ?? '',
            email: userMap['email']?.toString() ?? '',
            firstName: userMap['firstName']?.toString(),
            lastName: userMap['lastName']?.toString(),
            roles: roles,
          );
          print('[AuthBloc] Hydrate: Created user with roles=${user.roles}');
          
          emit(
            state.copyWith(
              status: AuthStatus.authenticated,
              user: user,
              session: session,
            ),
          );
        }
      } catch (e) {
        print('[AuthBloc] Hydrate Error: $e');
      }
    }
  }

  Future<void> _onLogin(LoginRequested e, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final result = await _repository.login(e.email, e.password);
      final user = result['user'] as User?;
      final session = result['session'] as Session?;
      
      print('[AuthBloc] Login: user=$user');
      print('[AuthBloc] Login: user.roles=${user?.roles}');
      print('[AuthBloc] Login: session=$session');

      if (session != null) {
        // On mobile we persist the session the same way as the web frontend.
        await _storage.saveSession(user, session);
        print('[AuthBloc] Login: Session saved to storage');
        emit(
          state.copyWith(
            status: AuthStatus.authenticated,
            user: user,
            session: session,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'Invalid credentials',
          ),
        );
      }
    } catch (ex) {
      print('[AuthBloc] Login Error: $ex');
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: ex.toString(),
        ),
      );
    }
  }

  Future<void> _onRegister(
      RegisterRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final result = await _repository.register(e.payload);
      final user = result['user'] as User?;
      // Do not auto-authenticate on register: user must log in after sign up
      if (user != null) {
        // Signal success by going back to unauthenticated
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'Could not create account',
          ),
        );
      }
    } catch (ex) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: ex.toString(),
        ),
      );
    }
  }

  Future<void> _onSendRecovery(
      SendRecoveryRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final ok = await _repository.sendPasswordRecovery(e.email);
      if (ok) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'Could not send recovery',
          ),
        );
      }
    } catch (ex) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: ex.toString(),
        ),
      );
    }
  }

  Future<void> _onVerifyOtp(
      VerifyOtpRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final ok = await _repository.verifyOtp(e.email, e.code);
      if (ok) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'Invalid code',
          ),
        );
      }
    } catch (ex) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: ex.toString(),
        ),
      );
    }
  }

  Future<void> _onResetPassword(
      ResetPasswordRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final ok =
      await _repository.resetPassword(e.email, e.newPassword, e.otpOrToken);
      if (ok) {
        emit(
          state.copyWith(
            status: AuthStatus.unauthenticated,
            errorMessage: null,
          ),
        );
      } else {
        emit(
          state.copyWith(
            status: AuthStatus.failure,
            errorMessage: 'Unable to reset password',
          ),
        );
      }
    } catch (ex) {
      emit(
        state.copyWith(
          status: AuthStatus.failure,
          errorMessage: ex.toString(),
        ),
      );
    }
  }

  Future<void> _onLogout(
      LogoutRequested e,
      Emitter<AuthState> emit,
      ) async {
    emit(state.copyWith(status: AuthStatus.loading));
    try {
      final token = state.session?.accessToken;
      if (token != null) {
        // Best effort logout call. If it fails we still clear local state,
        // same as the web frontend.
        await _repository.logout(token);
      }
    } catch (_) {
      // Ignore backend logout errors to keep client in a consistent state
    } finally {
      await _storage.clear();
      emit(
        state.copyWith(
          status: AuthStatus.unauthenticated,
          user: null,
          session: null,
          errorMessage: null,
        ),
      );
    }
  }
}
