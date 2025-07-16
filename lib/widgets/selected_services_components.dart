import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';

class SelectedServicesHeader extends StatelessWidget {
  const SelectedServicesHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Container(
        //   padding: EdgeInsets.all(8),
        //   decoration: BoxDecoration(
        //     color: AppColors.darkGreen.withOpacity(0.1),
        //     borderRadius: BorderRadius.circular(8),
        //   ),
        //   child: Icon(Icons.eco, color: AppColors.darkGreen, size: 20),
        // ),
        // SizedBox(width: 8),
        Text(
          "Selected Additional Services",
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Outfit-Bold',
            color: AppColors.darkGreen,
          ),
        ),
      ],
    );
  }
}

class ServiceCategoryContainer extends StatelessWidget {
  final String categoryName;
  final IconData categoryIcon;
  final Color primaryColor;
  final Color secondaryColor;
  final String countText;
  final List<dynamic> services;
  final Function(dynamic) onDeleteService;

  const ServiceCategoryContainer({
    super.key,
    required this.categoryName,
    required this.categoryIcon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.countText,
    required this.services,
    required this.onDeleteService,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.04),
            primaryColor.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: primaryColor.withOpacity(0.12), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.1),
                      primaryColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.2),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(categoryIcon, size: 14, color: primaryColor),
                    SizedBox(width: 6),
                    Text(
                      categoryName,
                      style: TextStyle(
                        fontSize: 13,
                        fontFamily: 'Outfit-SemiBold',
                        color: primaryColor,
                        letterSpacing: -0.1,
                      ),
                    ),
                  ],
                ),
              ),
              Spacer(),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: secondaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: secondaryColor.withOpacity(0.15),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  countText,
                  style: TextStyle(
                    fontSize: 11,
                    fontFamily: 'Outfit-Medium',
                    color: secondaryColor,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          ...services.map<Widget>((service) {
            return ServiceCard(
              service: service,
              onDelete: () => onDeleteService(service),
              iconColor: primaryColor,
            );
          }).toList(),
        ],
      ),
    );
  }
}

class ServiceCard extends StatelessWidget {
  final dynamic service;
  final VoidCallback onDelete;
  final Color iconColor;

  const ServiceCard({
    super.key,
    required this.service,
    required this.onDelete,
    required this.iconColor,
  });

  IconData _getServiceIcon(String serviceName) {
    final name = serviceName.toLowerCase();
    if (name.contains('fertiliz') || name.contains('feed')) {
      return Icons.eco;
    } else if (name.contains('prune') || name.contains('trim')) {
      return Icons.content_cut;
    } else if (name.contains('pest') || name.contains('spray')) {
      return Icons.bug_report;
    } else if (name.contains('repot') || name.contains('transplant')) {
      return Icons.workspaces;
    } else if (name.contains('indoor')) {
      return Icons.local_florist;
    } else if (name.contains('outdoor') || name.contains('garden')) {
      return Icons.nature;
    } else {
      return Icons.local_florist;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = service['service']['name'];
    final rate = service['rate'] ?? 0.0;

    // Calculate total price based on service type
    double totalPrice = 0.0;
    if (service.containsKey('totalPrice')) {
      totalPrice = service['totalPrice'].toDouble();
    } else {
      // Fallback calculation if needed
      totalPrice = rate;
    }

    return Container(
      margin: EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 8,
            offset: Offset(0, 2),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 3,
            offset: Offset(0, 1),
            spreadRadius: 0,
          ),
        ],
        border: Border.all(
          color: AppColors.neutralBeige.withOpacity(0.2),
          width: 0.5,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(_getServiceIcon(name), color: iconColor, size: 18),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringUtils.capitalizeWords(name),
                  style: TextStyle(
                    fontSize: 15,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.gray,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  '\$${totalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.primaryButton,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red.shade100, width: 0.5),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red.shade400,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedServicesSection extends StatelessWidget {
  final double screenHeight;
  final List<ServiceCategoryData> categories;

  const SelectedServicesSection({
    super.key,
    required this.screenHeight,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    final hasServices = categories.any(
      (category) => category.services.isNotEmpty,
    );

    if (!hasServices) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: screenHeight * 0.015),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SelectedServicesHeader(),
          SizedBox(height: 10),
          ...categories.where((category) => category.services.isNotEmpty).map((
            category,
          ) {
            return ServiceCategoryContainer(
              categoryName: category.name,
              categoryIcon: category.icon,
              primaryColor: category.primaryColor,
              secondaryColor: category.secondaryColor,
              countText: category.countText,
              services: category.services,
              onDeleteService: category.onDeleteService,
            );
          }).toList(),
        ],
      ),
    );
  }
}

class ServiceCategoryData {
  final String name;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final String countText;
  final List<dynamic> services;
  final Function(dynamic) onDeleteService;

  ServiceCategoryData({
    required this.name,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.countText,
    required this.services,
    required this.onDeleteService,
  });
}
