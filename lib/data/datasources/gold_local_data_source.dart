import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/gold_price_model.dart';

abstract class GoldLocalDataSource {
  Future<GoldPriceModel> getLastGoldPrice();
  Future<void> cacheGoldPrice(GoldPriceModel goldPriceToCache);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = "No cached data found."]);
  
  @override
  String toString() => 'CacheException: $message';
}

class GoldLocalDataSourceImpl implements GoldLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const cachedGoldPriceKey = 'CACHED_GOLD_PRICE';

  GoldLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<GoldPriceModel> getLastGoldPrice() async {
    final jsonString = sharedPreferences.getString(cachedGoldPriceKey);
    if (jsonString != null) {
      try {
        final Map<String, dynamic> jsonMap = json.decode(jsonString);
        return GoldPriceModel.fromJson(jsonMap);
      } catch (e) {
        throw CacheException("Failed to parse cached gold price.");
      }
    } else {
      throw CacheException();
    }
  }

  @override
  Future<void> cacheGoldPrice(GoldPriceModel goldPriceToCache) async {
    final jsonString = json.encode(goldPriceToCache.toJson());
    await sharedPreferences.setString(cachedGoldPriceKey, jsonString);
  }
}
