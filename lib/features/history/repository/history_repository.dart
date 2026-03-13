import 'package:shared_preferences/shared_preferences.dart';
import '../models/meeting_history_model.dart';

abstract class HistoryRepository {
  Future<List<MeetingHistoryModel>> getAllHistory();
  Future<void> saveHistory(MeetingHistoryModel history);
  Future<void> deleteHistory(String id);
}

class HistoryRepositoryImpl implements HistoryRepository {
  static const String _storageKey = 'meeting_history_list';
  static const String _premiumKey = 'is_premium_user';

  Future<bool> isPremium() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_premiumKey) ?? false;
  }

  @override
  Future<List<MeetingHistoryModel>> getAllHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? historyJsonList = prefs.getStringList(_storageKey);
    
    if (historyJsonList == null) return [];
    
    return historyJsonList
        .map((json) => MeetingHistoryModel.fromJson(json))
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Future<void> saveHistory(MeetingHistoryModel history) async {
    final prefs = await SharedPreferences.getInstance();
    final List<MeetingHistoryModel> currentList = await getAllHistory();
    
    final bool premium = await isPremium();
    
    // Check if free user is trying to save more than 1 item
    if (!premium && currentList.length >= 1) {
      // If the item already exists, we can update it, but not add new ones
      final index = currentList.indexWhere((item) => item.id == history.id);
      if (index == -1) {
        // Here we could throw an exception or just ignore the save.
        // For now, let's keep the most recent one by replacing the old one if it's a new entry?
        // Or strictly block it. User said "saving 1 for free", usually means total capacity.
        // Let's replace the existing one to keep only 1 most recent for free users.
        currentList.clear();
        currentList.add(history);
      } else {
        currentList[index] = history;
      }
    } else {
      final index = currentList.indexWhere((item) => item.id == history.id);
      if (index != -1) {
        currentList[index] = history;
      } else {
        currentList.add(history);
      }
    }
    
    final List<String> historyJsonList = currentList.map((item) => item.toJson()).toList();
    await prefs.setStringList(_storageKey, historyJsonList);
  }

  @override
  Future<void> deleteHistory(String id) async {
    final prefs = await SharedPreferences.getInstance();
    final List<MeetingHistoryModel> currentList = await getAllHistory();
    
    currentList.removeWhere((item) => item.id == id);
    
    final List<String> historyJsonList = currentList.map((item) => item.toJson()).toList();
    await prefs.setStringList(_storageKey, historyJsonList);
  }
}
