import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/account/services/profile_service.dart';

void main() {
  test('uses the profile endpoints and parses their DTOs', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final paths = <String>[];

    server.listen((request) async {
      paths.add(request.uri.path);
      if (request.method == 'DELETE' && request.uri.path == '/api/profile') {
        expect(jsonDecode(await utf8.decoder.bind(request).join()), {
          'challenge': 'ticket',
          'otp': '012345',
        });
        expect(request.uri.query, isEmpty);
      }
      if (request.uri.path == '/api/profile/favorites' ||
          request.uri.path == '/api/profile/reviews') {
        expect(request.uri.queryParameters['branchAware'], 'true');
      }
      final data = switch (request.uri.path) {
        '/api/profile/deletion/request' => {
          'challenge': 'ticket',
          'phoneEnding': '1234',
          'expiresAtUtc': '2026-10-24T12:10:00Z',
          'resendAvailableAtUtc': null,
        },
        '/api/profile' when request.method == 'DELETE' => true,
        '/api/profile' => {
          'userId': 7,
          'name': 'سارة',
          'phoneNumber': '+966500000000',
          'email': 'sara@example.com',
          'isEmailVerified': true,
          'reviewCount': 1,
        },
        '/api/profile/details' => {
          'userId': 7,
          'name': 'سارة',
          'phoneNumber': '+966500000000',
          'email': 'sara@example.com',
          'isEmailVerified': true,
          'createdAtUtc': '2024-03-02T00:00:00Z',
          'emailVerifiedAtUtc': '2024-03-03T00:00:00Z',
          'isPhoneVerified': true,
          'pendingEmailChange': null,
          'pendingPhoneChange': null,
        },
        '/api/profile/name' ||
        '/api/profile/email-change' ||
        '/api/profile/phone-change/verify' ||
        '/api/profile/phone-change' => {
          'userId': 7,
          'name': 'سارة',
          'phoneNumber': '+966500000000',
          'isPhoneVerified': true,
          'email': 'sara@example.com',
          'isEmailVerified': true,
          'createdAtUtc': '2024-03-02T00:00:00Z',
          'emailVerifiedAtUtc': '2024-03-03T00:00:00Z',
          'pendingEmailChange': null,
          'pendingPhoneChange': null,
        },
        '/api/profile/email-change/request' => {
          'value': 'new@example.com',
          'expiresAtUtc': '2026-10-24T12:30:00Z',
          'resendAvailableAtUtc': '2026-10-24T12:01:00Z',
          'attemptCount': 0,
        },
        '/api/profile/phone-change/request' => {
          'value': '+966512345678',
          'expiresAtUtc': '2026-10-24T12:10:00Z',
          'resendAvailableAtUtc': '2026-10-24T12:01:00Z',
          'attemptCount': 0,
        },
        '/api/profile/favorites' => [
          {
            'restaurantId': 42,
            'nameEn': 'Riyadh Table',
            'nameAr': 'مائدة الرياض',
            'mainPhotoUrl': '/images/table.jpg',
            'userRatingAverage': 4.0,
            'priceLevelId': 2,
            'priceLevelName': 'Medium',
            'neighborhoodId': 3,
            'neighborhoodNameAr': 'العليا',
            'neighborhoodNameEn': 'Olaya',
            'hasThurayaStar': true,
          },
        ],
        '/api/profile/reviews' => [
          {
            'reviewId': 11,
            'restaurantId': 42,
            'restaurantNameEn': 'Riyadh Table',
            'restaurantNameAr': 'مائدة الرياض',
            'restaurantMainPhotoUrl': '/images/table.jpg',
            'rating': 5,
            'comment': 'رائع',
            'createdAtUtc': '2026-09-01T00:00:00Z',
            'updatedAtUtc': null,
          },
        ],
        '/api/profile/email-verification/request' => {
          'email': 'sara@example.com',
          'isEmailVerified': false,
          'tokenExpiresAtUtc': '2026-10-24T12:30:00Z',
          'resendAvailableAtUtc': '2026-10-24T12:01:00Z',
          'emailVerifiedAtUtc': null,
        },
        _ => null,
      };
      request.response
        ..headers.contentType = ContentType.json
        ..write(
          jsonEncode({
            'success': true,
            'message': null,
            'data': data,
            'errors': <String>[],
            'statusCode': 200,
          }),
        );
      await request.response.close();
    });

    final client = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      useAuthentication: false,
    );
    addTearDown(client.close);
    final service = ProfileService(apiClient: client);

    final summary = await service.getSummary();
    final details = await service.getDetails();
    final favorites = await service.getFavorites();
    final reviews = await service.getReviews();
    final verification = await service.requestEmailVerification();
    final updated = await service.updateName('سارة');
    final emailChange = await service.requestEmailChange('new@example.com');
    await service.cancelEmailChange();
    final phoneChange = await service.requestPhoneChange('0512345678');
    await service.verifyPhoneChange('1234');
    await service.cancelPhoneChange();
    final deletion = await service.requestDeletion();
    expect(deletion.verification.value, '1234');
    await service.deleteAccount(deletion.challenge, '012345');

    expect(paths, [
      '/api/profile',
      '/api/profile/details',
      '/api/profile/favorites',
      '/api/profile/reviews',
      '/api/profile/email-verification/request',
      '/api/profile/name',
      '/api/profile/email-change/request',
      '/api/profile/email-change',
      '/api/profile/phone-change/request',
      '/api/profile/phone-change/verify',
      '/api/profile/phone-change',
      '/api/profile/deletion/request',
      '/api/profile',
    ]);
    expect(summary.name, 'سارة');
    expect(details.createdAtUtc.year, 2024);
    expect(favorites.single.arabicName, 'مائدة الرياض');
    expect(reviews.single.rating, 5);
    expect(verification.email, 'sara@example.com');
    expect(verification.isEmailVerified, isFalse);
    expect(updated.isPhoneVerified, isTrue);
    expect(emailChange.value, 'new@example.com');
    expect(phoneChange.value, '+966512345678');
  });
}
