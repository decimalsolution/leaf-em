import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ViewEditReviews extends StatelessWidget {
  const ViewEditReviews({super.key});

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: -15,
        automaticallyImplyLeading: false,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: AppColors.darkGreen,
        title: const Text(
          'View/Edit Reviews',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Rating Summary
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      children: List.generate(5, (index) {
                        int stars = 5 - index;
                        double barWidthFactor =
                            [0.9, 0.75, 0.4, 0.1, 0.05][index];
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Text(
                                '$stars',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 18,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: LinearProgressIndicator(
                                  value: barWidthFactor,
                                  color: AppColors.darkGreen,
                                  backgroundColor: Colors.grey.shade300,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    children: const [
                      Text(
                        '4.0',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          Icon(Icons.star, color: Colors.amber, size: 16),
                          Icon(
                            Icons.star_border,
                            color: Colors.amber,
                            size: 16,
                          ),
                        ],
                      ),
                      SizedBox(height: 4),
                      Text('52 Reviews'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Review List
            const ReviewTile(
              name: 'Courtney Henry',
              timeAgo: '2 mins ago',
              stars: 5,
              review:
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco exercitation. Ullamco tempor adipisicing et voluptate duis sit esse aliqua',
              imageUrl: 'https://randomuser.me/api/portraits/women/44.jpg',
            ),
            const Divider(),
            const ReviewTile(
              name: 'Cameron Williamson',
              timeAgo: '2 mins ago',
              stars: 4,
              review:
                  'Consequat velit qui adipisicing sunt do rependerit ad laborum tempor ullamco.',
              imageUrl: 'https://randomuser.me/api/portraits/women/65.jpg',
            ),
            const Divider(),
            const ReviewTile(
              name: 'Jane Cooper',
              timeAgo: '2 mins ago',
              stars: 3,
              review:
                  'Ullamco tempor adipisicing et voluptate duis sit esse aliqua esse ex.',
              imageUrl: 'https://randomuser.me/api/portraits/women/12.jpg',
            ),
            const SizedBox(height: 20),

            // Write Review Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkGreen,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Write Review',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ReviewTile extends StatelessWidget {
  final String name;
  final String timeAgo;
  final int stars;
  final String review;
  final String imageUrl;

  const ReviewTile({
    super.key,
    required this.name,
    required this.timeAgo,
    required this.stars,
    required this.review,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundImage: NetworkImage(imageUrl),
        radius: 24,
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
      trailing: const Icon(Icons.more_vert),
    );
  }
}
