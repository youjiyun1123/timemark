import 'package:flutter/material.dart';

class ExplorePage extends StatelessWidget {
  const ExplorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F8F6),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const _StatusBar(),
            const _Header(),
            Expanded(
              child: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: const [
                      SizedBox(height: 8),
                      _OnThisDaySection(),
                      SizedBox(height: 40),
                      _RandomWalkSection(),
                      SizedBox(height: 140),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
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
          Text(
            '$hour:$minute',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w300,
              color: Color(0xFF1E293B),
            ),
          ),
          const Row(
            children: [
              Icon(Icons.signal_cellular_alt, size: 14, color: Color(0xFF1E293B)),
              SizedBox(width: 4),
              Icon(Icons.wifi, size: 14, color: Color(0xFF1E293B)),
              SizedBox(width: 4),
              Icon(Icons.battery_full, size: 14, color: Color(0xFF1E293B)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        children: [
          const Text(
            '时光放映机',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1C1917),
              letterSpacing: 4,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '"在记忆的旷野，偶尔迷路也是一种浪漫。"',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w400,
              color: const Color(0xFF1C1917).withOpacity(0.45),
              fontStyle: FontStyle.italic,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _OnThisDaySection extends StatelessWidget {
  const _OnThisDaySection();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: const [
            Text(
              '那年今日',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1917),
              ),
            ),
            Text(
              '2024.04.01',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: Color(0xFFA8A29E),
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        _PolaroidCard(
          imageUrl:
              'https://modao.cc/agent-py/media/generated_images/2026-04-01/80b4d91af8fb4c3db16528834b0ba86d.jpg',
          caption: 'Two Years Ago...',
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.5),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: Colors.white),
          ),
          child: Text(
            '"那天的雨后，竟然在胡同口看到了一道彩虹。虽然只有短短几分钟，却治愈了整个加班的傍晚。"',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w300,
              color: Color(0xFF57534E),
              height: 1.8,
              fontStyle: FontStyle.italic,
            ),
          ),
        ),
      ],
    );
  }
}

class _PolaroidCard extends StatelessWidget {
  final String imageUrl;
  final String caption;

  const _PolaroidCard({
    required this.imageUrl,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: -0.035, // ~-2 degrees
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 10, 44),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(0),
              child: ColorFiltered(
                colorFilter: const ColorFilter.matrix([
                  0.7, 0.1, 0.1, 0, 0,
                  0.1, 0.7, 0.1, 0, 0,
                  0.1, 0.1, 0.7, 0, 0,
                  0,   0,   0,   1, 0,
                ]),
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: const Color(0xFFF5F5F4),
                        child: const Center(
                          child: Icon(
                            Icons.image_outlined,
                            size: 48,
                            color: Color(0xFFD6D3D1),
                          ),
                        ),
                      );
                    },
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        color: const Color(0xFFF5F5F4),
                        child: const Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFFD6D3D1),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              caption,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w300,
                color: Color(0xFFA8A29E),
                letterSpacing: 2,
                fontFamily: 'serif',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RandomWalkSection extends StatefulWidget {
  const _RandomWalkSection();

  @override
  State<_RandomWalkSection> createState() => _RandomWalkSectionState();
}

class _RandomWalkSectionState extends State<_RandomWalkSection> {
  int _seed = 0;

  final List<Map<String, String>> _imageItems = [
    {
      'url': 'https://modao.cc/agent-py/media/generated_images/2026-04-01/8a78b28427fc4a7792f2fc0cf6d5a6da.jpg',
      'caption': '西湖边的晚霞...',
    },
    {
      'url': 'https://modao.cc/agent-py/media/generated_images/2026-04-01/fde4450796e3417c9839a8920570e762.jpg',
      'caption': '那天凌晨的日照金山',
    },
  ];

  final List<Map<String, String>> _quoteItems = [
    {
      'quote': '生活原本不需要太多注脚...',
      'date': '2025.09.12',
    },
    {
      'quote': '慢下来，才是真正的前进。',
      'date': '2025.06.20',
    },
    {
      'quote': '每一片云都有自己的故事。',
      'date': '2025.03.08',
    },
  ];

  void _refresh() {
    setState(() {
      _seed = (_seed + 1) % 100;
    });
  }

  @override
  Widget build(BuildContext context) {
    final qIdx = _seed % _quoteItems.length;
    final selectedQuote = _quoteItems[qIdx];
    final imageIndices = [0, 1];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              '随机漫步',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Color(0xFF1C1917),
              ),
            ),
            GestureDetector(
              onTap: _refresh,
              child: const Text(
                '换一批',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w300,
                  color: Color(0xFFA8A29E),
                  decoration: TextDecoration.underline,
                  decorationColor: Color(0xFFA8A29E),
                  decorationThickness: 1,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1,
          children: [
            // Image card 1
            _ImageCard(
              imageUrl: _imageItems[imageIndices[0]]['url']!,
              caption: _imageItems[imageIndices[0]]['caption']!,
            ),
            // Quote card
            _QuoteCard(
              quote: selectedQuote['quote']!,
              date: selectedQuote['date']!,
            ),
            // Image card 2
            _ImageCard(
              imageUrl: _imageItems[imageIndices[1]]['url']!,
              caption: _imageItems[imageIndices[1]]['caption']!,
            ),
            // Empty dashed card
            _EmptyCard(),
          ],
        ),
      ],
    );
  }
}

class _ImageCard extends StatelessWidget {
  final String imageUrl;
  final String caption;

  const _ImageCard({
    required this.imageUrl,
    required this.caption,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
        border: Border.all(color: const Color(0xFFF5F5F4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: AspectRatio(
                aspectRatio: 1,
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      color: const Color(0xFFF5F5F4),
                      child: const Center(
                        child: Icon(
                          Icons.image_outlined,
                          size: 24,
                          color: Color(0xFFD6D3D1),
                        ),
                      ),
                    );
                  },
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return Container(
                      color: const Color(0xFFF5F5F4),
                      child: const Center(
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Color(0xFFD6D3D1),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: Color(0xFFA8A29E),
              fontStyle: FontStyle.italic,
              height: 1.4,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  final String quote;
  final String date;

  const _QuoteCard({
    required this.quote,
    required this.date,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1917),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(
            Icons.format_quote,
            size: 20,
            color: Colors.white.withOpacity(0.15),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Text(
              quote,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w300,
                color: Colors.white,
                height: 1.6,
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 10,
                color: Colors.white.withOpacity(0.5),
              ),
              const SizedBox(width: 4),
              Text(
                date,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withOpacity(0.5),
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFD6D3D1),
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.refresh,
            size: 24,
            color: const Color(0xFFD6D3D1),
          ),
          const SizedBox(height: 4),
          const Text(
            '去往更深处',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w300,
              color: Color(0xFFD6D3D1),
            ),
          ),
        ],
      ),
    );
  }
}
