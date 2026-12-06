import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/restaurant_reviews/services/restaurant_review_service.dart';

void main() {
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
      expect(request.uri.path, '/api/restaurants/42/user-reviews/with-photos');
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
