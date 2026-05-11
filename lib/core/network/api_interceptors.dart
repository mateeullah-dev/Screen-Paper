import 'package:dio/dio.dart';

import '../constants/storage_keys.dart';
import '../storage/local_storage.dart';

class AppInterceptor extends Interceptor {
  const AppInterceptor(this._localStorage);
  final LocalStorage _localStorage;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _localStorage.getString(StorageKeys.authToken);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
