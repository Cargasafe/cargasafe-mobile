import 'package:flutter_test/flutter_test.dart';
import 'package:cargasafe/iam/application/auth_bloc.dart';
import 'package:cargasafe/iam/application/auth_event.dart';
import 'package:cargasafe/iam/application/auth_state.dart';
import 'package:cargasafe/iam/infrastructure/repositories/auth_repository.dart';
import 'package:cargasafe/iam/infrastructure/auth_storage.dart';
import 'package:cargasafe/iam/domain/models/user.dart';
import 'package:cargasafe/iam/domain/models/session.dart';

class _FakeRepo extends AuthRepository {
  final bool shouldFail;
  _FakeRepo({this.shouldFail = false});

  @override
  Future<Map<String, dynamic>> login(String email, String password) async {
    if (shouldFail) throw Exception('invalid');
    final user = User(id: 'u1', email: email, firstName: 'Test', lastName: 'User');
    final session = Session(accessToken: 'atoken', refreshToken: 'rtoken');
    return {'user': user, 'session': session};
  }
}

class _FakeStorage extends AuthStorage {
  Map<String, dynamic>? _session;
  @override
  Future<void> saveSession(user, session) async {
    _session = {
      'user': user == null
          ? null
          : {
              'id': user.id,
              'email': user.email,
              'firstName': user.firstName,
              'lastName': user.lastName,
              'roles': user.roles
            },
      'accessToken': session?.accessToken,
      'refreshToken': session?.refreshToken,
      'expiresAt': session?.expiresAt,
    };
  }

  @override
  Future<Map<String, dynamic>?> getSession() async {
    return _session;
  }

  @override
  Future<void> clear() async => _session = null;
}

void main() {
  test('AuthBloc: successful login transitions to authenticated', () async {
    final repo = _FakeRepo();
    final storage = _FakeStorage();
    final bloc = AuthBloc(repository: repo, storage: storage);

    bloc.add(LoginRequested(email: 'a@b.com', password: 'secret'));

    await expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([AuthStatus.loading, AuthStatus.authenticated]),
    );

    expect(bloc.state.user?.email, 'a@b.com');
  });

  test('AuthBloc: failed login moves to failure', () async {
    final repo = _FakeRepo(shouldFail: true);
    final storage = _FakeStorage();
    final bloc = AuthBloc(repository: repo, storage: storage);

    bloc.add(LoginRequested(email: 'a@b.com', password: 'bad'));

    await expectLater(
      bloc.stream.map((s) => s.status),
      emitsInOrder([AuthStatus.loading, AuthStatus.failure]),
    );
  });
}
