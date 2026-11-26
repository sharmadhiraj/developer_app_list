import "dart:convert";

import "package:http/http.dart" as http;

import "../models/developer_app_list_exception.dart";

/// Fetches pages and throws [DeveloperAppListException] on any failure.
class StoreHttpClient {
  static const Duration _timeout = Duration(seconds: 30);
  static const Map<String, String> _headers = {
    "User-Agent": "Mozilla/5.0 (compatible; developer_app_list)",
  };

  final http.Client _client;

  /// Creates a client using [client], or a new one when null.
  StoreHttpClient(http.Client? client) : _client = client ?? http.Client();

  /// Response body of a GET to [uri].
  Future<String> getText(Uri uri) async {
    try {
      final http.Response response =
          await _client.get(uri, headers: _headers).timeout(_timeout);
      if (response.statusCode != 200) {
        throw DeveloperAppListException(
          "$uri returned status ${response.statusCode}.",
        );
      }
      return utf8.decode(response.bodyBytes);
    } on DeveloperAppListException {
      rethrow;
    } catch (error) {
      throw DeveloperAppListException("Could not fetch $uri: $error");
    }
  }

  /// Decoded JSON object returned by a GET to [uri].
  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final String body = await getText(uri);
    try {
      return jsonDecode(body) as Map<String, dynamic>;
    } on FormatException {
      throw DeveloperAppListException("$uri did not return JSON.");
    }
  }

  /// Releases the underlying client.
  void close() => _client.close();
}
