import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/image_gallery_modal.dart';

class ServicePhotosWidget extends StatelessWidget {
  final List<dynamic> checkoutImages;

  const ServicePhotosWidget({super.key, required this.checkoutImages});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(),
        const SizedBox(height: 16),
        _buildPhotosContainer(context, screenWidth),
      ],
    );
  }

  Widget _buildSectionHeader() {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            Icons.photo_library_outlined,
            color: AppColors.mediumGreen,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          'Service Photos',
          style: TextStyle(
            fontSize: 16,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }

  Widget _buildPhotosContainer(BuildContext context, double screenWidth) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Photos taken during service completion:',
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit',
              color: Colors.grey[600],
              height: 1.4,
            ),
          ),
          const SizedBox(height: 16),
          _buildPhotosGrid(context, screenWidth),
        ],
      ),
    );
  }

  Widget _buildPhotosGrid(BuildContext context, double screenWidth) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: screenWidth * 0.02,
        mainAxisSpacing: screenWidth * 0.02,
        childAspectRatio: 1.0,
      ),
      itemCount: checkoutImages.length,
      itemBuilder: (context, index) {
        return _buildPhotoItem(context, index);
      },
    );
  }

  Widget _buildPhotoItem(BuildContext context, int index) {
    final image = checkoutImages[index];
    final imageDetails = image['image_details'];
    final baseUrlWithoutApi = apiBaseUrl.replaceAll('/api', '');
    final imageUrl = '$baseUrlWithoutApi${imageDetails['link']}';

    return GestureDetector(
      onTap: () {
        showImageGallery(
          context: context,
          images: checkoutImages.cast<Map<String, dynamic>>(),
          baseUrl: apiBaseUrl.replaceAll('/api', ''),
          initialIndex: index,
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              Hero(
                tag: 'image_$index',
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  loadingBuilder: (context, child, loadingProgress) {
                    if (loadingProgress == null) return child;
                    return _buildLoadingState(loadingProgress);
                  },
                  errorBuilder: (context, error, stackTrace) {
                    return _buildErrorState();
                  },
                ),
              ),
              _buildZoomOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingState(ImageChunkEvent loadingProgress) {
    return Container(
      color: Colors.grey[100],
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: CircularProgressIndicator(
                value:
                    loadingProgress.expectedTotalBytes != null
                        ? loadingProgress.cumulativeBytesLoaded /
                            loadingProgress.expectedTotalBytes!
                        : null,
                strokeWidth: 2,
                color: AppColors.mediumGreen,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Loading...',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontFamily: 'Outfit',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: Colors.grey[100],
      child: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, color: Colors.grey, size: 30),
            SizedBox(height: 8),
            Text(
              'Error loading image',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
                fontFamily: 'Outfit',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildZoomOverlay() {
    return Positioned(
      top: 8,
      right: 8,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.6),
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.zoom_in, color: Colors.white, size: 16),
      ),
    );
  }
}
