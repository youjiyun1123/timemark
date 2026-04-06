import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/moment.dart';
import '../providers/moment_provider.dart';
import 'editor_page.dart';

class DetailPage extends StatefulWidget {
  final Moment moment;

  const DetailPage({
    super.key,
    required this.moment,
  });

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool _isLiked = false;

  String get _formattedDate {
    final d = widget.moment.createdAt;
    final weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final months = ['January', 'February', 'March', 'April', 'May', 'June',
                    'July', 'August', 'September', 'October', 'November', 'December'];
    return '${weekdays[d.weekday - 1]} / ${months[d.month - 1]} ${d.day.toString().padLeft(2, '0')} / ${d.year}';
  }

  IconData get _moodIcon {
    if (widget.moment.moodValue < 33) return Icons.sentiment_dissatisfied_outlined;
    if (widget.moment.moodValue < 66) return Icons.sentiment_neutral_outlined;
    return Icons.sentiment_satisfied_alt_outlined;
  }

  Color get _moodColor {
    if (widget.moment.moodValue < 33) return const Color(0xFF94A3B8);
    if (widget.moment.moodValue < 66) return const Color(0xFF60A5FA);
    return const Color(0xFFF59E0B);
  }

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
              await provider.deleteMoment(widget.moment.id);
              if (mounted) {
                Navigator.pop(context);
              }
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
          if (widget.moment.hasImages) _buildImageHeader(),
          Expanded(
            child: widget.moment.hasImages
                ? _buildContentWithImage()
                : _buildContentWithoutImage(),
          ),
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
          Positioned.fill(
            child: GestureDetector(
              onTap: () => _openImageViewer(0),
              child: PageView.builder(
                itemCount: widget.moment.images.length,
                itemBuilder: (context, index) {
                  return Image.file(
                    File(widget.moment.images[index]),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFE2E8F0),
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 64,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
          if (widget.moment.images.length > 1)
            Positioned(
              bottom: 16,
              left: 0,
              right: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(widget.moment.images.length, (index) {
                  return Container(
                    width: 6,
                    height: 6,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  );
                }),
              ),
            ),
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
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 24,
            child: _buildActionButton(
              Icons.arrow_back,
              () => Navigator.pop(context),
            ),
          ),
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
          const SizedBox(height: 20),
          _buildHeader(),
          const SizedBox(height: 24),
          _buildArticle(),
          const SizedBox(height: 24),
          if (widget.moment.hasLocation) _buildLocation(),
          const SizedBox(height: 24),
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
          const SizedBox(height: 24),
          if (widget.moment.hasLocation) _buildLocation(),
          const SizedBox(height: 24),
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
                widget.moment.content.length > 50
                    ? '${widget.moment.content.substring(0, 50)}...'
                    : widget.moment.content,
                style: const TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFF1E293B),
                  letterSpacing: -0.5,
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                _formattedDate,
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
                color: _moodColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _moodIcon,
                size: 28,
                color: _moodColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.moment.moodLabel,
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
      widget.moment.content,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w300,
        color: Color(0xFF64748B),
        height: 1.8,
      ),
    );
  }

  Widget _buildLocation() {
    return Row(
      children: [
        const Icon(
          Icons.location_on_outlined,
          size: 14,
          color: Color(0xFF94A3B8),
        ),
        const SizedBox(width: 4),
        Text(
          widget.moment.location ?? '',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w300,
            color: Color(0xFF94A3B8),
          ),
        ),
      ],
    );
  }

  Widget _buildTags() {
    if (widget.moment.tags.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: widget.moment.tags.map((tag) {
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
            SizedBox(
              width: 56,
              child: Stack(
                children: [
                  _buildAvatar(0),
                  Positioned(
                    left: 20,
                    child: _buildAvatarStatic(),
                  ),
                  Positioned(
                    left: 40,
                    child: _buildAvatarMore(count: 5),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Text(
              widget.moment.hasImages ? '他们也感到了这份平静...' : '他们也在思考人生...',
              style: const TextStyle(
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

  Widget _buildAvatar(int index) {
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

  static Widget _buildAvatarStatic() {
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

  static Widget _buildAvatarMore({int count = 0}) {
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

  Widget _buildBottomBar() {
    return Container(
      height: 80,
      padding: EdgeInsets.only(
        left: 32,
        right: 32,
        bottom: MediaQuery.of(context).padding.bottom,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFF1F5F9)),
        ),
      ),
      child: Row(
        children: [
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
          GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => EditorPage(editMoment: widget.moment),
                ),
              );
            },
            child: const Icon(
              Icons.edit_outlined,
              size: 24,
              color: Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: _toggleLike,
            child: Icon(
              _isLiked ? Icons.favorite : Icons.favorite_border,
              size: 24,
              color: _isLiked ? Colors.red.shade400 : const Color(0xFF94A3B8),
            ),
          ),
          const SizedBox(width: 16),
          GestureDetector(
            onTap: () {
              Clipboard.setData(ClipboardData(text: widget.moment.content));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('内容已复制')),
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

  void _openImageViewer(int initialIndex) {
    Navigator.of(context).push(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => _FullScreenImageViewer(
          images: widget.moment.images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }
}

class _FullScreenImageViewer extends StatefulWidget {
  final List<String> images;
  final int initialIndex;

  const _FullScreenImageViewer({
    required this.images,
    required this.initialIndex,
  });

  @override
  State<_FullScreenImageViewer> createState() => _FullScreenImageViewerState();
}

class _FullScreenImageViewerState extends State<_FullScreenImageViewer> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          '${_currentIndex + 1} / ${widget.images.length}',
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w400,
          ),
        ),
        centerTitle: true,
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) => setState(() => _currentIndex = index),
        itemBuilder: (context, index) {
          return InteractiveViewer(
            child: Center(
              child: Image.file(
                File(widget.images[index]),
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.broken_image,
                  color: Colors.white54,
                  size: 64,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
