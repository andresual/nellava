import 'package:equatable/equatable.dart';

abstract class GoldCalculatorEvent extends Equatable {
  const GoldCalculatorEvent();

  @override
  List<Object?> get props => [];
}

class FetchGoldPrice extends GoldCalculatorEvent {
  const FetchGoldPrice();
}

class WeightChanged extends GoldCalculatorEvent {
  final String weightInput;

  const WeightChanged(this.weightInput);

  @override
  List<Object?> get props => [weightInput];
}

class KaratChanged extends GoldCalculatorEvent {
  final int karat;

  const KaratChanged(this.karat);

  @override
  List<Object?> get props => [karat];
}
