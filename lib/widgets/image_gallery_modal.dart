import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ImageGalleryModal extends StatefulWidget {
  final List<Map<String, dynamic>> images;
  final int initialIndex;
  final String baseUrl;

  const ImageGalleryModal({
    super.key,
    required this.images,
    this.initialIndex = 0,
    required this.baseUrl,
  });

  @override
  State<ImageGalleryModal> createState() => _ImageGalleryModalState();
}

class _ImageGalleryModalState extends State<ImageGalleryModal>
    with TickerProviderStateMixin {
  late PageController _pageController;
  late AnimationController _animationController;
  late AnimationController _overlayController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  int _currentIndex = 0;
  bool _isOverlayVisible = true;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 0),
      vsync: this,
    );

    _overlayController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _animationController.forward();
    _overlayController.forward();

    // Hide system UI for immersive experience
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);
  }

  @override
  void dispose() {
    _pageController.dispose();
    _animationController.dispose();
    _overlayController.dispose();
    // Restore system UI
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _toggleOverlay() {
    setState(() {
      _isOverlayVisible = !_isOverlayVisible;
    });

    if (_isOverlayVisible) {
      _overlayController.forward();
    } else {
      _overlayController.reverse();
    }
  }

  void _closeModal() {
    _animationController.reverse().then((_) {
      Navigator.of(context).pop();
    });
  }

  void _nextImage() {
    if (_currentIndex < widget.images.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  void _previousImage() {
    if (_currentIndex > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  String _getImageUrl(Map<String, dynamic> image) {
    final imageDetails = image['image_details'];
    return '${widget.baseUrl}${imageDetails['link']}';
  }

  String _getImageName(Map<String, dynamic> image) {
    final imageDetails = image['image_details'];
    return imageDetails['name'] ?? 'Image ${_currentIndex + 1}';
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return WillPopScope(
      onWillPop: () async {
        _closeModal();
        return false;
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value,
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: Stack(
                  children: [
                    // Main Image PageView
                    PageView.builder(
                      controller: _pageController,
                      onPageChanged: (index) {
                        setState(() {
                          _currentIndex = index;
                        });
                        HapticFeedback.lightImpact();
                      },
                      itemCount: widget.images.length,
                      itemBuilder: (context, index) {
                        final image = widget.images[index];
                        final imageUrl = _getImageUrl(image);

                        return GestureDetector(
                          onTap: _toggleOverlay,
                          child: Container(
                            width: double.infinity,
                            height: double.infinity,
                            child: InteractiveViewer(
                              minScale: 0.5,
                              maxScale: 4.0,
                              onInteractionStart: (details) {
                                setState(() {
                                  _isZoomed = true;
                                });
                              },
                              onInteractionEnd: (details) {
                                setState(() {
                                  _isZoomed = false;
                                });
                              },
                              child: Hero(
                                tag: 'image_$index',
                                child: Center(
                                  child: Image.network(
                                    imageUrl,
                                    fit: BoxFit.contain,
                                    loadingBuilder: (
                                      context,
                                      child,
                                      loadingProgress,
                                    ) {
                                      if (loadingProgress == null) return child;
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            SizedBox(
                                              width: 60,
                                              height: 60,
                                              child: CircularProgressIndicator(
                                                value:
                                                    loadingProgress
                                                                .expectedTotalBytes !=
                                                            null
                                                        ? loadingProgress
                                                                .cumulativeBytesLoaded /
                                                            loadingProgress
                                                                .expectedTotalBytes!
                                                        : null,
                                                strokeWidth: 3,
                                                valueColor:
                                                    AlwaysStoppedAnimation<
                                                      Color
                                                    >(
                                                      Colors.white.withOpacity(
                                                        0.8,
                                                      ),
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'Loading...',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.8,
                                                ),
                                                fontSize: 16,
                                                fontFamily: 'Outfit',
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                    errorBuilder: (context, error, stackTrace) {
                                      return Center(
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Icon(
                                              Icons.error_outline,
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
                                              size: 60,
                                            ),
                                            const SizedBox(height: 16),
                                            Text(
                                              'Failed to load image',
                                              style: TextStyle(
                                                color: Colors.white.withOpacity(
                                                  0.8,
                                                ),
                                                fontSize: 16,
                                                fontFamily: 'Outfit',
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Top Overlay (App Bar)
                    AnimatedBuilder(
                      animation: _overlayController,
                      builder: (context, child) {
                        return Positioned(
                          top: 0,
                          left: 0,
                          right: 0,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              -60 * (1 - _overlayController.value),
                            ),
                            child: Opacity(
                              opacity: _overlayController.value,
                              child: Container(
                                padding: EdgeInsets.only(
                                  top: MediaQuery.of(context).padding.top,
                                  left: 16,
                                  right: 16,
                                  bottom: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.8),
                                      Colors.black.withOpacity(0.4),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    GestureDetector(
                                      onTap: _closeModal,
                                      child: Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.black.withOpacity(0.3),
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                          size: 24,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            _getImageName(
                                              widget.images[_currentIndex],
                                            ),
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 18,
                                              fontFamily: 'Outfit-Medium',
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            '${_currentIndex + 1} of ${widget.images.length}',
                                            style: TextStyle(
                                              color: Colors.white.withOpacity(
                                                0.8,
                                              ),
                                              fontSize: 14,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Bottom Overlay (Image Indicators and Controls)
                    AnimatedBuilder(
                      animation: _overlayController,
                      builder: (context, child) {
                        return Positioned(
                          bottom: 0,
                          left: 0,
                          right: 0,
                          child: Transform.translate(
                            offset: Offset(
                              0,
                              80 * (1 - _overlayController.value),
                            ),
                            child: Opacity(
                              opacity: _overlayController.value,
                              child: Container(
                                padding: EdgeInsets.only(
                                  left: 16,
                                  right: 16,
                                  top: 20,
                                  bottom:
                                      MediaQuery.of(context).padding.bottom +
                                      20,
                                ),
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.black.withOpacity(0.8),
                                      Colors.black.withOpacity(0.4),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Navigation Arrows (only show if multiple images)
                                    if (widget.images.length > 1) ...[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          GestureDetector(
                                            onTap:
                                                _currentIndex > 0
                                                    ? _previousImage
                                                    : null,
                                            child: Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color:
                                                    _currentIndex > 0
                                                        ? Colors.white
                                                            .withOpacity(0.2)
                                                        : Colors.white
                                                            .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(25),
                                              ),
                                              child: Icon(
                                                Icons.chevron_left,
                                                color:
                                                    _currentIndex > 0
                                                        ? Colors.white
                                                        : Colors.white
                                                            .withOpacity(0.5),
                                                size: 28,
                                              ),
                                            ),
                                          ),
                                          GestureDetector(
                                            onTap:
                                                _currentIndex <
                                                        widget.images.length - 1
                                                    ? _nextImage
                                                    : null,
                                            child: Container(
                                              padding: const EdgeInsets.all(12),
                                              decoration: BoxDecoration(
                                                color:
                                                    _currentIndex <
                                                            widget
                                                                    .images
                                                                    .length -
                                                                1
                                                        ? Colors.white
                                                            .withOpacity(0.2)
                                                        : Colors.white
                                                            .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(25),
                                              ),
                                              child: Icon(
                                                Icons.chevron_right,
                                                color:
                                                    _currentIndex <
                                                            widget
                                                                    .images
                                                                    .length -
                                                                1
                                                        ? Colors.white
                                                        : Colors.white
                                                            .withOpacity(0.5),
                                                size: 28,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 20),
                                    ],

                                    // Page Indicators
                                    if (widget.images.length > 1) ...[
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: List.generate(
                                          widget.images.length,
                                          (index) {
                                            final isActive =
                                                index == _currentIndex;
                                            return AnimatedContainer(
                                              duration: const Duration(
                                                milliseconds: 200,
                                              ),
                                              margin:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 4,
                                                  ),
                                              width: isActive ? 24 : 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color:
                                                    isActive
                                                        ? Colors.white
                                                        : Colors.white
                                                            .withOpacity(0.4),
                                                borderRadius:
                                                    BorderRadius.circular(4),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    // Zoom instruction
                    if (!_isZoomed && _isOverlayVisible)
                      Positioned(
                        bottom: 120,
                        left: 0,
                        right: 0,
                        child: AnimatedBuilder(
                          animation: _overlayController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _overlayController.value * 0.7,
                              child: Center(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 8,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.zoom_in,
                                        color: Colors.white.withOpacity(0.8),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Pinch to zoom',
                                        style: TextStyle(
                                          color: Colors.white.withOpacity(0.8),
                                          fontSize: 12,
                                          fontFamily: 'Outfit',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

// Helper function to show the modal
void showImageGallery({
  required BuildContext context,
  required List<Map<String, dynamic>> images,
  required String baseUrl,
  int initialIndex = 0,
}) {
  Navigator.of(context).push(
    PageRouteBuilder(
      pageBuilder:
          (context, animation, secondaryAnimation) => ImageGalleryModal(
            images: images,
            initialIndex: initialIndex,
            baseUrl: baseUrl,
          ),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(opacity: animation, child: child);
      },
      transitionDuration: const Duration(milliseconds: 300),
      barrierDismissible: false,
      opaque: false,
    ),
  );
}
