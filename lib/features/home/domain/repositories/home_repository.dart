import '../../../../core/utils/result.dart';
import '../entities/home_entity.dart';

abstract interface class HomeRepository {
  Future<Result<List<HomeEntity>>> getHomeData();
}
