import 'package:flutter_test/flutter_test.dart';
import 'package:gold_calculator/domain/entities/gold_price.dart';
import 'package:gold_calculator/domain/repositories/gold_repository.dart';
import 'package:gold_calculator/presentation/blocs/gold_calculator/gold_calculator_bloc.dart';
import 'package:gold_calculator/presentation/blocs/gold_calculator/gold_calculator_event.dart';
import 'package:gold_calculator/presentation/blocs/gold_calculator/gold_calculator_state.dart';

// Inline mock repository to avoid fragile external code generation dependencies
class FakeGoldRepository implements GoldRepository {
  final GoldPrice mockPrice;
  final bool shouldThrow;

  FakeGoldRepository({
    required this.mockPrice,
    this.shouldThrow = false,
  });

  @override
  Future<GoldPrice> fetchGoldPrice() async {
    if (shouldThrow) {
      throw Exception("Fake connection failure");
    }
    return mockPrice;
  }
}

void main() {
  late GoldPrice defaultMockPrice;

  setUp(() {
    defaultMockPrice = GoldPrice(
      basePrice: 1500000.0,
      currency: "IDR",
      timestamp: DateTime.now(),
    );
  });

  group('GoldCalculatorBloc tests', () {
    test('initial state has correct default values', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);
      
      expect(bloc.state.status, GoldCalculatorStatus.initial);
      expect(bloc.state.karat, 24);
      expect(bloc.state.weight, 0.0);
      expect(bloc.state.weightInput, '');
      expect(bloc.state.pricePerGram, 0.0);
      expect(bloc.state.totalPrice, 0.0);
      expect(bloc.state.isOffline, false);
      
      bloc.close();
    });

    test('WeightChanged calculates estimated prices correctly on valid numbers', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      // Pre-populate goldPrice to enable calculations
      bloc.emit(GoldCalculatorState(
        status: GoldCalculatorStatus.success,
        goldPrice: defaultMockPrice,
        pricePerGram: 1500000.0,
      ));

      // Weight set to 10 grams at 24K (basePrice = 1,500,000)
      bloc.add(const WeightChanged("10"));

      expect(
        bloc.stream,
        emits(
          GoldCalculatorState(
            status: GoldCalculatorStatus.success,
            goldPrice: defaultMockPrice,
            weightInput: "10",
            weight: 10.0,
            karat: 24,
            pricePerGram: 1500000.0,
            totalPrice: 15000000.0,
          ),
        ),
      );

      bloc.close();
    });

    test('WeightChanged supports Indonesian comma decimal separators', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      // Pre-populate goldPrice
      bloc.emit(GoldCalculatorState(
        status: GoldCalculatorStatus.success,
        goldPrice: defaultMockPrice,
        pricePerGram: 1500000.0,
      ));

      // Weight set to 2,5 grams using a comma (commonly used in IDR settings)
      bloc.add(const WeightChanged("2,5"));

      expect(
        bloc.stream,
        emits(
          GoldCalculatorState(
            status: GoldCalculatorStatus.success,
            goldPrice: defaultMockPrice,
            weightInput: "2,5",
            weight: 2.5,
            karat: 24,
            pricePerGram: 1500000.0,
            totalPrice: 3750000.0,
          ),
        ),
      );

      bloc.close();
    });

    test('WeightChanged throws validation error on negative weights', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      bloc.add(const WeightChanged("-5"));

      expect(
        bloc.stream,
        emits(
          const GoldCalculatorState(
            weightInput: "-5",
            weight: 0.0,
            totalPrice: 0.0,
            inputValidationError: "Berat emas tidak boleh bernilai negatif",
          ),
        ),
      );

      bloc.close();
    });

    test('WeightChanged throws validation error on non-numeric inputs', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      bloc.add(const WeightChanged("abc"));

      expect(
        bloc.stream,
        emits(
          const GoldCalculatorState(
            weightInput: "abc",
            weight: 0.0,
            totalPrice: 0.0,
            inputValidationError: "Format berat tidak valid (contoh: 10 atau 5.5)",
          ),
        ),
      );

      bloc.close();
    });

    test('KaratChanged updates multiplier and recalculates prices correctly', () {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      // Pre-populate goldPrice with 10g weight
      bloc.emit(GoldCalculatorState(
        status: GoldCalculatorStatus.success,
        goldPrice: defaultMockPrice,
        weight: 10.0,
        weightInput: "10",
        karat: 24,
        pricePerGram: 1500000.0,
        totalPrice: 15000000.0,
      ));

      // Switch to 18K purity (1,500,000 * 18/24 = 1,125,000 per gram)
      bloc.add(const KaratChanged(18));

      expect(
        bloc.stream,
        emits(
          GoldCalculatorState(
            status: GoldCalculatorStatus.success,
            goldPrice: defaultMockPrice,
            weight: 10.0,
            weightInput: "10",
            karat: 18,
            pricePerGram: 1125000.0,
            totalPrice: 11250000.0,
          ),
        ),
      );

      bloc.close();
    });

    test('FetchGoldPrice emits success states on repository resolution', () async {
      final repository = FakeGoldRepository(mockPrice: defaultMockPrice);
      final bloc = GoldCalculatorBloc(repository: repository);

      bloc.add(const FetchGoldPrice());

      // Should emit loading then success states
      expect(
        bloc.stream,
        emitsInOrder([
          const GoldCalculatorState(status: GoldCalculatorStatus.loading),
          GoldCalculatorState(
            status: GoldCalculatorStatus.success,
            goldPrice: defaultMockPrice,
            pricePerGram: 1500000.0,
            totalPrice: 0.0,
            isOffline: false,
          ),
        ]),
      );
    });

    test('FetchGoldPrice emits failure states on repository exception', () async {
      final repository = FakeGoldRepository(
        mockPrice: defaultMockPrice,
        shouldThrow: true,
      );
      final bloc = GoldCalculatorBloc(repository: repository);

      bloc.add(const FetchGoldPrice());

      expect(
        bloc.stream,
        emitsInOrder([
          const GoldCalculatorState(status: GoldCalculatorStatus.loading),
          const GoldCalculatorState(
            status: GoldCalculatorStatus.failure,
            errorMessage: "Fake connection failure",
          ),
        ]),
      );
    });
  });
}
