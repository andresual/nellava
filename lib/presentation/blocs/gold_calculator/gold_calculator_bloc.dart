import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/repositories/gold_repository.dart';
import 'gold_calculator_event.dart';
import 'gold_calculator_state.dart';

class GoldCalculatorBloc extends Bloc<GoldCalculatorEvent, GoldCalculatorState> {
  final GoldRepository repository;

  GoldCalculatorBloc({required this.repository}) : super(const GoldCalculatorState()) {
    on<FetchGoldPrice>(_onFetchGoldPrice);
    on<WeightChanged>(_onWeightChanged);
    on<KaratChanged>(_onKaratChanged);
  }

  Future<void> _onFetchGoldPrice(
    FetchGoldPrice event,
    Emitter<GoldCalculatorState> emit,
  ) async {
    emit(state.copyWith(status: GoldCalculatorStatus.loading));

    try {
      final goldPrice = await repository.fetchGoldPrice();
      
      // Heuristic: If the timestamp is longer than 3 seconds compared to the current local time,
      // it means the data was recovered from the local cache.
      final isOffline = DateTime.now().difference(goldPrice.timestamp).inSeconds > 3;

      // Recalculate values based on new gold price
      final pricePerGram = goldPrice.basePrice * (state.karat / 24.0);
      final totalPrice = pricePerGram * state.weight;

      emit(state.copyWith(
        status: GoldCalculatorStatus.success,
        goldPrice: goldPrice,
        pricePerGram: pricePerGram,
        totalPrice: totalPrice,
        isOffline: isOffline,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: GoldCalculatorStatus.failure,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      ));
    }
  }

  void _onWeightChanged(
    WeightChanged event,
    Emitter<GoldCalculatorState> emit,
  ) {
    final input = event.weightInput.trim();

    final normalizedInput = input.replaceAll(',', '.');

    if (normalizedInput.isEmpty) {
      emit(state.copyWith(
        weightInput: event.weightInput,
        weight: 0.0,
        totalPrice: 0.0,
        inputValidationError: null,
      ));
      return;
    }

    final parsedWeight = double.tryParse(normalizedInput);

    if (parsedWeight == null) {
      emit(state.copyWith(
        weightInput: event.weightInput,
        weight: 0.0,
        totalPrice: 0.0,
        inputValidationError: "Format berat tidak valid (contoh: 10 atau 5.5)",
      ));
      return;
    }

    if (parsedWeight < 0) {
      emit(state.copyWith(
        weightInput: event.weightInput,
        weight: 0.0,
        totalPrice: 0.0,
        inputValidationError: "Berat emas tidak boleh bernilai negatif",
      ));
      return;
    }

    if (parsedWeight == 0) {
      emit(state.copyWith(
        weightInput: event.weightInput,
        weight: 0.0,
        totalPrice: 0.0,
        inputValidationError: "Berat emas harus lebih besar dari 0",
      ));
      return;
    }

    // Calculation formula: harga = harga_24k * (karat / 24) * berat
    final double basePrice = state.goldPrice?.basePrice ?? 0.0;
    final double pricePerGram = basePrice * (state.karat / 24.0);
    final double totalPrice = pricePerGram * parsedWeight;

    emit(state.copyWith(
      weightInput: event.weightInput,
      weight: parsedWeight,
      pricePerGram: pricePerGram,
      totalPrice: totalPrice,
      inputValidationError: null,
    ));
  }

  void _onKaratChanged(
    KaratChanged event,
    Emitter<GoldCalculatorState> emit,
  ) {
    final int karat = event.karat;
    final double basePrice = state.goldPrice?.basePrice ?? 0.0;
    
    final double pricePerGram = basePrice * (karat / 24.0);
    final double totalPrice = pricePerGram * state.weight;

    emit(state.copyWith(
      karat: karat,
      pricePerGram: pricePerGram,
      totalPrice: totalPrice,
    ));
  }
}
