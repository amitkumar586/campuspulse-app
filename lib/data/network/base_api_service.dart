/// HTTP contract used by the repositories.
///
/// Every method returns the `data` field of the backend's
/// `{success, message, data}` envelope and throws an [AppException]
/// (see data/exception/app_exception.dart) on failure.
///
/// `auth: false` skips the Bearer token (login, register, health).
abstract class BaseApiService {
  Future<dynamic> get(String url, {Map<String, dynamic>? query, bool auth = true});

  Future<dynamic> post(String url, dynamic data, {bool auth = true});

  Future<dynamic> patch(String url, dynamic data, {bool auth = true});

  Future<dynamic> delete(String url, {bool auth = true});
}
