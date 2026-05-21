import '../entities/gold_price.dart';

abstract class GoldRepository {
  Future<GoldPrice> fetchGoldPrice();
}
