import 'package:flutter/material.dart';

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
  int _selectedDayIndex = 3;
  int _selectedNavIndex = 0;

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
                onSearchTap: () {
                  Navigator.pushNamed(context, AppRoutes.search);
                },
              ),
              _WeekCalendar(
                selectedIndex: _selectedDayIndex,
                onDaySelected: (index) {
                  setState(() {
                    _selectedDayIndex = index;
                  });
                },
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: const [
                        SizedBox(height: 8),
                        _MomentCardImage(
                          imageUrl: 'https://modao.cc/agent-py/media/generated_images/2026-04-01/897bd00fa15445cda615258c3695f20a.jpg',
                          title: '四月的第一天，阳光透过落地窗洒在深烘咖啡豆上。',
                          time: '10:30 AM',
                          mood: '18°C 晴',
                          moodIcon: Icons.wb_sunny_outlined,
                          likes: 12,
                          tag: '#日常',
                        ),
                        SizedBox(height: 32),
                        _MomentCardQuote(
                          quote: '"生活不是你活过的样子，而是你记住的样子。" 突然想起马尔克斯的这句话。在繁忙的工作间隙，给自己五分钟的呼吸时间。',
                          time: '02:15 PM',
                          mood: '平静',
                          moodIcon: Icons.sentiment_satisfied_alt_outlined,
                        ),
                        SizedBox(height: 32),
                        _MomentCardImageText(
                          imageUrl: 'https://modao.cc/agent-py/media/generated_images/2026-04-01/a2eef96a56bc4f3f8faa30fa557610da.jpg',
                          content: '路边的野花在春雨后开得格外放肆，不需要观众，只为自己绽放。',
                          location: '奥森公园北园',
                          time: '04:45 PM',
                        ),
                        SizedBox(height: 120),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          Positioned(
            bottom: 24,
            right: 24,
            child: _FloatingButton(
              onTap: () {
                Navigator.pushNamed(context, AppRoutes.editor);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusBar extends StatelessWidget {
  const _StatusBar();

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour.toString().padLeft(2, '0');
    final minute = DateTime.now().minute.toString().padLeft(2, '0');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const DetailPage(hasImage: true),
                ),
              );
            },
            child: Text(
              '$hour:$minute',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w300,
                color: Color(0xFF1E293B),
              ),
            ),
          ),
          Row(
            children: [
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const DetailPage(hasImage: false),
                    ),
                  );
                },
                child: const Padding(
                  padding: EdgeInsets.only(right: 8),
                  child: Text(
                    '🖼️',
                    style: TextStyle(fontSize: 14),
                  ),
                ),
              ),
              const Icon(Icons.signal_cellular_alt, size: 14, color: Color(0xFF1E293B)),
              const SizedBox(width: 4),
              const Icon(Icons.wifi, size: 14, color: Color(0xFF1E293B)),
              const SizedBox(width: 4),
              const Icon(Icons.battery_full, size: 14, color: Color(0xFF1E293B)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onSearchTap;

  const _Header({required this.onSearchTap});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final year = now.year;
    final months = ['January', 'February', 'March', 'April', 'May', 'June',
                    'July', 'August', 'September', 'October', 'November', 'December'];
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];

    String chineseYear = '';
    final digits = ['零', '一', '二', '三', '四', '五', '六', '七', '八', '九'];
    for (var i = 0; i < year.toString().length; i++) {
      chineseYear += digits[int.parse(year.toString()[i])];
    }

    final month = months[now.month - 1];
    final weekday = weekdays[now.weekday - 1];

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
                '$month ${now.day.toString().padLeft(2, '0')} / $weekday'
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
    );
  }
}

class _WeekCalendar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onDaySelected;

  const _WeekCalendar({
    required this.selectedIndex,
    required this.onDaySelected,
  });

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = List.generate(7, (i) {
      final date = now.subtract(Duration(days: 3 - i));
      return {
        'day': date.day.toString(),
        'weekday': ['日', '一', '二', '三', '四', '五', '六'][date.weekday % 7],
        'month': date.month.toString(),
      };
    });

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(20),
        ),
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
                        days[index]['month']!,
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
                          days[index]['weekday']!,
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
                        days[index]['day']!,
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
    );
  }
}

class _MomentCardImage extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String time;
  final String mood;
  final IconData moodIcon;
  final int likes;
  final String tag;

  const _MomentCardImage({
    required this.imageUrl,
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
                  child: Image.network(
                    imageUrl,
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
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: const Color(0xFFF1F5F9),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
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
  final String imageUrl;
  final String content;
  final String location;
  final String time;

  const _MomentCardImageText({
    required this.imageUrl,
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
                child: Image.network(
                  imageUrl,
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
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: const Color(0xFFF1F5F9),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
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
              debugPrint('底部导航: ${items[index]['label']}');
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
