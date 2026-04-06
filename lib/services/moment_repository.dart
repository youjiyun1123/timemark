import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/moment.dart';

class MomentRepository {
  static const String _momentsKey = 'moments_data';
  static const String _imagesDir = 'moment_images';
  static const String _recentLocationsKey = 'recent_locations';

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    _prefs ??= await SharedPreferences.getInstance();
    return _prefs!;
  }

  Future<Directory> get _imagesDirectory async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/$_imagesDir');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir;
  }

  Future<List<Moment>> loadMoments() async {
    try {
      final p = await prefs;
      final jsonString = p.getString(_momentsKey);
      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }
      return Moment.decodeList(jsonString);
    } catch (e) {
      debugPrint('加载笔记失败: $e');
      return [];
    }
  }

  Future<void> saveMoments(List<Moment> moments) async {
    try {
      final p = await prefs;
      await p.setString(_momentsKey, Moment.encodeList(moments));
    } catch (e) {
      debugPrint('保存笔记失败: $e');
    }
  }

  Future<void> addMoment(Moment moment) async {
    final moments = await loadMoments();
    moments.insert(0, moment);
    await saveMoments(moments);
  }

  Future<void> deleteMoment(String id) async {
    final moments = await loadMoments();
    moments.removeWhere((m) => m.id == id);
    await saveMoments(moments);
  }

  Future<List<Moment>> getMomentsByDate(DateTime date) async {
    final moments = await loadMoments();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return moments.where((m) {
      return m.createdAt.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
          m.createdAt.isBefore(endOfDay);
    }).toList();
  }

  Future<String> saveImage(File imageFile, String momentId) async {
    final imagesDir = await _imagesDirectory;
    final fileName = '${momentId}_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final savedFile = await imageFile.copy('${imagesDir.path}/$fileName');
    return savedFile.path;
  }

  Future<void> deleteImage(String imagePath) async {
    try {
      final file = File(imagePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      debugPrint('删除图片失败: $e');
    }
  }

  Future<List<String>> getRecentLocations() async {
    final p = await prefs;
    return p.getStringList(_recentLocationsKey) ?? [];
  }

  Future<void> addRecentLocation(String locationName) async {
    final p = await prefs;
    final locations = await getRecentLocations();

    locations.removeWhere((loc) => loc == locationName);
    locations.insert(0, locationName);
    if (locations.length > 10) {
      locations.removeRange(10, locations.length);
    }

    await p.setStringList(_recentLocationsKey, locations);
  }
}

void debugPrint(String message) {
  // ignore: avoid_print
  print(message);
}
