import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/utils/result.dart';
import '../../data/repositories/home_repository_impl.dart';
import '../../domain/entities/home_entity.dart';
import '../../domain/usecases/get_home_data_usecase.dart';

part 'home_provider.g.dart';

@riverpod
class HomeNotifier extends _$HomeNotifier {
  @override
  Future<List<HomeEntity>> build() async {
    final result =
        await GetHomeDataUseCase(ref.watch(homeRepositoryProvider)).call();
    return switch (result) {
      Success(:final data) => data,
      Err(:final failure) => throw Exception(_mapFailureMessage(failure)),
    };
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  String _mapFailureMessage(Failure failure) => switch (failure) {
        NetworkFailure(:final message) => message,
        ServerFailure(:final message) => message,
        CacheFailure(:final message) => message,
        UnauthorizedFailure(:final message) => message,
        UnexpectedFailure(:final message) => message,
      };
}
