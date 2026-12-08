import 'package:flutter_test/flutter_test.dart';
import 'package:vitalnexo/features/auth/data/auth_exception.dart';
import 'package:vitalnexo/features/auth/data/auth_repository_mock.dart';
import 'package:vitalnexo/features/auth/model/user_model.dart';

void main() {
  group('AuthRepositoryMock', () {
    test('devuelve un usuario admin con credenciales válidas', () async {
      final AuthRepositoryMock repository = AuthRepositoryMock();

      final result = await repository.login(
        email: 'admin@vitalnexo.com',
        password: '123456',
      );

      expect(result.user.role, 'admin');
      expect(result.user, isA<UserModel>());
      expect(result.token, isNotEmpty);
    });

    test('lanza AuthException con credenciales inválidas', () async {
      final AuthRepositoryMock repository = AuthRepositoryMock();

      await expectLater(
        repository.login(email: 'otro@correo.com', password: '000000'),
        throwsA(isA<AuthException>()),
      );
    });
  });
}
