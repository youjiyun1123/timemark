import 'package:flutter/material.dart';

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  int _selectedCategoryIndex = 0;
  int _selectedMoodIndex = 0;
  bool _showResults = false;

  final List<String> _categories = ['全部', '旅行足迹', '美食探店', '灵感随笔', '深夜树洞'];
  final List<String> _searchHistory = ['2026年春天', '咖啡馆', '徒步路线'];

  final List<Map<String, dynamic>> _moods = [
    {'icon': Icons.sentiment_satisfied_alt, 'label': '愉悦', 'color': const Color(0xFFFEF3C7), 'iconColor': const Color(0xFFF59E0B)},
    {'icon': Icons.sentiment_dissatisfied_outlined, 'label': '忧郁', 'color': const Color(0xFFDBEAFE), 'iconColor': const Color(0xFF3B82F6)},
    {'icon': Icons.sentiment_neutral_outlined, 'label': '平静', 'color': const Color(0xFFDCFCE7), 'iconColor': const Color(0xFF22C55E)},
    {'icon': Icons.sentiment_very_dissatisfied_outlined, 'label': '焦躁', 'color': const Color(0xFFFED7AA), 'iconColor': const Color(0xFFF97316)},
  ];

  @override
  void initState() {
    super.initState();
    _searchFocusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _handleSearch() {
    if (_searchController.text.isNotEmpty) {
      setState(() {
        _showResults = true;
      });
    }
  }

  void _clearHistory() {
    setState(() {
      _searchHistory.clear();
    });
  }

  void _onHistoryTap(String keyword) {
    _searchController.text = keyword;
    _handleSearch();
  }

  void _onCategoryTap(int index) {
    setState(() {
      _selectedCategoryIndex = index;
    });
  }

  void _onMoodTap(int index) {
    setState(() {
      _selectedMoodIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // 搜索头部
            _SearchHeader(
              controller: _searchController,
              focusNode: _searchFocusNode,
              onSearch: _handleSearch,
              onCancel: () => Navigator.pop(context),
              onChanged: (value) {
                setState(() {
                  _showResults = value.isNotEmpty;
                });
              },
            ),
            // 快速分类筛选
            _CategoryChips(
              categories: _categories,
              selectedIndex: _selectedCategoryIndex,
              onTap: _onCategoryTap,
            ),
            // 主内容区
            Expanded(
              child: _showResults
                  ? _SearchResults()
                  : _SearchContent(
                      history: _searchHistory,
                      moods: _moods,
                      selectedMoodIndex: _selectedMoodIndex,
                      onHistoryTap: _onHistoryTap,
                      onClearHistory: _clearHistory,
                      onMoodTap: _onMoodTap,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SearchHeader extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onSearch;
  final VoidCallback onCancel;
  final ValueChanged<String> onChanged;

  const _SearchHeader({
    required this.controller,
    required this.focusNode,
    required this.onSearch,
    required this.onCancel,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFF1F5F9)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.search,
                    size: 20,
                    color: Color(0xFF94A3B8),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF334155),
                      ),
                      decoration: const InputDecoration(
                        hintText: '寻找那天的记忆...',
                        hintStyle: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF94A3B8),
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.zero,
                        isDense: true,
                      ),
                      textInputAction: TextInputAction.search,
                      onSubmitted: (_) => onSearch(),
                      onChanged: onChanged,
                    ),
                  ),
                  if (controller.text.isNotEmpty)
                    GestureDetector(
                      onTap: () {
                        controller.clear();
                        onChanged('');
                      },
                      child: const Icon(
                        Icons.close,
                        size: 18,
                        color: Color(0xFF94A3B8),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 12),
          GestureDetector(
            onTap: onCancel,
            child: const Text(
              '取消',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w300,
                color: Color(0xFF64748B),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _CategoryChips({
    required this.categories,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = index == selectedIndex;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () => onTap(index),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: isSelected ? const Color(0xFF1E293B) : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isSelected ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
                  ),
                ),
                child: Text(
                  categories[index],
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: isSelected ? Colors.white : const Color(0xFF64748B),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _SearchContent extends StatelessWidget {
  final List<String> history;
  final List<Map<String, dynamic>> moods;
  final int selectedMoodIndex;
  final ValueChanged<String> onHistoryTap;
  final VoidCallback onClearHistory;
  final ValueChanged<int> onMoodTap;

  const _SearchContent({
    required this.history,
    required this.moods,
    required this.selectedMoodIndex,
    required this.onHistoryTap,
    required this.onClearHistory,
    required this.onMoodTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 最近搜索
          if (history.isNotEmpty) ...[
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '最近搜索',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 2,
                  ),
                ),
                GestureDetector(
                  onTap: onClearHistory,
                  child: const Icon(
                    Icons.delete_outline,
                    size: 18,
                    color: Color(0xFFE2E8F0),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: history.map((keyword) {
                return GestureDetector(
                  onTap: () => onHistoryTap(keyword),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      keyword,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF475569),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
          // 按心情筛选
          const SizedBox(height: 32),
          Container(
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: Color(0xFFF8FAFC)),
              ),
            ),
            padding: const EdgeInsets.only(top: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '按心情筛选',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF94A3B8),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: List.generate(moods.length, (index) {
                    final isSelected = index == selectedMoodIndex;
                    final mood = moods[index];
                    return GestureDetector(
                      onTap: () => onMoodTap(index),
                      child: Column(
                        children: [
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: mood['color'] as Color,
                              shape: BoxShape.circle,
                              border: isSelected
                                  ? Border.all(color: mood['iconColor'] as Color, width: 2)
                                  : null,
                            ),
                            child: Icon(
                              mood['icon'] as IconData,
                              size: 28,
                              color: mood['iconColor'] as Color,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            mood['label'] as String,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w300,
                              color: isSelected
                                  ? const Color(0xFF334155)
                                  : const Color(0xFF94A3B8),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
          // 空状态
          const SizedBox(height: 80),
          Center(
            child: Column(
              children: [
                Icon(
                  Icons.search_outlined,
                  size: 64,
                  color: const Color(0xFFE2E8F0),
                ),
                const SizedBox(height: 16),
                const Text(
                  '请输入关键词开始探索',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFFE2E8F0),
                    letterSpacing: 2,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 120),
        ],
      ),
    );
  }
}

class _SearchResults extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // 模拟搜索结果
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          SizedBox(height: 32),
          // 模拟结果卡片
          _ResultCard(
            imageUrl: 'https://modao.cc/agent-py/media/generated_images/2026-04-01/897bd00fa15445cda615258c3695f20a.jpg',
            title: '四月的第一天，阳光透过落地窗洒在深烘咖啡豆上。',
            time: '10:30 AM',
            mood: '愉悦',
            tag: '#日常',
          ),
          SizedBox(height: 16),
          _ResultCard(
            imageUrl: 'https://modao.cc/agent-py/media/generated_images/2026-04-01/a2eef96a56bc4f3f8faa30fa557610da.jpg',
            title: '路边的野花在春雨后开得格外放肆，不需要观众，只为自己绽放。',
            time: '04:45 PM',
            mood: '平静',
            tag: '#春天',
          ),
          SizedBox(height: 120),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String time;
  final String mood;
  final String tag;

  const _ResultCard({
    required this.imageUrl,
    required this.title,
    required this.time,
    required this.mood,
    required this.tag,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFAFAFA),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFF1F5F9)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 图片
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(19)),
            child: AspectRatio(
              aspectRatio: 16 / 9,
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
          // 内容
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w300,
                    color: Color(0xFF334155),
                    height: 1.5,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 12),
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
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF1F5F9),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        mood,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w300,
                          color: Color(0xFF64748B),
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w300,
                        color: Color(0xFF94A3B8),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
