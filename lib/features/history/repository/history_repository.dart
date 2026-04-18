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
    
    final index = currentList.indexWhere((item) => item.id == history.id);
    if (index != -1) {
      currentList[index] = history;
    } else {
      currentList.add(history);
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
