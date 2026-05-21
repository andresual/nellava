import '../../domain/entities/gold_price.dart';
import '../../domain/repositories/gold_repository.dart';
import '../datasources/gold_local_data_source.dart';
import '../datasources/gold_remote_data_source.dart';

class GoldRepositoryImpl implements GoldRepository {
  final GoldRemoteDataSource remoteDataSource;
  final GoldLocalDataSource localDataSource;

  GoldRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<GoldPrice> fetchGoldPrice() async {
    try {
      final remotePrice = await remoteDataSource.getGoldPrice();
      // Cache the newest fetched price
      await localDataSource.cacheGoldPrice(remotePrice);
      return remotePrice;
    } on ServerException {
      // If remote fetch fails, try to retrieve from cache
      try {
        final localPrice = await localDataSource.getLastGoldPrice();
        return localPrice;
      } on CacheException {
        // No local cache exists, throw standard ServerException
        rethrow;
      }
    } catch (e) {
      // Fallback for any other unexpected networking or system errors
      try {
        return await localDataSource.getLastGoldPrice();
      } on CacheException {
        throw ServerException("Unable to fetch gold rates and no cached data is available.");
      }
    }
  }
}
