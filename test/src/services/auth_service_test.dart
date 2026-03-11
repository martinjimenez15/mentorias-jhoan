import 'package:flutter_test/flutter_test.dart';
import 'package:my_store/src/services/auth_service.dart';

void main() {
  late AuthService authService;

  setUp(() {
    authService = AuthService();
  });

  group('AuthService', () {
    // Nota: Estos tests llaman a la API real porque el servicio no tiene
    // inyección de dependencias. En un proyecto real, deberías inyectar
    // el cliente HTTP para poder mockearlo.

    test('should return true when login with valid credentials', () async {
      // Arrange - Credenciales válidas de prueba de la API de FakeStore
      const username = 'mor_2314';
      const password = '83r5^_';

      // Act
      final result = await authService.login(username, password);

      // Assert
      expect(result, true);
    }, skip: false); // Cambiar a true si no tienes conexión a Internet

    test('should return false when login with invalid credentials', () async {
      // Arrange
      const username = 'invalid_user';
      const password = 'invalid_pass';

      // Act
      final result = await authService.login(username, password);

      // Assert
      expect(result, false);
    }, skip: false); // Cambiar a true si no tienes conexión a Internet

    test('should handle empty credentials', () async {
      // Act
      final result = await authService.login('', '');

      // Assert
      expect(result, isA<bool>());
    }, skip: false);

    test('should return boolean value', () async {
      // Act
      final result = await authService.login('test', 'test');

      // Assert - El resultado siempre debe ser un bool
      expect(result, isA<bool>());
    }, skip: false);
  });
}
