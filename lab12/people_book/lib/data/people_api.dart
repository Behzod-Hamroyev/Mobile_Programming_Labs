import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/people_page.dart';

class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

class PeopleApi {
  PeopleApi({http.Client? client}) : _client = client ?? http.Client();
  final http.Client _client;

  static const _host = 'randomuser.me';
  static const _fields = 'name,location,email,login,dob,phone,id,picture,nat';

  Future<PeoplePage> getPeople({
    required String seed,
    int page = 1,
    int results = 20,
    List<String> nats = const [],
  }) async {
    final uri = Uri.https(_host, '/api/1.4/', {
      'seed': seed,
      'page': '$page',
      'results': '$results',
      'inc': _fields,
      if (nats.isNotEmpty) 'nat': nats.join(','),
    });
    final json = await _get(uri);
    try {
      return PeoplePage.fromJson(json);
    } on TypeError {
      throw const ApiException('The server sent people in a shape this app cannot read.');
    }
  }

  Future<Map<String, dynamic>> _get(Uri uri) async {
    final http.Response response;
    try {
      response = await _client.get(uri).timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const ApiException('The server took too long to answer. Try again.');
    } on http.ClientException {
      throw const ApiException('Could not reach the server. Check your connection.');
    }
    if (response.statusCode != 200) {
      throw ApiException('Server answered ${response.statusCode}');
    }
    final Object? json;
    try {
      json = jsonDecode(response.body);
    } on FormatException {
      throw const ApiException('The server sent something that is not valid data.');
    }
    if (json is! Map<String, dynamic>) {
      throw const ApiException('The server sent something that is not valid data.');
    }
    if (json['error'] case final String message) {
      throw ApiException(message);
    }
    return json;
  }
}
