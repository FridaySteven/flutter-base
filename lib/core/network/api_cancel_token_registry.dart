import 'package:dio/dio.dart';

final class ApiCancelTokenRegistry {
  final Map<String, Set<CancelToken>> _tokensByScope = {};

  CancelToken create(String scope) {
    final token = CancelToken();
    _tokensByScope.putIfAbsent(scope, () => <CancelToken>{}).add(token);
    token.whenCancel.whenComplete(() => remove(scope, token));
    return token;
  }

  void remove(String scope, CancelToken token) {
    final tokens = _tokensByScope[scope];
    if (tokens == null) return;
    tokens.remove(token);
    if (tokens.isEmpty) {
      _tokensByScope.remove(scope);
    }
  }

  void cancelScope(String scope, [String reason = 'Request cancelled']) {
    final tokens = List<CancelToken>.of(_tokensByScope[scope] ?? const {});
    for (final token in tokens) {
      if (!token.isCancelled) {
        token.cancel(reason);
      }
    }
    _tokensByScope.remove(scope);
  }

  void cancelAll([String reason = 'Request cancelled']) {
    final scopes = List<String>.of(_tokensByScope.keys);
    for (final scope in scopes) {
      cancelScope(scope, reason);
    }
  }
}
