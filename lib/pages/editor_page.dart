import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:provider/provider.dart';
import '../models/moment.dart';
import '../providers/moment_provider.dart';
import '../services/moment_repository.dart';

class EditorPage extends StatefulWidget {
  final DateTime? selectedDate;
  final Moment? editMoment;

  const EditorPage({super.key, this.selectedDate, this.editMoment});

  @override
  State<EditorPage> createState() => _EditorPageState();
}

class _EditorPageState extends State<EditorPage> {
  final TextEditingController _contentController = TextEditingController();
  double _moodValue = 80;
  bool _isPrivate = true;
  final List<String> _tags = ['#春天'];
  final List<File> _selectedImages = [];
  final List<String> _existingImages = [];
  final ImagePicker _imagePicker = ImagePicker();
  String? _selectedLocation;
  bool _isPublishing = false;
  Timer? _locationTimer;
  late DateTime _selectedDate;
  bool get _isEditMode => widget.editMoment != null;
  List<String> _imagesToDelete = [];

  final List<String> _moodLabels = ['极其低落', '有些忧郁', '平淡如水', '心情不错', '格外愉悦', '惊喜万分'];

  @override
  void initState() {
    super.initState();
    if (_isEditMode) {
      final moment = widget.editMoment!;
      _contentController.text = moment.content;
      _moodValue = moment.moodValue;
      _isPrivate = moment.isPrivate;
      _tags.clear();
      _tags.addAll(moment.tags.isNotEmpty ? moment.tags : ['#日常']);
      _selectedLocation = moment.location;
      _selectedDate = moment.createdAt;
      _existingImages.addAll(moment.images);
    } else {
      _contentController.text = '四月的第一天，春风不燥，微风正好。';
      final now = DateTime.now();
      if (widget.selectedDate != null) {
        _selectedDate = DateTime(
          widget.selectedDate!.year,
          widget.selectedDate!.month,
          widget.selectedDate!.day,
          now.hour,
          now.minute,
        );
      } else {
        _selectedDate = now;
      }
    }
  }

  @override
  void dispose() {
    _contentController.dispose();
    _locationTimer?.cancel();
    super.dispose();
  }

  String get _currentMoodLabel {
    final index = (_moodValue / 20).floor().clamp(0, 5);
    return _moodLabels[index];
  }

  String get _formattedDate {
    return '${_selectedDate.year}.${_selectedDate.month.toString().padLeft(2, '0')}.${_selectedDate.day.toString().padLeft(2, '0')}';
  }

  Future<void> _showDatePicker() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isAfter(today) ? today : _selectedDate,
      firstDate: DateTime(2020),
      lastDate: today,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1E293B),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF1E293B),
            ),
          ),
          child: child!,
        );
      },
    );
    if (date != null) {
      setState(() {
        if (_isEditMode) {
          _selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            _selectedDate.hour,
            _selectedDate.minute,
          );
        } else {
          _selectedDate = DateTime(
            date.year,
            date.month,
            date.day,
            now.hour,
            now.minute,
          );
        }
      });
    }
  }

  Future<void> _handleTakePhoto() async {
    try {
      final XFile? photo = await _imagePicker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (photo != null) {
        setState(() {
          _selectedImages.add(File(photo.path));
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('无法访问相机: ${e.message}'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Future<void> _handlePickFromGallery() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
        maxWidth: 1920,
      );
      if (image != null) {
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('无法访问相册: ${e.message}'),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  void _resetLocationFlag() {
    _locationTimer?.cancel();
    _locationTimer = null;
  }

  Future<void> _handleGetCurrentLocation() async {
    // 防止重复点击
    if (_locationTimer != null) return;
    _locationTimer = Timer(const Duration(seconds: 5), _resetLocationFlag);

    try {
      // 检查定位服务是否开启
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('请开启手机定位服务'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
            );
        }
        return;
      }

      // 检查并请求权限
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('定位权限被拒绝，请在设置中开启'),
                backgroundColor: Colors.red,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
              ),
            );
          }
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('定位权限被永久拒绝，请在系统设置中开启'),
              backgroundColor: Colors.red,
              behavior: SnackBarBehavior.floating,
              action: SnackBarAction(
                label: '去设置',
                textColor: Colors.white,
                onPressed: () {
                  Geolocator.openAppSettings();
                },
              ),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
        return;
      }

      // 显示加载提示
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                ),
                SizedBox(width: 12),
                Text('正在获取位置...'),
              ],
            ),
            backgroundColor: Color(0xFF1E293B),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
      }

      // 使用更宽松的设置获取位置，添加后备方案
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
        ).timeout(
          const Duration(seconds: 15),
          onTimeout: () {
            throw TimeoutException('定位超时，请检查网络和定位设置');
          },
        );
      } catch (e) {
        // 如果GPS定位超时，尝试获取最后已知位置
        try {
          position = await Geolocator.getLastKnownPosition().timeout(
            const Duration(seconds: 5),
          );
        } catch (_) {
          position = null;
        }
        if (position == null && mounted) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('无法获取位置，请检查定位设置'),
              backgroundColor: Colors.orange,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
          );
          return;
        }
      }

      if (position == null) return;

      // 根据坐标获取地址
      final placemarks = await placemarkFromCoordinates(
        position.latitude,
        position.longitude,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () => <Placemark>[],
      );

      // 构建详细地址
      String locationName = '未知位置';
      if (placemarks.isNotEmpty) {
        final place = placemarks.first;
        final parts = <String>[];

        // 按优先级组合：省 → 市 → 区/县 → 街道/镇 → 具体地址
        if (place.administrativeArea?.isNotEmpty == true) {
          parts.add(place.administrativeArea!);
        }
        if (place.locality?.isNotEmpty == true && !parts.contains(place.locality)) {
          parts.add(place.locality!);
        }
        if (place.subAdministrativeArea?.isNotEmpty == true && !parts.contains(place.subAdministrativeArea)) {
          parts.add(place.subAdministrativeArea!);
        }
        if (place.thoroughfare?.isNotEmpty == true) {
          parts.add(place.thoroughfare!);
        }
        if (place.subThoroughfare?.isNotEmpty == true) {
          parts.add(place.subThoroughfare!);
        }

        if (parts.isNotEmpty) {
          locationName = parts.join('');
        }

        // 如果还是空的，尝试使用 name 字段
        if (locationName.isEmpty && place.name?.isNotEmpty == true) {
          locationName = place.name!;
        }
      }

      final savedLocation = locationName.isNotEmpty ? locationName : '未知位置';
      setState(() {
        _selectedLocation = savedLocation;
      });

      // 保存到历史位置
      final repo = MomentRepository();
      await repo.addRecentLocation(savedLocation);

      // 关闭加载提示
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已获取位置: $_selectedLocation'),
            backgroundColor: const Color(0xFF1E293B),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } on TimeoutException {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('定位超时，请检查定位设置或网络'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
          ),
        );
      }
    } on PlatformException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('定位失败: ${e.message}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).hideCurrentSnackBar();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('定位失败: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } finally {
      _resetLocationFlag();
    }
  }

  void _handleDelete() {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('确认删除'),
        content: const Text('确定要删除这篇记录吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(dialogContext);
              final provider = context.read<MomentProvider>();
              await provider.deleteMoment(widget.editMoment!.id);
              if (mounted) {
                Navigator.pop(context);
                Navigator.pop(context);
              }
            },
            child: Text('删除', style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  void _handlePublish() async {
    if (_isPublishing) return;

    final content = _contentController.text.trim();
    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('请输入内容'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
        ),
      );
      return;
    }

    setState(() {
      _isPublishing = true;
    });

    try {
      final provider = context.read<MomentProvider>();
      final repo = MomentRepository();

      if (_isEditMode) {
        await provider.updateMoment(
          id: widget.editMoment!.id,
          content: content,
          newImageFiles: _selectedImages,
          imagesToDelete: _imagesToDelete,
          location: _selectedLocation,
          weather: '晴朗 / 24°C',
          moodValue: _moodValue,
          tags: _tags,
          isPrivate: _isPrivate,
          createdAt: _selectedDate,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('记录已更新'),
              backgroundColor: const Color(0xFF1E293B),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
          Navigator.pop(context);
        }
      } else {
        await provider.addMoment(
          content: content,
          imageFiles: _selectedImages,
          location: _selectedLocation,
          weather: '晴朗 / 24°C',
          moodValue: _moodValue,
          tags: _tags,
          isPrivate: _isPrivate,
          createdAt: _selectedDate,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('记录已发布'),
              backgroundColor: const Color(0xFF1E293B),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
          Navigator.pop(context);
        }
      }
    } finally {
      if (mounted) {
        setState(() {
          _isPublishing = false;
        });
      }
    }
  }

  void _handleAddImage() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => _ImagePickerSheet(
        onCameraTap: () {
          Navigator.pop(context);
          _handleTakePhoto();
        },
        onGalleryTap: () {
          Navigator.pop(context);
          _handlePickFromGallery();
        },
      ),
    );
  }

  void _handleAddLocation() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => _LocationPickerSheet(
        selectedLocation: _selectedLocation,
        onLocationSelected: (location) {
          setState(() {
            _selectedLocation = location;
          });
        },
        onDismissRequest: () {
          Navigator.pop(ctx);
        },
        onGetCurrentLocation: () {
          Navigator.pop(ctx);
          _handleGetCurrentLocation();
        },
      ),
    );
  }

  void _handleAddTag() {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          '添加标签',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w400,
            color: Color(0xFF1E293B),
          ),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w300,
            color: Color(0xFF334155),
          ),
          decoration: InputDecoration(
            hintText: '输入标签名称',
            hintStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Color(0xFF94A3B8),
            ),
            prefixText: '#',
            prefixStyle: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Color(0xFF94A3B8),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFF1F5F9)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF94A3B8)),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              '取消',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                setState(() {
                  _tags.add('#${controller.text}');
                });
              }
              Navigator.pop(context);
            },
            child: const Text(
              '确定',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 顶部操作栏
            _TopBar(
              onClose: () => Navigator.pop(context),
              onPublish: _handlePublish,
              onDelete: _isEditMode ? _handleDelete : null,
              isPublishing: _isPublishing,
              isEditMode: _isEditMode,
            ),
            // 主内容区
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 16),
                    // 日期与天气
                    _DateWeatherInfo(
                      dateStr: _formattedDate,
                      onDateTap: _showDatePicker,
                    ),
                    const SizedBox(height: 32),
                    // 媒体上传区
                    _MediaUploader(
                      newImages: _selectedImages,
                      existingImages: _existingImages,
                      onAddTap: _handleAddImage,
                      onRemoveNewImage: (index) {
                        setState(() {
                          _selectedImages.removeAt(index);
                        });
                      },
                      onRemoveExistingImage: (index) {
                        setState(() {
                          _imagesToDelete.add(_existingImages[index]);
                          _existingImages.removeAt(index);
                        });
                      },
                    ),
                    const SizedBox(height: 32),
                    // 文本编辑
                    TextField(
                      controller: _contentController,
                      maxLines: null,
                      minLines: 5,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF1E293B),
                        height: 1.6,
                      ),
                      decoration: const InputDecoration(
                        hintText: '此刻的心情是...',
                        hintStyle: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFFE2E8F0),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    const SizedBox(height: 48),
                    // 心情选择滑动条
                    _MoodSlider(
                      value: _moodValue,
                      label: _currentMoodLabel,
                      onChanged: (value) {
                        setState(() {
                          _moodValue = value;
                        });
                      },
                    ),
                    const SizedBox(height: 32),
                    // 地点与标签
                    _LocationTagSection(
                      tags: _tags,
                      selectedLocation: _selectedLocation,
                      onLocationTap: _handleAddLocation,
                      onTagTap: _handleAddTag,
                      onRemoveTag: (index) {
                        setState(() {
                          _tags.removeAt(index);
                        });
                      },
                    ),
                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),
            // 隐私设置
            _PrivacySetting(
              isPrivate: _isPrivate,
              onChanged: (value) {
                setState(() {
                  _isPrivate = value;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final VoidCallback onClose;
  final VoidCallback onPublish;
  final VoidCallback? onDelete;
  final bool isPublishing;
  final bool isEditMode;

  const _TopBar({
    required this.onClose,
    required this.onPublish,
    this.onDelete,
    this.isPublishing = false,
    this.isEditMode = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: onClose,
            child: const Padding(
              padding: EdgeInsets.all(8.0),
              child: Icon(
                Icons.close,
                size: 24,
                color: Color(0xFF94A3B8),
              ),
            ),
          ),
          Row(
            children: [
              if (isEditMode && onDelete != null)
                GestureDetector(
                  onTap: onDelete,
                  child: const Padding(
                    padding: EdgeInsets.only(right: 12),
                    child: Icon(
                      Icons.delete_outline,
                      size: 24,
                      color: Color(0xFFEF4444),
                    ),
                  ),
                ),
              GestureDetector(
                onTap: isPublishing ? null : onPublish,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFF475569), Color(0xFF1E293B)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1E293B).withOpacity(0.2),
                        blurRadius: 15,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: isPublishing
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          isEditMode ? '保存修改' : '发布记录',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DateWeatherInfo extends StatelessWidget {
  final String dateStr;
  final VoidCallback onDateTap;

  const _DateWeatherInfo({
    required this.dateStr,
    required this.onDateTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        GestureDetector(
          onTap: onDateTap,
          behavior: HitTestBehavior.opaque,
          child: const Icon(
            Icons.calendar_today_outlined,
            size: 14,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(width: 8),
        GestureDetector(
          onTap: onDateTap,
          behavior: HitTestBehavior.opaque,
          child: Text(
            dateStr,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: Color(0xFF94A3B8),
              letterSpacing: 1,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Container(
          width: 1,
          height: 12,
          color: const Color(0xFFF1F5F9),
        ),
        const SizedBox(width: 16),
        const Icon(
          Icons.cloud_outlined,
          size: 14,
          color: Color(0xFF94A3B8),
        ),
        const SizedBox(width: 8),
        const Text(
          '晴朗 / 24°C',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w300,
            color: Color(0xFF94A3B8),
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _MediaUploader extends StatelessWidget {
  final List<File> newImages;
  final List<String> existingImages;
  final VoidCallback onAddTap;
  final ValueChanged<int> onRemoveNewImage;
  final ValueChanged<int> onRemoveExistingImage;

  const _MediaUploader({
    required this.newImages,
    required this.existingImages,
    required this.onAddTap,
    required this.onRemoveNewImage,
    required this.onRemoveExistingImage,
  });

  @override
  Widget build(BuildContext context) {
    final totalImages = existingImages.length + newImages.length;
    return SizedBox(
      height: 96,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          // 添加按钮
          GestureDetector(
            onTap: onAddTap,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFF1F5F9),
                  width: 2,
                  style: BorderStyle.solid,
                ),
              ),
              child: const Icon(
                Icons.add_photo_alternate_outlined,
                size: 32,
                color: Color(0xFFE2E8F0),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // 已存在图片
          ...List.generate(existingImages.length, (index) {
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: const Color(0xFFF1F5F9),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        File(existingImages[index]),
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 32,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => onRemoveExistingImage(index),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          // 新添加的图片
          ...List.generate(newImages.length, (index) {
            final actualIndex = existingImages.length + index;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Stack(
                children: [
                  Container(
                    width: 96,
                    height: 96,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      color: const Color(0xFFF1F5F9),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: Image.file(
                        newImages[index],
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: const Color(0xFFF1F5F9),
                            child: const Center(
                              child: Icon(
                                Icons.broken_image_outlined,
                                size: 32,
                                color: Color(0xFFCBD5E1),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => onRemoveNewImage(index),
                      child: Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          size: 16,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _MoodSlider extends StatelessWidget {
  final double value;
  final String label;
  final ValueChanged<double> onChanged;

  const _MoodSlider({
    required this.value,
    required this.label,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC).withOpacity(0.5),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                '此刻心情指数',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 2,
                ),
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                  color: const Color(0xFF1E293B).withOpacity(0.5 + (value / 100) * 0.5),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SliderTheme(
            data: SliderThemeData(
              trackHeight: 4,
              activeTrackColor: _getTrackColor(value),
              inactiveTrackColor: const Color(0xFFE2E8F0),
              thumbColor: Colors.white,
              overlayColor: const Color(0xFF1E293B).withOpacity(0.1),
              thumbShape: const _MoodThumbShape(),
              trackShape: const _GradientTrackShape(),
            ),
            child: Slider(
              value: value,
              min: 1,
              max: 100,
              onChanged: onChanged,
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '沮丧',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFE2E8F0),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '平静',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFE2E8F0),
                  letterSpacing: 0.5,
                ),
              ),
              Text(
                '狂喜',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFE2E8F0),
                  letterSpacing: 0.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getTrackColor(double value) {
    if (value < 33) {
      return const Color(0xFF60A5FA);
    } else if (value < 66) {
      return const Color(0xFFFACC15);
    } else {
      return const Color(0xFFF87171);
    }
  }
}

class _MoodThumbShape extends SliderComponentShape {
  const _MoodThumbShape();

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return const Size(24, 24);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final canvas = context.canvas;
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = const Color(0xFF1E293B)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    canvas.drawCircle(center, 12, paint);
    canvas.drawCircle(center, 12, borderPaint);
  }
}

class _GradientTrackShape extends SliderTrackShape {
  const _GradientTrackShape();

  @override
  Rect getPreferredRect({
    required RenderBox parentBox,
    Offset offset = Offset.zero,
    required SliderThemeData sliderTheme,
    bool isEnabled = false,
    bool isDiscrete = false,
  }) {
    final trackHeight = sliderTheme.trackHeight ?? 4;
    final trackLeft = offset.dx + 12;
    final trackTop = offset.dy + (parentBox.size.height - trackHeight) / 2;
    final trackWidth = parentBox.size.width - 24;
    return Rect.fromLTWH(trackLeft, trackTop, trackWidth, trackHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset offset, {
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required Animation<double> enableAnimation,
    required TextDirection textDirection,
    required Offset thumbCenter,
    Offset? secondaryOffset,
    bool isDiscrete = false,
    bool isEnabled = false,
  }) {
    final canvas = context.canvas;
    final rect = getPreferredRect(
      parentBox: parentBox,
      offset: offset,
      sliderTheme: sliderTheme,
    );

    final gradient = LinearGradient(
      colors: const [
        Color(0xFF60A5FA),
        Color(0xFFFACC15),
        Color(0xFFF87171),
      ],
    );

    final paint = Paint()
      ..shader = gradient.createShader(rect)
      ..style = PaintingStyle.fill;

    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(2));
    canvas.drawRRect(rrect, paint);
  }
}

class _LocationTagSection extends StatelessWidget {
  final List<String> tags;
  final String? selectedLocation;
  final VoidCallback onLocationTap;
  final VoidCallback onTagTap;
  final ValueChanged<int> onRemoveTag;

  const _LocationTagSection({
    required this.tags,
    required this.selectedLocation,
    required this.onLocationTap,
    required this.onTagTap,
    required this.onRemoveTag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 地点
        GestureDetector(
          onTap: onLocationTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF8FAFC)),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    selectedLocation ?? '你在哪里？',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      color: selectedLocation != null
                          ? const Color(0xFF1E293B)
                          : const Color(0xFF94A3B8),
                    ),
                  ),
                ),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Color(0xFFE2E8F0),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        // 标签
        GestureDetector(
          onTap: onTagTap,
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: Color(0xFFF8FAFC)),
              ),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.tag,
                  size: 20,
                  color: Color(0xFF94A3B8),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    '添加标签',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w300,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ),
                if (tags.isNotEmpty)
                  Wrap(
                    spacing: 8,
                    children: tags.asMap().entries.map((entry) {
                      return GestureDetector(
                        onTap: () => onRemoveTag(entry.key),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            entry.value,
                            style: const TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w300,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.chevron_right,
                  size: 20,
                  color: Color(0xFFE2E8F0),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PrivacySetting extends StatelessWidget {
  final bool isPrivate;
  final ValueChanged<bool> onChanged;

  const _PrivacySetting({
    required this.isPrivate,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          const Icon(
            Icons.visibility_outlined,
            size: 18,
            color: Color(0xFF94A3B8),
          ),
          const SizedBox(width: 8),
          const Text(
            '仅自己可见',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: Color(0xFF94A3B8),
              letterSpacing: 2,
            ),
          ),
          const Spacer(),
          GestureDetector(
            onTap: () => onChanged(!isPrivate),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 40,
              height: 20,
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(
                color: isPrivate ? const Color(0xFFF1F5F9) : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
              ),
              child: AnimatedAlign(
                duration: const Duration(milliseconds: 200),
                alignment: isPrivate ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImagePickerSheet extends StatelessWidget {
  final VoidCallback onCameraTap;
  final VoidCallback onGalleryTap;

  const _ImagePickerSheet({
    required this.onCameraTap,
    required this.onGalleryTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            '选择图片来源',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w400,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _PickerOption(
                icon: Icons.camera_alt_outlined,
                label: '拍照',
                onTap: onCameraTap,
              ),
              _PickerOption(
                icon: Icons.photo_library_outlined,
                label: '相册',
                onTap: onGalleryTap,
              ),
            ],
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _PickerOption extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _PickerOption({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(32),
              border: Border.all(color: const Color(0xFFF1F5F9)),
            ),
            child: Icon(
              icon,
              size: 28,
              color: const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPickerSheet extends StatefulWidget {
  final String? selectedLocation;
  final ValueChanged<String> onLocationSelected;
  final VoidCallback onGetCurrentLocation;
  final VoidCallback onDismissRequest;

  const _LocationPickerSheet({
    required this.selectedLocation,
    required this.onLocationSelected,
    required this.onGetCurrentLocation,
    required this.onDismissRequest,
  });

  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  List<String> _recentLocations = [];
  final MomentRepository _repository = MomentRepository();

  @override
  void initState() {
    super.initState();
    _loadRecentLocations();
  }

  Future<void> _loadRecentLocations() async {
    final locations = await _repository.getRecentLocations();
    if (mounted) {
      setState(() {
        _recentLocations = locations;
      });
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFE2E8F0),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              '选择位置',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 16),
            // 获取当前位置按钮
            GestureDetector(
              onTap: widget.onGetCurrentLocation,
              behavior: HitTestBehavior.opaque,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF1F5F9)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.my_location, size: 20, color: Color(0xFF64748B)),
                    SizedBox(width: 12),
                    Text(
                      '获取当前位置',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // 搜索框
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.search, size: 20, color: Color(0xFF94A3B8)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF334155),
                      ),
                      decoration: const InputDecoration(
                        hintText: '搜索地点',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF94A3B8),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            if (_recentLocations.isNotEmpty) ...[
              const Text(
                '最近使用',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _recentLocations.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final location = _recentLocations[index];
                    final isSelected = widget.selectedLocation == location;
                    return GestureDetector(
                      onTap: () async {
                        widget.onLocationSelected(location);
                        final repo = MomentRepository();
                        await repo.addRecentLocation(location);
                        if (mounted) Navigator.pop(context);
                      },
                      behavior: HitTestBehavior.opaque,
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isSelected ? const Color(0xFFF8FAFC) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: const Color(0xFFF8FAFC),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Icon(
                                Icons.location_on_outlined,
                                size: 20,
                                color: Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    location,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    '历史位置',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w300,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (isSelected)
                              const Icon(
                                Icons.check_circle,
                                size: 20,
                                color: Color(0xFF1E293B),
                              ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
