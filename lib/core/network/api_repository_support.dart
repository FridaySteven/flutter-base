import '../errors/app_either.dart';
import '../errors/failure.dart';
import 'error_mapper.dart';

/// Optional repository helper. Decode each backend's payload in its own data
/// layer and return domain values; no shared envelope or entity store is needed.
abstract base class ApiRepositorySupport {
  const ApiRepositorySupport();

  Future<AppEither<Failure, T>> execute<T>(Future<T> Function() request) async {
    try {
      return right(await request());
    } catch (error) {
      return left(ErrorMapper.map(error));
    }
  }
}
