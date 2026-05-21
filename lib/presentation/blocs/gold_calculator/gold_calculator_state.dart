import 'package:equatable/equatable.dart';
import '../../../domain/entities/gold_price.dart';

enum GoldCalculatorStatus { initial, loading, success, failure }

class GoldCalculatorState extends Equatable {
  final GoldCalculatorStatus status;
  final GoldPrice? goldPrice;
  final String weightInput;
  final double weight;
  final int karat;
  final double pricePerGram;
  final double totalPrice;
  final String? errorMessage;
  final String? inputValidationError;
  final bool isOffline;

  const GoldCalculatorState({
    this.status = GoldCalculatorStatus.initial,
    this.goldPrice,
    this.weightInput = '',
    this.weight = 0.0,
    this.karat = 24,
    this.pricePerGram = 0.0,
    this.totalPrice = 0.0,
    this.errorMessage,
    this.inputValidationError,
    this.isOffline = false,
  });

  GoldCalculatorState copyWith({
    GoldCalculatorStatus? status,
    GoldPrice? goldPrice,
    String? weightInput,
    double? weight,
    int? karat,
    double? pricePerGram,
    double? totalPrice,
    String? errorMessage,
    String? inputValidationError,
    bool? isOffline,
  }) {
    return GoldCalculatorState(
      status: status ?? this.status,
      goldPrice: goldPrice ?? this.goldPrice,
      weightInput: weightInput ?? this.weightInput,
      weight: weight ?? this.weight,
      karat: karat ?? this.karat,
      pricePerGram: pricePerGram ?? this.pricePerGram,
      totalPrice: totalPrice ?? this.totalPrice,
      errorMessage: errorMessage, // We pass explicitly to clean/override if needed
      inputValidationError: inputValidationError, // Same as above
      isOffline: isOffline ?? this.isOffline,
    );
  }

  @override
  List<Object?> get props => [
        status,
        goldPrice,
        weightInput,
        weight,
        karat,
        pricePerGram,
        totalPrice,
        errorMessage,
        inputValidationError,
        isOffline,
      ];
}
