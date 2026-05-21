import '../../domain/entities/gold_price.dart';

class GoldPriceModel extends GoldPrice {
  const GoldPriceModel({
    required super.basePrice,
    required super.currency,
    required super.timestamp,
  });

  factory GoldPriceModel.fromJson(Map<String, dynamic> json) {
    return GoldPriceModel(
      basePrice: (json['base_price'] as num).toDouble(),
      currency: json['currency'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base_price': basePrice,
      'currency': currency,
      'timestamp': timestamp.toIso8601String(),
    };
  }
}
