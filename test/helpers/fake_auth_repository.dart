import 'dart:async';

import 'package:wallet_unsaac_sesion04/data/auth_repository.dart';
import 'package:wallet_unsaac_sesion04/domain/auth_user.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({AuthUser? user, Stream<AuthUser?>? stream})
      : _current = user,
        _externalStream = stream;

  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();
  final Stream<AuthUser?>? _externalStream;
  AuthUser? _current;

  @override
  Stream<AuthUser?> get authStateChanges async* {
    if (_externalStream != null) {
      yield* _externalStream;
    } else {
      yield _current;
    }
    yield* _controller.stream;
  }

  @override
  Future<AuthUser> login(String email, String password) async {
    _current = AuthUser(
      uid: 'uid-001',
      email: email,
      displayName: 'Estudiante UNSAAC',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<AuthUser> register(String email, String password) async {
    _current = AuthUser(
      uid: 'uid-001',
      email: email,
      displayName: 'Estudiante UNSAAC',
    );
    _controller.add(_current);
    return _current!;
  }

  @override
  Future<void> logout() async {
    _current = null;
    _controller.add(null);
  }

  @override
  Future<void> resetPassword(String email) async {}
}
