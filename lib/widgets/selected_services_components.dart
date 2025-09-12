import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/utils/string_utils.dart';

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
      margin: EdgeInsets.only(bottom: 6),
      padding: EdgeInsets.symmetric(vertical: 10, horizontal: 10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor.withOpacity(0.04),
            primaryColor.withOpacity(0.02),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: primaryColor.withOpacity(0.12), width: 0.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      primaryColor.withOpacity(0.1),
                      primaryColor.withOpacity(0.05),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.2),
                    width: 0.5,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(categoryIcon, size: 12, color: primaryColor),
                    SizedBox(width: 5),
                    Text(
                      categoryName,
                      style: TextStyle(
                        fontSize: 12,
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
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: primaryColor.withOpacity(0.15),
                    width: 0.5,
                  ),
                ),
                child: Text(
                  countText,
                  style: TextStyle(
                    fontSize: 10,
                    fontFamily: 'Outfit-Medium',
                    color: primaryColor,
                    letterSpacing: -0.1,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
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
      margin: EdgeInsets.only(bottom: 4),
      padding: EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 6,
            offset: Offset(0, 1),
            spreadRadius: 0,
          ),
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 2,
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
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(_getServiceIcon(name), color: iconColor, size: 16),
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  StringUtils.capitalizeWords(name),
                  style: TextStyle(
                    fontSize: 13,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.gray,
                    letterSpacing: -0.2,
                  ),
                ),
                SizedBox(height: 1),
                Text(
                  '\$${totalPrice.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 12,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.mediumGreen,
                    letterSpacing: -0.1,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onDelete,
            child: Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.red.shade50,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.red.shade100, width: 0.5),
              ),
              child: Icon(
                Icons.delete_outline,
                color: Colors.red.shade400,
                size: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SelectedServicesSection extends StatefulWidget {
  final double screenHeight;
  final List<ServiceCategoryData> categories;

  const SelectedServicesSection({
    super.key,
    required this.screenHeight,
    required this.categories,
  });

  @override
  State<SelectedServicesSection> createState() =>
      _SelectedServicesSectionState();
}

class _SelectedServicesSectionState extends State<SelectedServicesSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final hasServices = widget.categories.any(
      (category) => category.services.isNotEmpty,
    );

    if (!hasServices) return SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(vertical: widget.screenHeight * 0.01),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.lightGreen.withOpacity(0.05),
              AppColors.mediumGreen.withOpacity(0.02),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.lightGreen.withOpacity(0.2),
            width: 0.5,
          ),
        ),
        child: Column(
          children: [
            // Accordion Header
            Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                onTap: () {
                  setState(() {
                    _isExpanded = !_isExpanded;
                  });
                },
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          Icons.list_alt,
                          color: AppColors.lightGreen,
                          size: 18,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Selected Additional Services",
                              style: TextStyle(
                                fontSize: 16,
                                fontFamily: 'Outfit-Bold',
                                color: AppColors.darkGreen,
                                letterSpacing: -0.2,
                              ),
                            ),
                            Text(
                              "${widget.categories.fold<int>(0, (sum, category) => sum + category.services.length)} services selected",
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.gray.withOpacity(0.8),
                                fontFamily: 'Outfit-Medium',
                                letterSpacing: -0.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Icon(
                          _isExpanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          color: AppColors.lightGreen,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // Accordion Content
            if (_isExpanded) ...[
              Divider(
                color: AppColors.lightGreen.withOpacity(0.2),
                height: 1,
                indent: 16,
                endIndent: 16,
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Column(
                  children:
                      widget.categories
                          .where((category) => category.services.isNotEmpty)
                          .map((category) {
                            return ServiceCategoryContainer(
                              categoryName: category.name,
                              categoryIcon: category.icon,
                              primaryColor: category.primaryColor,
                              secondaryColor: category.secondaryColor,
                              countText: category.countText,
                              services: category.services,
                              onDeleteService: category.onDeleteService,
                            );
                          })
                          .toList(),
                ),
              ),
            ],
          ],
        ),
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
