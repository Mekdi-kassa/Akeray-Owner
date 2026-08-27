import 'package:flutter_test/flutter_test.dart';
import 'package:akeray_owners/core/utils/phone_formatter.dart';
import 'package:akeray_owners/core/utils/currency_formatter.dart';
import 'package:akeray_owners/features/auth/service/models/auth_model.dart';

void main() {
  group('Akeray Core Utilities & Models Tests', () {
    test('PhoneFormatter formats Ethiopian numbers correctly', () {
      expect(PhoneFormatter.format('0946751152'), '+251946751152');
      expect(PhoneFormatter.format('946751152'), '+251946751152');
      expect(PhoneFormatter.format('+251946751152'), '+251946751152');
      expect(PhoneFormatter.isValidEthiopianPhone('+251946751152'), true);
    });

    test('CurrencyFormatter formats ETB amounts correctly', () {
      expect(CurrencyFormatter.format(25000), '25,000.00 ETB');
      expect(CurrencyFormatter.format(0), '0.00 ETB');
      expect(CurrencyFormatter.format(null), '0.00 ETB');
    });

    test('UserProfile and AuthResponse parse JSON properly', () {
      final authJson = {
        'accessToken': 'test_token_123',
        'refreshToken': 'test_refresh_456',
      };
      final authResponse = AuthResponse.fromJson(authJson);
      expect(authResponse.accessToken, 'test_token_123');
      expect(authResponse.refreshToken, 'test_refresh_456');

      final userJson = {
        'id': 'user_1',
        'name': 'Mekdelawit Kassa',
        'email': 'mekdelawit@example.com',
        'phoneNumber': '+251946751152',
        'type': 'owner',
        'role': {'id': 'r1', 'key': 'owner', 'name': 'Owner'},
        'permissions': ['manage-properties', 'view-properties'],
      };
      final user = UserProfile.fromJson(userJson);
      expect(user.name, 'Mekdelawit Kassa');
      expect(user.role.key, 'owner');
      expect(user.permissions.length, 2);
    });
  });
}
