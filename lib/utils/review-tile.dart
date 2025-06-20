import 'package:flutter/material.dart';

class ReviewTile extends StatelessWidget {
  final String name;
  final String timeAgo;
  final int stars;
  final String review;
  final String? imageUrl;

  const ReviewTile({
    super.key,
    required this.name,
    required this.timeAgo,
    required this.stars,
    required this.review,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        radius: 24,
        backgroundColor: Colors.grey,
        child: ClipOval(
          child: SizedBox(
            width: double.infinity,
            height: double.infinity,
            child:
                imageUrl != null &&
                        imageUrl!.isNotEmpty &&
                        !imageUrl!.contains('placeholder')
                    ? Image.network(
                      imageUrl!,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Image.asset(
                          'assets/images/profile.png',
                          fit: BoxFit.cover,
                        );
                      },
                    )
                    : Image.asset(
                      'assets/images/profile.png',
                      fit: BoxFit.cover,
                    ),
          ),
        ),
      ),
      title: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            timeAgo,
            style: const TextStyle(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: List.generate(5, (index) {
              return Icon(
                index < stars ? Icons.star : Icons.star_border,
                size: 16,
                color: Colors.amber,
              );
            }),
          ),
          const SizedBox(height: 4),
          Text(review),
        ],
      ),
    );
  }
}
