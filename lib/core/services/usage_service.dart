import 'package:shared_preferences/shared_preferences.dart';
import 'storage_services/storage_keys.dart';

class UsageService {
  static const String _premiumKey = 'is_premium_user'; // Matches HistoryRepositoryImpl
  static const int _maxFreeUsage = 2;

  Future<bool> isPremium() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_premiumKey) ?? false;
  }

  Future<int> getUsageCount() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(StorageKeys.usageCount) ?? 0;
  }

  Future<void> incrementUsageCount() async {
    final prefs = await SharedPreferences.getInstance();
    int currentCount = await getUsageCount();
    await prefs.setInt(StorageKeys.usageCount, currentCount + 1);
  }

  Future<bool> isLimitReached() async {
    if (await isPremium()) {
      return false;
    }
    int count = await getUsageCount();
    return count >= _maxFreeUsage;
  }
}
