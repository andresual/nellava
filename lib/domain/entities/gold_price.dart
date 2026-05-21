import 'package:equatable/equatable.dart';

class GoldPrice extends Equatable {
  final double basePrice;
  final String currency;
  final DateTime timestamp;

  const GoldPrice({
    required this.basePrice,
    required this.currency,
    required this.timestamp,
  });

  @override
  List<Object?> get props => [basePrice, currency, timestamp];
}
