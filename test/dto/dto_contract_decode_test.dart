import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:kinetix_courier/dto/dto.dart';
import 'package:kinetix_courier/models/models.dart';

void main() {
  group('Backend wire DTO contract decoding', () {
    test('decodes identity SessionResponse and AuthenticatedAccount', () {
      final Map<String, dynamic> wire =
          jsonDecode('''
            {
              "accessToken": "eyJhbGciOiJSUzI1NiJ9.payload.sig",
              "refreshToken": "rt-opaque-123",
              "expiresIn": 900,
              "tokenType": "Bearer",
              "user": {
                "id": 42,
                "email": "courier@kinetix.dev",
                "role": "driver",
                "principalId": "11111111-1111-4111-8111-111111111111"
              }
            }
          ''')
              as Map<String, dynamic>;

      final SessionResponse dto = SessionResponse.fromJson(wire);
      expect(dto.accessToken, startsWith('eyJ'));
      expect(dto.refreshToken, 'rt-opaque-123');
      expect(dto.expiresIn, 900);
      expect(dto.tokenType, 'Bearer');
      expect(dto.user.principalId, '11111111-1111-4111-8111-111111111111');
      expect(dto.user.role, 'driver');
    });

    test(
      'decodes CourierRegistrationResponse with and without optional vehicle fields',
      () {
        final Map<String, dynamic> fullWire =
            jsonDecode('''
            {
              "accessToken": "at-1",
              "refreshToken": "rt-1",
              "expiresIn": 900,
              "tokenType": "Bearer",
              "user": {
                "id": 7,
                "email": "driver@kinetix.dev",
                "role": "driver",
                "principalId": "22222222-2222-4222-8222-222222222222"
              },
              "vehiclePlate": "B 1234 XYZ",
              "capacityKg": 20
            }
          ''')
                as Map<String, dynamic>;

        final CourierRegistrationResponse full =
            CourierRegistrationResponse.fromJson(fullWire);
        expect(full.vehiclePlate, 'B 1234 XYZ');
        expect(full.capacityKg, 20);

        final Map<String, dynamic> minimalWire = <String, dynamic>{...fullWire}
          ..remove('vehiclePlate')
          ..remove('capacityKg');

        final CourierRegistrationResponse minimal =
            CourierRegistrationResponse.fromJson(minimalWire);
        expect(minimal.vehiclePlate, isNull);
        expect(minimal.capacityKg, isNull);
      },
    );

    test(
      'decodes matching DriverProfileEnvelope with UUID courier_principal_id',
      () {
        final Map<String, dynamic> wire =
            jsonDecode('''
            {
              "data": {
                "courier_principal_id": "33333333-3333-4333-8333-333333333333",
                "vehicle_plate": "D 9988 AB",
                "capacity_kg": 25,
                "status": "offline",
                "active": true
              }
            }
          ''')
                as Map<String, dynamic>;

        final DriverProfileEnvelope envelope = DriverProfileEnvelope.fromJson(
          wire,
        );
        expect(
          envelope.data.courierPrincipalId,
          const CourierPrincipalId('33333333-3333-4333-8333-333333333333'),
        );
        expect(envelope.data.vehiclePlate, 'D 9988 AB');
        expect(envelope.data.capacityKg, 25);
        expect(envelope.data.active, isTrue);
      },
    );

    test('decodes rich and minimal matching Order payloads', () {
      final Map<String, dynamic> richWire =
          jsonDecode('''
            {
              "id": 101,
              "orderNumber": "ORD-20261230-ABC12345",
              "awbNumber": "KX-101",
              "status": "picked_up",
              "weightKg": 2.5,
              "pickup": { "latitude": -6.1754, "longitude": 106.8272 },
              "dropoff": { "latitude": -6.2297, "longitude": 106.8295 },
              "pickupAddress": "Jl. Medan Merdeka Utara 10",
              "dropoffAddress": "Jl. Sudirman Kav. 52",
              "merchantStoreName": "Kinetix Flagship",
              "recipientName": "Siti Rahma",
              "shippingServiceTier": "instant",
              "shippingFeeMinor": 1500000,
              "shippingFeeCurrency": "IDR",
              "assignedAt": "2026-12-30T03:00:00Z",
              "pickedUpAt": "2026-12-30T03:10:00Z",
              "deliveredAt": null
            }
          ''')
              as Map<String, dynamic>;

      final Order rich = Order.fromJson(richWire);
      expect(rich.id, const OrderId(101));
      expect(rich.orderNumber, 'ORD-20261230-ABC12345');
      expect(rich.status, OrderStatus.pickedUp);
      expect(rich.recipientName, 'Siti Rahma');
      expect(rich.shippingFeeMinor, 1500000);
      expect(rich.deliveredAt, isNull);

      final Map<String, dynamic> minimalWire =
          jsonDecode('''
            {
              "id": 102,
              "status": "assigned",
              "weightKg": 1,
              "pickup": { "latitude": -6.1, "longitude": 106.8 },
              "dropoff": { "latitude": -6.2, "longitude": 106.9 },
              "assignedAt": "2026-12-30T03:00:00Z"
            }
          ''')
              as Map<String, dynamic>;

      final Order minimal = Order.fromJson(minimalWire);
      expect(minimal.id, const OrderId(102));
      expect(minimal.orderNumber, isNull);
      expect(minimal.pickupAddress, isNull);
    });

    test('decodes PodUpload with explicit headers and default empty map', () {
      final PodUpload withHeaders = PodUpload.fromJson(
        jsonDecode('''
          {
            "uploadUrl": "https://storage.kinetix.invalid/upload",
            "photoUrl": "https://storage.kinetix.invalid/pod/1.jpg",
            "uploadHeaders": { "x-amz-checksum-sha256": "abc" }
          }
        ''')
            as Map<String, dynamic>,
      );
      expect(withHeaders.uploadHeaders['x-amz-checksum-sha256'], 'abc');

      final PodUpload withoutHeaders = PodUpload.fromJson(
        jsonDecode('''
          {
            "uploadUrl": "https://storage.kinetix.invalid/upload",
            "photoUrl": "https://storage.kinetix.invalid/pod/2.jpg"
          }
        ''')
            as Map<String, dynamic>,
      );
      expect(withoutHeaders.uploadHeaders, isEmpty);
    });

    test('encodes auth request DTOs with exact wire keys', () {
      expect(
        const LoginRequest(email: 'a@b.c', password: 'secret').toJson(),
        <String, dynamic>{'email': 'a@b.c', 'password': 'secret'},
      );
      expect(
        const RegisterCourierRequest(
          email: 'a@b.c',
          password: 'password1234',
          fullName: 'Budi',
          phoneNumber: '+628123456789',
          vehiclePlate: 'B 1234 XY',
          capacityKg: 20,
        ).toJson(),
        <String, dynamic>{
          'email': 'a@b.c',
          'password': 'password1234',
          'fullName': 'Budi',
          'phoneNumber': '+628123456789',
          'vehiclePlate': 'B 1234 XY',
          'capacityKg': 20,
        },
      );
      expect(
        const TwoFactorVerifyRequest(
          challengeToken: 'tok',
          code: '123456',
        ).toJson(),
        <String, dynamic>{'challengeToken': 'tok', 'code': '123456'},
      );
      expect(
        const RefreshRequest(refreshToken: 'rt-1').toJson(),
        <String, dynamic>{'refreshToken': 'rt-1'},
      );
      expect(
        const LogoutRequest(refreshToken: 'rt-1').toJson(),
        <String, dynamic>{'refreshToken': 'rt-1'},
      );
    });
  });
}
