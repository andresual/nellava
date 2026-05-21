import 'dart:math';
import '../models/gold_price_model.dart';

abstract class GoldRemoteDataSource {
  Future<GoldPriceModel> getGoldPrice();
}

//should be move to network module
class ServerException implements Exception {
  final String message;
  ServerException([this.message = "An error occurred on the server."]);

  @override
  String toString() => 'ServerException: $message';
}

class GoldRemoteDataSourceImpl implements GoldRemoteDataSource {
  final Random _random = Random();
  final bool simulateRandomErrors;

  GoldRemoteDataSourceImpl({this.simulateRandomErrors = false});

  @override
  Future<GoldPriceModel> getGoldPrice() async {
    // Simulate network delay to demonstrate loading state
    await Future.delayed(const Duration(milliseconds: 1200));

    // Simulate standard connection issue (using 30% chance)
    if (simulateRandomErrors && _random.nextDouble() < 0.3) {
      throw ServerException("Connection timed out. Unable to fetch real-time gold rates.");
    }

    // Generate realistic fluctuations on mock price
    // Base is 2,500,000 IDR. Fluctuate +/- 25,000
    final double priceShift = (_random.nextInt(50) - 25) * 1000.0;
    final double basePrice = 2500000.0 + priceShift;

    return GoldPriceModel(
      basePrice: basePrice,
      currency: "IDR",
      timestamp: DateTime.now(),
    );
  }
}
