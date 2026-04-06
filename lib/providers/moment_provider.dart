import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/moment.dart';
import '../services/moment_repository.dart' hide debugPrint;

class MomentProvider extends ChangeNotifier {
  final MomentRepository _repository = MomentRepository();
  final Uuid _uuid = const Uuid();

  List<Moment> _moments = [];
  bool _isLoading = false;
  String? _error;

  List<Moment> get moments => _moments;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMoments() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _moments = await _repository.loadMoments();
      _moments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      _error = '加载笔记失败';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addMoment({
    required String content,
    List<File> imageFiles = const [],
    String? location,
    String? weather,
    double moodValue = 50,
    List<String> tags = const [],
    bool isPrivate = true,
    DateTime? createdAt,
  }) async {
    final momentId = _uuid.v4();
    final momentCreatedAt = createdAt ?? DateTime.now();

    final savedImagePaths = <String>[];
    for (final file in imageFiles) {
      try {
        final path = await _repository.saveImage(file, momentId);
        savedImagePaths.add(path);
      } catch (e) {
        debugPrint('保存图片失败: $e');
      }
    }

    final moment = Moment(
      id: momentId,
      content: content,
      images: savedImagePaths,
      location: location,
      weather: weather,
      moodValue: moodValue,
      tags: tags,
      createdAt: momentCreatedAt,
      isPrivate: isPrivate,
    );

    try {
      await _repository.addMoment(moment);
      _moments.insert(0, moment);
      _moments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    } catch (e) {
      _error = '保存笔记失败';
      notifyListeners();
    }
  }

  Future<void> deleteMoment(String id) async {
    try {
      final moment = _moments.firstWhere((m) => m.id == id);
      for (final imagePath in moment.images) {
        await _repository.deleteImage(imagePath);
      }
      await _repository.deleteMoment(id);
      _moments.removeWhere((m) => m.id == id);
      notifyListeners();
    } catch (e) {
      _error = '删除笔记失败';
      notifyListeners();
    }
  }

  Future<void> updateMoment({
    required String id,
    required String content,
    List<File>? newImageFiles,
    List<String>? imagesToDelete,
    String? location,
    String? weather,
    double moodValue = 50,
    List<String> tags = const [],
    bool isPrivate = true,
    DateTime? createdAt,
  }) async {
    try {
      final index = _moments.indexWhere((m) => m.id == id);
      if (index == -1) return;

      final existingMoment = _moments[index];
      final momentId = existingMoment.id;

      for (final imagePath in imagesToDelete ?? []) {
        await _repository.deleteImage(imagePath);
      }

      final remainingImages = existingMoment.images
          .where((img) => !(imagesToDelete ?? []).contains(img))
          .toList();

      final savedImagePaths = <String>[];
      if (newImageFiles != null && newImageFiles.isNotEmpty) {
        for (final file in newImageFiles) {
          try {
            final path = await _repository.saveImage(file, momentId);
            savedImagePaths.add(path);
          } catch (e) {
            debugPrint('保存图片失败: $e');
          }
        }
      }
      final allImages = [...remainingImages, ...savedImagePaths];

      final updatedMoment = Moment(
        id: existingMoment.id,
        content: content,
        images: allImages,
        location: location,
        weather: weather,
        moodValue: moodValue,
        tags: tags,
        createdAt: createdAt ?? existingMoment.createdAt,
        isPrivate: isPrivate,
      );

      await _repository.saveMoments(_moments.map((m) {
        return m.id == id ? updatedMoment : m;
      }).toList());

      _moments[index] = updatedMoment;
      _moments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      notifyListeners();
    } catch (e) {
      _error = '更新笔记失败';
      notifyListeners();
    }
  }

  List<Moment> getMomentsForDate(DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));
    return _moments.where((m) {
      return m.createdAt.isAfter(startOfDay.subtract(const Duration(seconds: 1))) &&
          m.createdAt.isBefore(endOfDay);
    }).toList();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<String?> exportBackup() async {
    try {
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-').split('.')[0];
      final defaultFileName = 'timemark_backup_$timestamp.json';

      final jsonData = Moment.encodeList(_moments);
      final bytes = utf8.encode(jsonData);

      // MIUI系统需要通过bytes参数传递数据
      String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: '选择备份保存位置',
        fileName: defaultFileName,
        type: FileType.custom,
        allowedExtensions: ['json'],
        bytes: bytes,
      );

      if (outputPath == null) {
        return null;
      }

      if (!outputPath.endsWith('.json')) {
        outputPath = '$outputPath.json';
      }

      return outputPath;
    } catch (e) {
      debugPrint('导出备份失败: $e');
      return null;
    }
  }

  Future<int?> importBackup([String? filePath]) async {
    try {
      String? selectedPath = filePath;

      if (selectedPath == null) {
        final result = await FilePicker.platform.pickFiles(
          type: FileType.custom,
          allowedExtensions: ['json'],
          allowMultiple: false,
        );

        if (result == null || result.files.isEmpty) {
          return 0;
        }

        selectedPath = result.files.single.path;
      }

      if (selectedPath == null) {
        return 0;
      }

      final file = File(selectedPath);
      final content = await file.readAsString();
      final importedMoments = Moment.decodeList(content);

      int importedCount = 0;
      for (final moment in importedMoments) {
        final exists = _moments.any((m) => m.id == moment.id);
        if (!exists) {
          await _repository.addMoment(moment);
          _moments.add(moment);
          importedCount++;
        }
      }

      if (importedCount > 0) {
        _moments.sort((a, b) => b.createdAt.compareTo(a.createdAt));
        notifyListeners();
      }

      return importedCount;
    } catch (e) {
      debugPrint('导入备份失败: $e');
      return null;
    }
  }
}
