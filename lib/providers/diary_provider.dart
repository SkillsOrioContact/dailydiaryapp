import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/diary_entry.dart';
import '../database/database_helper.dart';

class DiaryEntriesNotifier extends StateNotifier<List<DiaryEntry>> {
  DiaryEntriesNotifier() : super([]) {
    refreshEntries();
  }

  Future<void> refreshEntries() async {
    state = await DatabaseHelper.instance.readAllEntries();
  }

  Future<void> addEntry(DiaryEntry entry) async {
    await DatabaseHelper.instance.create(entry);
    await refreshEntries();
  }

  Future<void> updateEntry(DiaryEntry entry) async {
    await DatabaseHelper.instance.update(entry);
    await refreshEntries();
  }

  Future<void> deleteEntry(String id) async {
    await DatabaseHelper.instance.delete(id);
    await refreshEntries();
  }
}

final diaryEntriesProvider = StateNotifierProvider<DiaryEntriesNotifier, List<DiaryEntry>>((ref) {
  return DiaryEntriesNotifier();
});
