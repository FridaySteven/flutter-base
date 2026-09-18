import '../../../core/errors/app_either.dart';
import '../../../core/errors/failure.dart';
import '../domain/demo_profile.dart';

enum DemoSaveOutcome { success, serverError, emailError }

/// In-memory example only: does not upload files or contact a backend.
final class DemoProfileRepository {
  Future<AppEither<Failure, DemoProfile>> save(
    DemoProfile profile, {
    required DemoSaveOutcome outcome,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 850));
    return switch (outcome) {
      DemoSaveOutcome.success => Right(profile),
      DemoSaveOutcome.serverError => const Left(ServerFailure(code: 503)),
      DemoSaveOutcome.emailError => const Left(
        ValidationFailure(
          fieldErrors: {
            'email': ['already_used'],
          },
        ),
      ),
    };
  }
}
