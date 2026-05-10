import 'package:freezed_annotation/freezed_annotation.dart';

part 'failure.freezed.dart';

@freezed
sealed class Failure with _$Failure {
  const factory Failure.network({
    @Default('Network failure. Check your connection.') String message,
  }) = NetworkFailure;

  const factory Failure.server({
    @Default('Server failure. Please try again.') String message,
  }) = ServerFailure;

  const factory Failure.cache({
    @Default('Cache failure.') String message,
  }) = CacheFailure;

  const factory Failure.unauthorized({
    @Default('You are not authorized.') String message,
  }) = UnauthorizedFailure;

  const factory Failure.unexpected({
    @Default('An unexpected error occurred.') String message,
  }) = UnexpectedFailure;
}
