import 'package:flutter/foundation.dart';
import 'package:thuraya/core/network/api_client.dart';
import 'package:thuraya/features/home/services/restaurant_map_session_cache.dart';

class ModerationService {
  ModerationService({ApiClient? client}) : _api = client ?? ApiClient();

  final ApiClient _api;
  static final revision = ValueNotifier(0);
  static const _path = '/api/moderation';

  static void _changed() {
    RestaurantMapSessionCache.invalidate();
    revision.value++;
  }

  Future<bool> report(
    int reviewId,
    String reason, {
    int? photoId,
    bool author = false,
  }) async {
    final hidden = await _api.postResultData(
      '$_path/reports',
      body: {
        'reviewId': reviewId,
        'reason': reason,
        'reportAuthor': author,
        'photoId': ?photoId,
      },
    );
    if (hidden == true) _changed();
    return hidden == true;
  }

  Future<void> block(int reviewId) async {
    await _api.postResultData('$_path/blocks/by-review/$reviewId');
    _changed();
  }

  Future<List<dynamic>> blocks() async =>
      await _api.getResultData('$_path/blocks') as List;

  Future<void> unblock(int id) async {
    await _api.deleteResultData('$_path/blocks/$id');
    _changed();
  }

  Future<Map<String, dynamic>> queue() async =>
      await _api.getResultData('$_path/admin/queue') as Map<String, dynamic>;

  Future<Uint8List> preview(int id) =>
      _api.getPrivateBytes('$_path/admin/photos/$id');

  Future<void> decide(
    Map<String, dynamic> review,
    int? photoId,
    String action,
  ) async {
    await _api.postResultData(
      '$_path/admin/decisions',
      body: {
        'reviewId': review['id'],
        'version': review['version'],
        'action': action,
        'photoId': ?photoId,
      },
    );
    _changed();
  }

  Future<void> ban(int id, bool banned) async {
    await _api.putResultData(
      '$_path/admin/users/$id/ban',
      body: {'banned': banned},
    );
    _changed();
  }

  void close() => _api.close();
}
