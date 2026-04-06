import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/moment.dart';
import '../providers/moment_provider.dart';
import '../routes/app_routes.dart';
import 'detail_page.dart';
import 'explore_page.dart';
import 'stats_page.dart';
import 'profile_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late DateTime _selectedDate;
  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<MomentProvider>().loadMoments();
    });
  }

  int _getWeekIndex(DateTime date) {
    final selected = DateTime(date.year, date.month, date.day);
    final startOfWeek = selected.subtract(Duration(days: (selected.weekday - 1) % 7));
    final diff = selected.difference(startOfWeek).inDays;
    return diff.clamp(0, 6);
  }

  void _selectDayFromIndex(int index) {
    final today = DateTime.now();
    final selected = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day);
    final startOfWeek = selected.subtract(Duration(days: (selected.weekday - 1) % 7));
    setState(() {
      _selectedDate = startOfWeek.add(Duration(days: index));
    });
  }

  void _selectDayFromDate(DateTime date) {
    setState(() {
      _selectedDate = date;
    });
  }

  Future<void> _showExportDialog() async {
    final provider = context.read<MomentProvider>();

    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('备份管理'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('你可以将笔记导出为备份文件，以便在删除应用后恢复数据。'),
            const SizedBox(height: 16),
            Consumer<MomentProvider>(
              builder: (context, provider, _) => Text(
                '当前笔记数量: ${provider.moments.length} 篇',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _BackupActionButton(
                    icon: Icons.cloud_download_outlined,
                    label: '导出备份',
                    color: const Color(0xFF3B82F6),
                    onTap: () async {
                      Navigator.pop(context);
                      final path = await provider.exportBackup();
                      if (path != null && mounted) {
                        final fileName = path.split('/').last.split('\\').last;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('备份已保存: $fileName'),
                            backgroundColor: const Color(0xFF22C55E),
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _BackupActionButton(
                    icon: Icons.cloud_upload_outlined,
                    label: '恢复数据',
                    color: const Color(0xFF10B981),
                    onTap: () async {
                      Navigator.pop(context);
                      final result = await provider.importBackup();
                      if (mounted) {
                        if (result != null && result > 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('成功恢复 $result 篇笔记'),
                              backgroundColor: const Color(0xFF22C55E),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        } else if (result == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('没有需要恢复的笔记'),
                              backgroundColor: const Color(0xFF94A3B8),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('恢复失败，请检查文件格式'),
                              backgroundColor: const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          );
                        }
                      }
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: IndexedStack(
        index: _selectedNavIndex,
        children: [
          _buildHomeContent(),
          const ExplorePage(),
          const StatsPage(),
          const ProfilePage(),
        ],
      ),
      bottomNavigationBar: _BottomNavBar(
        currentIndex: _selectedNavIndex,
        onTap: (index) {
          setState(() {
            _selectedNavIndex = index;
          });
        },
      ),
    );
  }

  Widget _buildHomeContent() {
    return SafeArea(
      child: Stack(
        children: [
          Column(
            children: [
              const _StatusBar(),
              _Header(
                selectedDate: _selectedDate,
                onSearchTap: () {
                  Navigator.pushNamed(context, AppRoutes.search);
                },
                onExportTap: () => _showExportDialog(),
              ),
              _WeekCalendar(
                selectedIndex: _getWeekIndex(_selectedDate),
                selectedDate: _selectedDate,
                onDaySelected: _selectDayFromIndex,
                onCalendarTap: () => _showDatePicker(context),
              ),
              Expanded(
                child: Consumer<MomentProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF1E293B),
                        ),
                      );
                    }

                    final dayMoments = provider.getMomentsForDate(_selectedDate);

                    if (dayMoments.isEmpty) {
                      return _buildEmptyState();
                    }

                    return SingleChildScrollView(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            ...dayMoments.map((moment) => _buildMomentCard(moment)),
                            const SizedBox(height: 120),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 24,
            right: 24,
            child: _FloatingButton(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  AppRoutes.editor,
                  arguments: {'selectedDate': _selectedDate},
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.edit_note_outlined,
            size: 64,
            color: const Color(0xFFE2E8F0),
          ),
          const SizedBox(height: 16),
          const Text(
            '这一天还没有记录',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            '点击右下角按钮开始记录',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              color: Color(0xFFE2E8F0),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMomentCard(Moment moment) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetailPage(moment: moment),
          ),
        );
      },
      child: moment.hasImages
          ? (moment.hasLocation
              ? Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: _MomentCardImageText(
                    imagePath: moment.images.first,
                    content: moment.content,
                    location: moment.location ?? '',
                    time: moment.formattedTime,
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: _MomentCardImage(
                    imagePath: moment.images.first,
                    title: moment.content,
                    time: moment.formattedTime,
                    mood: moment.weather ?? '24°C',
                    moodIcon: _getMoodIcon(moment.moodValue),
                    likes: 0,
                    tag: moment.primaryTag,
                  ),
                ))
          : Padding(
              padding: const EdgeInsets.only(bottom: 32),
              child: _MomentCardQuote(
                quote: moment.content,
                time: moment.formattedTime,
                mood: moment.moodLabel,
                moodIcon: _getMoodIcon(moment.moodValue),
              ),
            ),
    );
  }

  IconData _getMoodIcon(double moodValue) {
    if (moodValue < 33) return Icons.sentiment_dissatisfied_outlined;
    if (moodValue < 66) return Icons.sentiment_neutral_outlined;
    return Icons.sentiment_satisfied_alt_outlined;
  }

  Future<void> _showDatePicker(BuildContext context) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final clampedInitial = _selectedDate.isAfter(today) ? today : (_selectedDate.isBefore(DateTime(2020)) ? today : _selectedDate);

    final date = await showDatePicker(
      context: context,
      initialDate: clampedInitial,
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
      _selectDayFromDate(date);
    }
  }
}

class _StatusBar extends StatefulWidget {
  const _StatusBar();

  @override
  State<_StatusBar> createState() => _StatusBarState();
}

class _StatusBarState extends State<_StatusBar> {
  late String _currentTime;
  late Timer _timer;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateTime();
    });
  }

  void _updateTime() {
    final now = DateTime.now();
    setState(() {
      _currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
      child: Text(
        _currentTime,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w300,
          color: Color(0xFF1E293B),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final DateTime selectedDate;
  final VoidCallback onSearchTap;
  final VoidCallback onExportTap;

  const _Header({
    required this.selectedDate,
    required this.onSearchTap,
    required this.onExportTap,
  });

  @override
  Widget build(BuildContext context) {
    final year = selectedDate.year;
    final months = ['January', 'February', 'March', 'April', 'May', 'June',
                    'July', 'August', 'September', 'October', 'November', 'December'];
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    String chineseYear = '';
    final digits = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
    for (var i = 0; i < year.toString().length; i++) {
      chineseYear += digits[int.parse(year.toString()[i])];
    }

    final month = months[selectedDate.month - 1];
    final weekday = weekdays[selectedDate.weekday - 1];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                chineseYear,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF1E293B),
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$month ${selectedDate.day.toString().padLeft(2, '0')} / $weekday'
                    .toUpperCase(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: onExportTap,
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.backup_outlined,
                    size: 24,
                    color: Color(0xFF94A3B8),
                  ),
                ),
              ),
              GestureDetector(
                onTap: onSearchTap,
                child: const Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Icon(
                    Icons.search,
                    size: 24,
                    color: Color(0xFF94A3B8),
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

class _WeekCalendar extends StatelessWidget {
  final int selectedIndex;
  final DateTime selectedDate;
  final ValueChanged<int> onDaySelected;
  final VoidCallback onCalendarTap;

  const _WeekCalendar({
    required this.selectedIndex,
    required this.selectedDate,
    required this.onDaySelected,
    required this.onCalendarTap,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final selected = DateTime(selectedDate.year, selectedDate.month, selectedDate.day);
    final startOfWeek = selected.subtract(Duration(days: (selected.weekday - 1) % 7));

    final days = List.generate(7, (i) {
      final date = startOfWeek.add(Duration(days: i));
      return <String, dynamic>{
        'day': date.day.toString(),
        'weekday': ['日', '一', '二', '三', '四', '五', '六'][date.weekday % 7],
        'month': date.month.toString(),
        'date': date,
        'isToday': date.isAtSameMomentAs(today),
      };
    });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            GestureDetector(
              onTap: onCalendarTap,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B).withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.calendar_month_outlined,
                  size: 20,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: List.generate(7, (index) {
                  final isSelected = index == selectedIndex;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => onDaySelected(index),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        transform: Matrix4.identity()..scale(isSelected ? 1.1 : 1.0),
                        child: Column(
                          children: [
                            Text(
                              days[index]['month']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w300,
                                color: isSelected
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? const Color(0xFF1E293B)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                days[index]['weekday']?.toString() ?? '',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: isSelected
                                      ? FontWeight.w400
                                      : FontWeight.w300,
                                  color: isSelected
                                      ? Colors.white
                                      : const Color(0xFF94A3B8),
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              days[index]['day']?.toString() ?? '',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w300,
                                color: isSelected
                                    ? const Color(0xFFE2E8F0)
                                    : const Color(0xFF94A3B8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MomentCardImage extends StatelessWidget {
  final String imagePath;
  final String title;
  final String time;
  final String mood;
  final IconData moodIcon;
  final int likes;
  final String tag;

  const _MomentCardImage({
    required this.imagePath,
    required this.title,
    required this.time,
    required this.mood,
    required this.moodIcon,
    required this.likes,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Container(
                  color: const Color(0xFFF1F5F9),
                  child: Image.file(
                    File(imagePath),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFF1F5F9),
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            Positioned(
              top: 16,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(moodIcon, size: 14, color: const Color(0xFFFB923C)),
                    const SizedBox(width: 4),
                    Text(
                      mood,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w300,
            color: Color(0xFF1E293B),
            height: 1.5,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              time,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
                letterSpacing: 1,
              ),
            ),
            const SizedBox(width: 16),
            Icon(
              Icons.favorite_border,
              size: 12,
              color: const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 4),
            Text(
              likes.toString(),
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
              ),
            ),
            const SizedBox(width: 16),
            Text(
              tag,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: Color(0xFF64748B),
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MomentCardQuote extends StatelessWidget {
  final String quote;
  final String time;
  final String mood;
  final IconData moodIcon;

  const _MomentCardQuote({
    required this.quote,
    required this.time,
    required this.mood,
    required this.moodIcon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFF1F5F9)),
            borderRadius: BorderRadius.circular(24),
            color: const Color(0xFFFAFAFA).withOpacity(0.5),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.format_quote,
                size: 32,
                color: const Color(0xFFE2E8F0),
              ),
              const SizedBox(height: 16),
              Text(
                quote,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF64748B),
                  height: 1.8,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              Text(
                time,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                moodIcon,
                size: 14,
                color: const Color(0xFF60A5FA),
              ),
              const SizedBox(width: 4),
              Text(
                mood,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MomentCardImageText extends StatelessWidget {
  final String imagePath;
  final String content;
  final String location;
  final String time;

  const _MomentCardImageText({
    required this.imagePath,
    required this.content,
    required this.location,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: Container(
                color: const Color(0xFFF1F5F9),
                child: Image.file(
                  File(imagePath),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFF1F5F9),
                      child: const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 32,
                          color: Color(0xFFCBD5E1),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  content,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF1E293B),
                    height: 1.6,
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 12,
                      color: Color(0xFF94A3B8),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingButton extends StatelessWidget {
  final VoidCallback onTap;

  const _FloatingButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 56,
        height: 56,
        decoration: BoxDecoration(
          color: const Color(0xFF1E293B),
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF1E293B).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: const Icon(
          Icons.add,
          size: 32,
          color: Colors.white,
        ),
      ),
    );
  }
}

class _BottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int>? onTap;

  const _BottomNavBar({required this.currentIndex, this.onTap});

  @override
  Widget build(BuildContext context) {
    final items = [
      {'icon': Icons.home_outlined, 'filledIcon': Icons.home, 'label': '首页'},
      {'icon': Icons.explore_outlined, 'filledIcon': Icons.explore, 'label': '发现'},
      {'icon': Icons.bar_chart_outlined, 'filledIcon': Icons.bar_chart, 'label': '统计'},
      {'icon': Icons.person_outline, 'filledIcon': Icons.person, 'label': '我的'},
    ];

    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Container(
      padding: EdgeInsets.only(bottom: bottomPadding > 0 ? bottomPadding - 8 : 0),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        border: const Border(
          top: BorderSide(color: Color(0xFFF8FAFC)),
        ),
      ),
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(items.length, (index) {
          final isSelected = index == currentIndex;
          final item = items[index];
          return GestureDetector(
            onTap: () {
              // ignore: avoid_print
              print('底部导航: ${items[index]['label']}');
              onTap?.call(index);
            },
            behavior: HitTestBehavior.opaque,
            child: SizedBox(
              width: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isSelected ? item['filledIcon'] as IconData : item['icon'] as IconData,
                    size: 24,
                    color: isSelected
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFCBD5E1),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item['label'] as String,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.w400 : FontWeight.w300,
                      color: isSelected
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
        ),
      ),
    );
  }
}

class _BackupActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _BackupActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 28, color: color),
              const SizedBox(height: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
