import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:leaf_em/app-colors.dart';

class OurStory extends StatefulWidget {
  final String title;
  final String? url; // Keep for backward compatibility but not used

  const OurStory({super.key, required this.title, this.url});

  @override
  _OurStoryState createState() => _OurStoryState();
}

class _OurStoryState extends State<OurStory>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // This HTML content can be easily replaced by admin panel content
  final String _storyHtml = '''
    <h1 style="color: #375B2E; font-size: 24px; font-weight: bold; margin-bottom: 24px; text-align: center;">
      How Leaf'Em Came to Life
    </h1>
    <p style="color: #43483D; font-size: 16px; line-height: 1.6; margin-bottom: 20px;">
      Our journey started with two friends who met at Texas A&M and shared a love for nature and plants. Over time, that friendship grew into a marriage, and plants became an integral part of our lives. Whenever our friends would travel, we became the go-to plant sitters, taking care of their plants like they were our own.
    </p>
    <p style="color: #43483D; font-size: 16px; line-height: 1.6; margin-bottom: 20px;">
      Fast forward fifteen years, and the idea for Leaf'Em was born out of a simple realization—there needed to be a better, easier way for plant parents to find trustworthy plant sitters. With Leaf'Em, we set out to create a platform where plant parents can easily connect with passionate, experienced plant sitters, ensuring that plants are cared for with love, even when their owners can't be there.
    </p>
  ''';

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: _buildAppBar(),
      body: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: _buildBody(screenWidth, screenHeight),
            ),
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: AppColors.darkGreen,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        widget.title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 24,
          fontFamily: 'Unbounded-Bold',
        ),
      ),
      bottom: PreferredSize(
        preferredSize: const Size.fromHeight(3),
        child: Container(
          height: 3,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.lightGreen.withOpacity(0.6),
                AppColors.mediumGreen.withOpacity(0.3),
                Colors.transparent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(double screenWidth, double screenHeight) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: EdgeInsets.all(screenWidth * 0.05),
      child: Column(
        children: [
          _buildHeroSection(screenWidth, screenHeight),
          SizedBox(height: screenHeight * 0.03),
          _buildStoryCard(screenWidth, screenHeight),
          SizedBox(height: screenHeight * 0.03),
          _buildSummaryCard(screenWidth),
        ],
      ),
    );
  }

  Widget _buildHeroSection(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      height: screenHeight * 0.25,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.8),
            AppColors.mediumGreen.withOpacity(0.9),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.2),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Stack(
        children: [
          // Background pattern
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withOpacity(0.1),
              ),
              child: CustomPaint(painter: PlantPatternPainter()),
            ),
          ),
          // Hero content
          Positioned.fill(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.white.withOpacity(0.3),
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.auto_stories_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Our Story',
                  style: TextStyle(
                    fontSize: 28,
                    fontFamily: 'Unbounded-Bold',
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        offset: const Offset(0, 2),
                        blurRadius: 4,
                        color: Colors.black.withOpacity(0.2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'From friendship to platform 🌱',
                  style: TextStyle(
                    fontSize: 16,
                    fontFamily: 'Outfit-Medium',
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoryCard(double screenWidth, double screenHeight) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Story image section
          Container(
            width: double.infinity,
            height: screenHeight * 0.2,
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Stack(
              children: [
                // Background image
                Positioned.fill(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                    child: Image.asset(
                      'assets/images/home-back.jpg',
                      fit: BoxFit.cover,
                      color: AppColors.lightGreen.withOpacity(0.3),
                      colorBlendMode: BlendMode.overlay,
                    ),
                  ),
                ),
                // Overlay with hearts and plants
                Positioned.fill(
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        topRight: Radius.circular(20),
                      ),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          AppColors.lightGreen.withOpacity(0.2),
                        ],
                      ),
                    ),
                  ),
                ),
                // Central illustration
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.95),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.favorite, size: 24, color: AppColors.coral),
                        const SizedBox(width: 8),
                        Text(
                          'Texas A&M',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.eco, size: 24, color: AppColors.mediumGreen),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // HTML content with better styling
          Container(
            padding: EdgeInsets.all(screenWidth * 0.06),
            child: Html(
              data: _storyHtml,
              style: {
                "body": Style(
                  margin: Margins.zero,
                  padding: HtmlPaddings.zero,
                  fontFamily: 'Outfit-Regular',
                ),
                "h1": Style(
                  fontSize: FontSize(24),
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Unbounded-Bold',
                  margin: Margins.only(bottom: 24),
                  textAlign: TextAlign.center,
                ),
                "p": Style(
                  fontSize: FontSize(16),
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.neutralGray,
                  margin: Margins.only(bottom: 20),
                  lineHeight: const LineHeight(1.6),
                ),
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard(double screenWidth) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(screenWidth * 0.06),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.lightGreen.withOpacity(0.15),
            AppColors.mediumGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.lightGreen.withOpacity(0.1),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.eco, size: 36, color: AppColors.mediumGreen),
          ),
          const SizedBox(height: 20),
          Text(
            'Growing Together',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'From friendship to family, from passion to platform.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Leaf\'Em continues to grow with every plant parent and sitter who joins our community.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class PlantPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..style = PaintingStyle.fill;

    // Draw some simple plant-like shapes
    final path = Path();

    // Draw leaf patterns
    for (int i = 0; i < 5; i++) {
      final double x = (size.width / 6) * (i + 1);
      final double y = size.height * 0.3 + (i.isEven ? 10 : -10);

      path.moveTo(x, y);
      path.quadraticBezierTo(x + 15, y - 10, x + 30, y);
      path.quadraticBezierTo(x + 15, y + 10, x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
