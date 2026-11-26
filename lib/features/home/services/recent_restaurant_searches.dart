import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class RecentRestaurantSearches {
  const RecentRestaurantSearches();

  static const int maximumEntries = 8;
  static const _key = 'thuraya.discovery.recent-searches.v1';

  static const _storage = FlutterSecureStorage();

  Future<List<String>> load() async {
    final value = await _storage.read(key: _key);
    if (value == null) return const [];
    final decoded = jsonDecode(value);
    return decoded is List
        ? decoded.whereType<String>().take(maximumEntries).toList()
        : const [];
  }

  Future<void> save(List<String> queries) => queries.isEmpty
      ? _storage.delete(key: _key)
      : _storage.write(key: _key, value: jsonEncode(queries));
}
