import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../routes/app_routes.dart';

class DetailPage extends StatefulWidget {
  final bool hasImage;
  final String title;
  final String date;
  final String mood;
  final String content;
  final List<String> tags;

  const DetailPage({
    super.key,
    this.hasImage = true,
    this.title = '春日漫步',
    this.date = 'Wednesday / April 01 / 2026',
    this.mood = '心情极佳',
    this.content = '''今天天气意外地温柔，奥森公园的樱花已经开始有了凋落的迹象，微风拂过就是一场安静的雨。

在湖边坐了很久，什么也没想，只是看着水波一圈圈荡开。手机里播放着巴赫的大提琴组曲，那种跨越时空的平静在空气中流淌。

生活原本就不需要太多华丽的注脚，能感知到当下的风、当下的光，便是最大的奢侈。四月，请继续保持这份温柔。''',
    this.tags = const ['# 独自旅行', '# 灵感记录'],
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isLiked = false;

  void _toggleLike() {
    setState(() {
      _isLiked = !_isLiked;
    });
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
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
            const SizedBox(height: 20),
            _buildOptionItem(Icons.edit_outlined, '编辑', () {
              Navigator.pop(context);
            }),
            _buildOptionItem(Icons.share_outlined, '分享', () {
              Navigator.pop(context);
            }),
            _buildOptionItem(Icons.delete_outline, '删除', () {
              Navigator.pop(context);
              _showDeleteConfirm();
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionItem(IconData icon, String text, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFF64748B)),
      title: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w300,
          color: Color(0xFF334155),
        ),
      ),
      onTap: onTap,
    );
  }

  void _showDeleteConfirm() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('确认删除'),
        content: const Text('确定要删除这篇记录吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: Text('删除', style: TextStyle(color: Colors.red.shade400)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // 顶部沉浸式图片区域（可选）
          if (widget.hasImage) _buildImageHeader(),

          // 内容区域
          Expanded(
            child: widget.hasImage
                ? _buildContentWithImage()
                : _buildContentWithoutImage(),
          ),

          // 底部快捷操作
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildImageHeader() {
    return SizedBox(
      height: 400,
      child: Stack(
        children: [
          // 图片
          Container(
            width: double.infinity,
            height: double.infinity,
            color: const Color(0xFFE2E8F0),
            child: const Center(
              child: Icon(
                Icons.image_outlined,
                size: 64,
                color: Color(0xFF94A3B8),
              ),
            ),
          ),

          // 渐变遮罩
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            height: 128,
            child: Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.white],
                ),
              ),
            ),
          ),

          // 返回按钮
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 24,
            child: _buildActionButton(
              Icons.arrow_back,
              () => Navigator.pop(context),
            ),
          ),

          // 更多按钮
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            right: 24,
            child: _buildActionButton(
              Icons.more_horiz,
              _showMoreOptions,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Icon(
          icon,
          size: 24,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildContentWithImage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 利用负边距将内容覆盖到图片底部
          const SizedBox(height: 20),
          _buildHeader(),
          const SizedBox(height: 24),
          _buildArticle(),
          const SizedBox(height: 48),
          _buildTags(),
          const SizedBox(height: 48),
          _buildInteraction(),
        ],
      ),
    );
  }

  Widget _buildContentWithoutImage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 0, 32, 100),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(height: MediaQuery.of(context).padding.top + 60),
          _buildHeader(),
          const SizedBox(height: 24),
          _buildArticle(),
          const SizedBox(height: 48),
          _buildTags(),
          const SizedBox(height: 48),
          _buildInteraction(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.title,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF1E293B),
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.date,
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF94A3B8),
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.sentiment_satisfied_alt_outlined,
                size: 28,
                color: Color(0xFFF59E0B),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.mood,
              style: const TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildArticle() {
    return Text(
      widget.content,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w300,
        color: Color(0xFF64748B),
        height: 1.8,
      ),
    );
  }

  Widget _buildTags() {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.tags.map((tag) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            tag,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              fontStyle: FontStyle.italic,
              color: Color(0xFF94A3B8),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildInteraction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 1,
          color: const Color(0xFFF1F5F9),
        ),
        const SizedBox(height: 24),
        const Text(
          '互动反馈',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w300,
            color: Color(0xFF94A3B8),
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            // 头像组
            SizedBox(
              width: 56,
              child: Stack(
                children: [
                  _buildAvatar(0),
                  Positioned(
                    left: 20,
                    child: _buildAvatar(1),
                  ),
                  Positioned(
                    left: 40,
                    child: _buildAvatar(2, showMore: true, count: 12),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            const Text(
              '他们也感到了这份平静...',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w300,
                color: Color(0xFF94A3B8),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAvatar(int index, {bool showMore = false, int count = 0}) {
    if (showMore) {
      return Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: const Color(0xFFE2E8F0),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white, width: 2),
        ),
        child: Center(
          child: Text(
            '+$count',
            style: const TextStyle(
              fontSize: 8,
              color: Color(0xFF64748B),
            ),
          ),
        ),
      );
    }
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9),
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: const Icon(
        Icons.person,
        size: 16,
        color: Color(0xFFCBD5E1),
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      height: 80,
      padding: EdgeInsets.only(
        left: 32,
        right: 32,
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.9),
        border: const Border(
          top: BorderSide(color: Color(0xFFF1F5F9)),
        ),
      ),
      child: Row(
        children: [
          // 输入框占位
          Expanded(
            child: Container(
              height: 40,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(20),
              ),
              alignment: Alignment.centerLeft,
              child: const Text(
                '写下你的共鸣...',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFCBD5E1),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),

            // 点赞按钮
          GestureDetector(
            onTap: _toggleLike,
            child: Icon(
              _isLiked ? Icons.favorite : Icons.favorite_border,
              size: 24,
              color: _isLiked ? Colors.red.shade400 : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(width: 16),

            // 分享按钮
          GestureDetector(
            onTap: () {
              Clipboard.setData(const ClipboardData(text: '分享内容'));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('链接已复制')),
              );
            },
            child: const Icon(
              Icons.share_outlined,
              size: 24,
              color: Color(0xFF94A3B8),
            ),
          ),
        ],
      ),
    );
  }
}
