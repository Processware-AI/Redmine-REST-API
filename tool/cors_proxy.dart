import 'dart:io';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as io;

/// Local CORS proxy server for development.
/// Forwards API requests to the target Redmine server with CORS headers.
///
/// Usage: dart run tool/cors_proxy.dart <REDMINE_URL>
/// Example: dart run tool/cors_proxy.dart https://redmine.example.com
void main(List<String> args) async {
  if (args.isEmpty) {
    print('Usage: dart run tool/cors_proxy.dart <REDMINE_URL>');
    print('Example: dart run tool/cors_proxy.dart https://redmine.example.com');
    exit(1);
  }

  final targetUrl = args[0].endsWith('/')
      ? args[0].substring(0, args[0].length - 1)
      : args[0];

  final handler = const Pipeline()
      .addMiddleware(_corsMiddleware())
      .addHandler((Request request) async {
    // Handle preflight
    if (request.method == 'OPTIONS') {
      return Response.ok('', headers: _corsHeaders());
    }

    final url = '$targetUrl/${request.url}';
    final client = HttpClient();

    try {
      final proxyRequest = await client.openUrl(request.method, Uri.parse(url));

      // Forward headers
      request.headers.forEach((key, value) {
        if (key.toLowerCase() != 'host' && key.toLowerCase() != 'origin') {
          proxyRequest.headers.set(key, value);
        }
      });

      // Forward body
      final body = await request.read().toList();
      for (final chunk in body) {
        proxyRequest.add(chunk);
      }

      final proxyResponse = await proxyRequest.close();
      final responseBody = await proxyResponse.transform(
        SystemEncoding().decoder,
      ).join();

      final responseHeaders = <String, String>{};
      proxyResponse.headers.forEach((name, values) {
        responseHeaders[name] = values.join(', ');
      });
      responseHeaders.addAll(_corsHeaders());

      return Response(proxyResponse.statusCode,
          body: responseBody, headers: responseHeaders);
    } catch (e) {
      return Response.internalServerError(
        body: 'Proxy error: $e',
        headers: _corsHeaders(),
      );
    } finally {
      client.close();
    }
  });

  final server = await io.serve(handler, 'localhost', 8080);
  print('CORS Proxy running on http://localhost:${server.port}');
  print('Proxying to: $targetUrl');
  print('Use http://localhost:${server.port} as your Redmine URL in the app.');
}

Middleware _corsMiddleware() {
  return (Handler handler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders());
      }
      final response = await handler(request);
      return response.change(headers: _corsHeaders());
    };
  };
}

Map<String, String> _corsHeaders() => {
      'Access-Control-Allow-Origin': '*',
      'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, PATCH, OPTIONS',
      'Access-Control-Allow-Headers':
          'Origin, Content-Type, X-Redmine-API-Key, Authorization',
      'Access-Control-Max-Age': '86400',
    };
