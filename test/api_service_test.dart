import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inventory_app/services/api_service.dart';

void main() {
  test('parses a JSON array of objects', () {
    final result = ApiService.parseListResponse([
      {'id': 1, 'name': 'Coffee'},
    ], endpoint: 'Products');

    expect(result, [
      {'id': 1, 'name': 'Coffee'},
    ]);
  });

  test('reports an API error object instead of casting it to a list', () {
    expect(
      () => ApiService.parseListResponse({
        'message': 'Database error',
      }, endpoint: 'Products'),
      throwsA(
        isA<FormatException>()
            .having((error) => error.message, 'message', contains('Products'))
            .having(
              (error) => error.message,
              'message',
              contains('Database error'),
            ),
      ),
    );
  });

  test('rejects non-object entries in a list response', () {
    expect(
      () =>
          ApiService.parseListResponse(['invalid item'], endpoint: 'Products'),
      throwsA(isA<FormatException>()),
    );
  });

  test('requests the selected forecast CSV with authentication', () async {
    final client = MockClient((request) async {
      expect(request.method, 'GET');
      expect(request.url.path, '/api/forecast/export');
      expect(request.url.queryParameters, {'productId': '7', 'view': 'yearly'});
      expect(request.headers['Authorization'], 'Bearer session-token');
      expect(request.headers['Accept'], 'text/csv');
      return http.Response.bytes([99, 115, 118], 200);
    });
    final api = ApiService(client: client)..setToken('session-token');

    try {
      expect(await api.getProductForecastCsv('7', view: 'yearly'), [
        99,
        115,
        118,
      ]);
    } finally {
      client.close();
    }
  });
}
