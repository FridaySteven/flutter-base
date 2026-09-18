sealed class AppEither<L, R> {
  const AppEither();

  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight);

  bool get isLeft => this is Left<L, R>;
  bool get isRight => this is Right<L, R>;
}

final class Left<L, R> extends AppEither<L, R> {
  const Left(this.value);

  final L value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return onLeft(value);
  }
}

final class Right<L, R> extends AppEither<L, R> {
  const Right(this.value);

  final R value;

  @override
  T fold<T>(T Function(L left) onLeft, T Function(R right) onRight) {
    return onRight(value);
  }
}

AppEither<L, R> left<L, R>(L value) => Left<L, R>(value);

AppEither<L, R> right<L, R>(R value) => Right<L, R>(value);
