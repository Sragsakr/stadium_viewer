import 'package:flutter/material.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback? onStartExploring;
  final bool showClose;
  final String actionLabel;

  const WelcomeScreen({
    super.key,
    this.onStartExploring,
    this.showClose = false,
    this.actionLabel = 'Start Exploring',
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  static const _pages = [
    _PageData(
      imageAsset: 'assets/images/screen_1.jpg',
      title: 'Capacity & Key Matches',
      body:
          'Lusail Stadium holds over 88,000 spectators, making it the largest stadium in Qatar and the region. It hosted the 2022 FIFA World Cup Final between Argentina and France on December 18, 2022, widely regarded as one of the greatest finals in tournament history.',
    ),
    _PageData(
      imageAsset: 'assets/images/screen_2.jpg',
      title: 'Design & Sustainability',
      body:
          'The striking golden exterior is inspired by traditional Arab and Islamic bowls and the interplay of light and shadow found in a fanar lantern. The stadium features sustainable solar-powered cooling technology and a special roof material that balances shade and sunlight to minimize energy consumption.',
    ),
    _PageData(
      imageAsset: 'assets/images/screen_3.jpg',
      title: 'Location & Construction',
      body:
          'Lusail Stadium is located approximately 15 km north of Doha, in the heart of Lusail City. Designed by Foster + Partners and Arup, construction took place between 2017 and 2021, creating a world-class architectural and sporting landmark.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFF0A0A14),
      child: SafeArea(
        child: Column(
          children: [
            if (widget.showClose)
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 8, left: 8),
                  child: IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white70),
                    onPressed: widget.onStartExploring,
                  ),
                ),
              ),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const BouncingScrollPhysics(),
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemCount: _pages.length,
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        const Spacer(flex: 1),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: AspectRatio(
                            aspectRatio: 9/12,
                            child: Image.asset(
                              page.imageAsset,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.grey.shade800,
                                alignment: Alignment.center,
                                child: const Icon(
                                  Icons.broken_image_outlined,
                                  color: Colors.white54,
                                  size: 48,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // const Spacer(flex: 1),
                        // Text(
                        //   page.title,
                        //   style: const TextStyle(
                        //     color: Colors.white,
                        //     fontSize: 22,
                        //     fontWeight: FontWeight.bold,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                        // const SizedBox(height: 12),
                        // Text(
                        //   page.body,
                        //   style: TextStyle(
                        //     color: Colors.grey.shade400,
                        //     fontSize: 15,
                        //     height: 1.5,
                        //   ),
                        //   textAlign: TextAlign.center,
                        // ),
                        const Spacer(flex: 1),
                      ],
                    ),
                  );
                },
              ),
            ),
            _buildDots(),
            const SizedBox(height: 16),
            if (widget.onStartExploring != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: widget.onStartExploring,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade400,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      widget.actionLabel,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pages.length, (i) {
        return AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: _currentPage == i ? 28 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: _currentPage == i
                ? Colors.blue.shade400
                : Colors.grey.shade700,
            borderRadius: BorderRadius.circular(4),
          ),
        );
      }),
    );
  }
}

class _PageData {
  final String imageAsset;
  final String title;
  final String body;

  const _PageData({
    required this.imageAsset,
    required this.title,
    required this.body,
  });
}
