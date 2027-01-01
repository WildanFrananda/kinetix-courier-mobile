import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/core/formatting/money_formatter.dart';
import 'package:kinetix_courier/dto/wallet/driver_wallet_response.dart';
import 'package:kinetix_courier/models/common/ledger_minor_converter.dart';
import 'package:kinetix_courier/models/wallet/driver_wallet.dart';

void main() {
  group('LedgerMinorConverter', () {
    const LedgerMinorConverter converter = LedgerMinorConverter();

    test('parses ints, doubles, and decimal strings without float drift', () {
      expect(converter.fromJson(0), 0);
      expect(converter.fromJson(150000), 15000000);
      expect(converter.fromJson(150000.00), 15000000);
      expect(converter.fromJson(1250.75), 125075);
      expect(converter.fromJson('150000.00'), 15000000);
      expect(converter.fromJson('1250.5'), 125050);
      expect(converter.fromJson('-50.25'), -5025);
    });

    test('rejects invalid or non-finite values', () {
      expect(() => converter.fromJson(null), throwsFormatException);
      expect(() => converter.fromJson(''), throwsFormatException);
      expect(() => converter.fromJson('abc'), throwsFormatException);
      expect(() => converter.fromJson(double.nan), throwsFormatException);
    });
  });

  test(
    'DriverWalletResponse decodes wire JSON into DriverWallet domain model',
    () {
      final DriverWalletResponse dto =
          DriverWalletResponse.fromJson(const <String, dynamic>{
            'id': 42,
            'ownerPrincipalId': '11111111-1111-4111-8111-111111111111',
            'ownerType': 'DRIVER',
            'exists': true,
            'availableBalance': 245000.00,
            'heldOrPendingBalance': '30000.50',
            'currency': 'IDR',
          });

      final DriverWallet wallet = dto.toDomain();
      expect(wallet.id, 42);
      expect(
        wallet.ownerPrincipalId.value,
        '11111111-1111-4111-8111-111111111111',
      );
      expect(wallet.exists, isTrue);
      expect(wallet.availableMinor, 24500000);
      expect(wallet.pendingMinor, 3000050);
      expect(wallet.currency, 'IDR');
    },
  );

  test(
    'MoneyFormatter.formatMinorOrZero formats zero, IDR, and non-IDR balances',
    () {
      expect(MoneyFormatter.formatMinorOrZero(0, currency: 'IDR'), 'Rp 0');
      expect(
        MoneyFormatter.formatMinorOrZero(24500000, currency: 'IDR'),
        'Rp 245,000',
      );
      expect(
        MoneyFormatter.formatMinorOrZero(3000050, currency: 'IDR'),
        'Rp 30,000.50',
      );
      expect(
        MoneyFormatter.formatMinorOrZero(12500, currency: 'USD'),
        'USD 125.00',
      );
      expect(
        MoneyFormatter.formatMinorOrZero(-5025, currency: 'IDR'),
        '-Rp 50.25',
      );
    },
  );
}
