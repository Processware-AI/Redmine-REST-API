import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final dioProvider = Provider<Dio>((ref) {
  final dio = Dio();
  dio.interceptors.add(RedmineInterceptor(ref));
  return dio;
});

class RedmineInterceptor extends Interceptor {
  final Ref ref;

  RedmineInterceptor(this.ref);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final config = ref.read(redmineConfigProvider);
    if (config != null) {
      options.baseUrl = config.baseUrl;
      options.headers['X-Redmine-API-Key'] = config.apiKey;
      options.headers['Content-Type'] = 'application/json';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}

class RedmineConfig {
  final String baseUrl;
  final String apiKey;

  const RedmineConfig({required this.baseUrl, required this.apiKey});
}

final redmineConfigProvider = StateProvider<RedmineConfig?>((ref) => null);
