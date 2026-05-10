import '../../../../core/utils/result.dart';
import '../entities/home_entity.dart';
import '../repositories/home_repository.dart';

class GetHomeDataUseCase {
  const GetHomeDataUseCase(this._repository);
  final HomeRepository _repository;

  Future<Result<List<HomeEntity>>> call() => _repository.getHomeData();
}
