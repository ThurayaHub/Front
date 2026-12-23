import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/restaurant_reviews/services/moderation_service.dart';
import 'package:thuraya/features/restaurant_reviews/services/restaurant_review_service.dart';

void main() {
  test(
    'consent, photo reports and moderation versions are explicit on the wire',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final bodies = <String, dynamic>{};
      server.listen((request) async {
        bodies[request.uri.path] = jsonDecode(
          await utf8.decoder.bind(request).join(),
        );
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'success': true,
            'data': request.uri.path.endsWith('user-reviews')
                ? {'isPublished': false}
                : true,
          }),
        );
        await request.response.close();
      });
      final api = ApiClient(
        baseUrl: 'http://127.0.0.1:${server.port}',
        authorizationDelegate: _AuthorizationDelegate(),
      );
      addTearDown(api.close);
      final published = await RestaurantReviewService(apiClient: api)
          .createReview(
            restaurantId: 1,
            stars: 4,
            comment: 'review',
            allowAiModeration: true,
          );
      expect(published, isFalse);
      expect(
        bodies['/api/restaurants/1/user-reviews']['allowAiModeration'],
        isTrue,
      );
      final service = ModerationService(client: api);
      expect(await service.report(25, 'indecency', photoId: 6), isTrue);
      expect(bodies['/api/moderation/reports'], {
        'reviewId': 25,
        'photoId': 6,
        'reason': 'indecency',
        'reportAuthor': false,
      });
      await service.decide({'id': 25, 'version': 'v1'}, 6, 'approve');
      expect(bodies['/api/moderation/admin/decisions'], {
        'reviewId': 25,
        'photoId': 6,
        'action': 'approve',
        'version': 'v1',
      });
    },
  );

  test('an old API cannot silently accept a branch-specific review', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final requested = <String>[];
    server.listen((request) async {
      requested.add(request.method);
      request.response.headers.contentType = ContentType.json;
      request.response.write(
        jsonEncode({
          'success': true,
          'data': {'branchReviews': false},
        }),
      );
      await request.response.close();
    });
    final api = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      authorizationDelegate: _AuthorizationDelegate(),
    );
    addTearDown(api.close);
    await expectLater(
      RestaurantReviewService(
        apiClient: api,
      ).createReview(restaurantId: 1, branchId: 17, stars: 5, comment: ''),
      throwsA(isA<ApiException>()),
    );
    expect(requested, ['GET']);
  });

  test(
    'review reads and edits use the same branch without a legacy fallback',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      final requested = <String>[];
      server.listen((request) async {
        await request.drain<void>();
        final capability = request.uri.path.endsWith('capabilities');
        if (!capability) requested.add('${request.method} ${request.uri}');
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'success': true,
            'data': capability
                ? {'branchReviews': true}
                : [
                    {
                      'id': 91,
                      'restaurantId': 1,
                      'branchId': 18,
                      'stars': 4,
                      'reviewerName': 'Guest',
                      'createdAtUtc': '2026-01-01T00:00:00Z',
                    },
                  ],
          }),
        );
        await request.response.close();
      });
      final api = ApiClient(
        baseUrl: 'http://127.0.0.1:${server.port}',
        authorizationDelegate: _AuthorizationDelegate(),
      );
      addTearDown(api.close);
      final service = RestaurantReviewService(apiClient: api);
      await expectLater(
        service.getReviews(1, branchId: 17),
        throwsA(isA<ApiException>()),
      );
      expect((await service.getReviews(1, branchId: 18)).single.branchId, 18);
      await service.updateReview(
        restaurantId: 1,
        branchId: 18,
        reviewId: 91,
        stars: 5,
        comment: '',
      );
      expect(requested, [
        'GET /api/restaurants/1/user-reviews?branchId=17',
        'GET /api/restaurants/1/user-reviews?branchId=18',
        'PUT /api/restaurants/1/user-reviews/91?branchId=18',
      ]);
    },
  );

  test(
    'posts the integer rating and trimmed comment with Bearer auth',
    () async {
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      addTearDown(() => server.close(force: true));
      String? authorization;
      Object? body;
      Uri? requestedUri;

      server.listen((request) async {
        requestedUri = request.uri;
        authorization = request.headers.value(HttpHeaders.authorizationHeader);
        body = jsonDecode(await utf8.decoder.bind(request).join());
        request.response
          ..statusCode = HttpStatus.created
          ..headers.contentType = ContentType.json
          ..write(
            jsonEncode({
              'success': true,
              'message': 'Created.',
              'data': {
                'id': 9,
                'restaurantId': 42,
                'userId': 7,
                'stars': 5,
                'comment': 'تجربة ممتازة',
                'isPublished': true,
                'createdAtUtc': '2026-09-09T12:00:00Z',
                'updatedAtUtc': null,
              },
              'errors': <String>[],
              'statusCode': 201,
            }),
          );
        await request.response.close();
      });

      final apiClient = ApiClient(
        baseUrl: 'http://127.0.0.1:${server.port}',
        authorizationDelegate: _AuthorizationDelegate(),
      );
      addTearDown(apiClient.close);
      final service = RestaurantReviewService(apiClient: apiClient);

      await service.createReview(
        restaurantId: 42,
        stars: 5,
        comment: '  تجربة ممتازة  ',
      );

      expect(requestedUri?.path, '/api/restaurants/42/user-reviews');
      expect(authorization, 'Bearer test-token');
      expect(body, {'stars': 5, 'comment': 'تجربة ممتازة'});
    },
  );

  test('rebuilds the multipart review when authentication refreshes', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final authorizations = <String?>[];
    final requestBodies = <String>[];
    server.listen((request) async {
      if (request.uri.path == '/api/v2/restaurants/capabilities') {
        request.response.headers.contentType = ContentType.json;
        request.response.write(
          jsonEncode({
            'success': true,
            'data': {'branchReviews': true},
          }),
        );
        await request.response.close();
        return;
      }
      expect(request.uri.path, '/api/restaurants/42/user-reviews/with-photos');
      expect(request.uri.queryParameters['branchId'], '77');
      expect(request.headers.contentType!.mimeType, 'multipart/form-data');
      authorizations.add(
        request.headers.value(HttpHeaders.authorizationHeader),
      );
      requestBodies.add(await utf8.decoder.bind(request).join());
      request.response
        ..statusCode = authorizations.length == 1
            ? HttpStatus.unauthorized
            : HttpStatus.created
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({'success': true, 'data': null}));
      await request.response.close();
    });

    final apiClient = ApiClient(
      baseUrl: 'http://127.0.0.1:${server.port}',
      authorizationDelegate: _AuthorizationDelegate(
        refreshedToken: 'new-token',
      ),
    );
    addTearDown(apiClient.close);
    await RestaurantReviewService(apiClient: apiClient).createReviewWithPhotos(
      restaurantId: 42,
      stars: 4,
      branchId: 77,
      comment: ' ',
      photos: [
        XFile.fromData(
          Uint8List.fromList([65, 66, 67]),
          name: 'dish.jpg',
          path: 'dish.jpg',
        ),
      ],
    );

    expect(authorizations, ['Bearer test-token', 'Bearer new-token']);
    for (final body in requestBodies) {
      expect(body, contains('name="stars"\r\n\r\n4'));
      expect(body, contains('name="photos"; filename="dish.jpg"'));
      expect(body, contains('ABC'));
      expect(body, isNot(contains('name="comment"')));
    }
  });
}

class _AuthorizationDelegate implements ApiAuthorizationDelegate {
  _AuthorizationDelegate({this.refreshedToken});

  final String? refreshedToken;

  @override
  Future<void> clearSession() async {}

  @override
  Future<String?> getAccessToken() async => 'test-token';

  @override
  Future<String?> refreshAccessToken() async => refreshedToken;
}
