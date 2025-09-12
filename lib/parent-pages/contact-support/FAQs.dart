import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:leaf_em/services/auth_storage.dart';
import 'package:dio/dio.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  _FAQsScreenState createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredFaqs = [];

  // HTTP client and auth storage
  final HttpClient _httpClient = HttpClient.instance;
  final AuthStorage _authStorage = AuthStorage();

  // State management
  bool _isLoading = true;
  String? _errorMessage;
  Map<String, List<Map<String, dynamic>>> _groupedFaqs = {};

  // Icon mapping for different FAQ subjects
  IconData _getIconForSubject(String subject) {
    switch (subject.toLowerCase()) {
      case 'account':
        return Icons.account_circle;
      case 'support':
        return Icons.support_agent;
      case 'payment':
        return Icons.payment;
      case 'appointments':
        return Icons.schedule;
      case 'plants':
        return Icons.local_florist;
      case 'services':
        return Icons.room_service;
      case 'general':
        return Icons.help_outline;
      case 'booking':
        return Icons.book_online;
      case 'wallet':
        return Icons.account_balance_wallet;
      case 'profile':
        return Icons.person;
      case 'settings':
        return Icons.settings;
      case 'notifications':
        return Icons.notifications;
      case 'security':
        return Icons.security;
      case 'billing':
        return Icons.receipt;
      case 'technical':
        return Icons.build;
      default:
        return Icons.help_outline;
    }
  }

  final List<Map<String, dynamic>> faqs = [
    {
      "question": "How do I reset my password?",
      "answer":
          "Go to settings, click on 'Change Password', and follow the instructions. You'll receive an email with steps to create a new secure password.",
      "icon": Icons.lock_reset,
      "category": "Account",
    },
    {
      "question": "How can I contact customer support?",
      "answer":
          "You can contact us through email, live chat, or the 'Contact Support' section in the app. Our team is available 24/7 to help you.",
      "icon": Icons.support_agent,
      "category": "Support",
    },
    {
      "question": "Can I delete my account?",
      "answer":
          "Yes, go to 'Account Settings' and select 'Delete Account'. Please note: This action is irreversible and all your data will be permanently removed.",
      "icon": Icons.delete_forever,
      "category": "Account",
    },
    {
      "question": "How do I update my payment method?",
      "answer":
          "Navigate to 'Payment Settings' and update your card details securely. We use bank-level encryption to protect your financial information.",
      "icon": Icons.payment,
      "category": "Payment",
    },
    {
      "question": "How do I schedule a plant care appointment?",
      "answer":
          "Go to 'Book Appointment', select your preferred date and time, choose your plant care services, and confirm your booking. You'll receive instant confirmation.",
      "icon": Icons.schedule,
      "category": "Appointments",
    },
    {
      "question": "What if I need to cancel my appointment?",
      "answer":
          "You can cancel your appointment up to 24 hours before the scheduled time without any charges. Go to 'My Appointments' and select 'Cancel'.",
      "icon": Icons.cancel,
      "category": "Appointments",
    },
    {
      "question": "How do I add a new plant to my profile?",
      "answer":
          "Tap the '+' button on your Plants page, upload a photo of your plant, add details about its care needs, and save. Our AI will help identify your plant type.",
      "icon": Icons.add_circle,
      "category": "Plants",
    },
    {
      "question": "What services do plant sitters offer?",
      "answer":
          "Our certified plant sitters offer watering, pruning, repotting, pest control, fertilizing, and general plant health monitoring services.",
      "icon": Icons.local_florist,
      "category": "Services",
    },
  ];

  @override
  void initState() {
    super.initState();
    filteredFaqs = faqs; // Initialize with local data
    _searchController.addListener(_filterFAQs);
    _fetchFAQs();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterFAQs() {
    String searchTerm = _searchController.text.toLowerCase();
    setState(() {
      // Get all FAQs from the grouped data
      List<Map<String, dynamic>> allFaqs = [];
      _groupedFaqs.forEach((subject, faqsList) {
        allFaqs.addAll(faqsList);
      });

      // If no fetched data, use local data
      if (allFaqs.isEmpty) {
        allFaqs = faqs;
      }

      filteredFaqs =
          allFaqs.where((faq) {
            return faq["question"].toLowerCase().contains(searchTerm) ||
                faq["answer"].toLowerCase().contains(searchTerm) ||
                (faq["category"] ?? faq["subject"] ?? "")
                    .toLowerCase()
                    .contains(searchTerm);
          }).toList();
    });
  }

  Future<void> _fetchFAQs() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final accessToken = _authStorage.accessToken;
      if (accessToken == null) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'No authentication token found';
        });
        return;
      }

      print('Fetching FAQs from /faqs/grouped-by-subject endpoint...');
      print('Using auth token: ${accessToken.substring(0, 20)}...');

      final response = await _httpClient.dio.get(
        '/faqs/grouped-by-subject',
        options: _httpClient.getAuthOptions(),
      );

      print('FAQs API Response Status: ${response.statusCode}');
      print('FAQs API Response Data: ${response.data}');

      if (response.statusCode == 200) {
        final data = response.data;
        if (data != null && data is Map<String, dynamic>) {
          // Convert the grouped data to our expected format
          Map<String, List<Map<String, dynamic>>> groupedData = {};

          if (data['data'] != null && data['data'] is Map) {
            final groupedFaqsData = data['data'] as Map<String, dynamic>;

            groupedFaqsData.forEach((subject, faqsList) {
              if (faqsList is List) {
                // Process each FAQ item and add icon based on subject
                List<Map<String, dynamic>> processedFaqs =
                    faqsList.map((faq) {
                      Map<String, dynamic> processedFaq =
                          Map<String, dynamic>.from(faq);
                      processedFaq['icon'] = _getIconForSubject(subject);
                      processedFaq['category'] =
                          subject; // Add category field for consistency
                      return processedFaq;
                    }).toList();

                groupedData[subject] = processedFaqs;
              }
            });
          }

          setState(() {
            _groupedFaqs = groupedData;
            _isLoading = false;
            _errorMessage = null;
            // Update filtered FAQs with all fetched data initially
            _filterFAQs();
          });
        } else {
          setState(() {
            _isLoading = false;
            _errorMessage = 'Invalid response format';
          });
        }
      } else {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Failed to fetch FAQs: ${response.statusCode}';
        });
      }
    } on DioException catch (e) {
      print('DioException in _fetchFAQs: ${e.message}');
      print('Response data: ${e.response?.data}');

      setState(() {
        _isLoading = false;
        _errorMessage = e.response?.data['message'] ?? 'Network error occurred';
      });
    } catch (e) {
      print('Unexpected error in _fetchFAQs: $e');

      setState(() {
        _isLoading = false;
        _errorMessage = 'An unexpected error occurred';
      });
    }
  }

  Map<String, List<Map<String, dynamic>>> _groupFAQsByCategory() {
    // Group the filtered FAQs by category/subject
    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var faq in filteredFaqs) {
      String category = faq["category"] ?? faq["subject"] ?? "General";
      if (!grouped.containsKey(category)) {
        grouped[category] = [];
      }
      grouped[category]!.add(faq);
    }
    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final double screenHeight = MediaQuery.of(context).size.height;
    final double screenWidth = MediaQuery.of(context).size.width;
    final groupedFAQs = _groupFAQsByCategory();

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'FAQs',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          if (_errorMessage != null)
            IconButton(
              icon: Icon(Icons.refresh, color: Colors.white),
              onPressed: _fetchFAQs,
            ),
        ],
      ),
      body:
          _isLoading
              ? _buildLoadingWidget()
              : _errorMessage != null
              ? _buildErrorWidget()
              : SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    children: [
                      SizedBox(height: screenHeight * 0.01),

                      // Header Card
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              AppColors.mediumGreen,
                              AppColors.darkGreen,
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.help_outline,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Frequently Asked Questions",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontFamily: 'Unbounded-Bold',
                                    ),
                                  ),
                                  SizedBox(height: 4),
                                  Text(
                                    "Find answers to common questions",
                                    style: TextStyle(
                                      color: Colors.white.withOpacity(0.9),
                                      fontSize: 14,
                                      fontFamily: 'Outfit-Regular',
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),

                      // Search Bar
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(fontFamily: 'Outfit-Regular'),
                          decoration: InputDecoration(
                            hintText: "Search FAQs...",
                            hintStyle: TextStyle(
                              color: Colors.grey[500],
                              fontFamily: 'Outfit-Regular',
                            ),
                            prefixIcon: Icon(
                              Icons.search,
                              color: AppColors.mediumGreen,
                            ),
                            suffixIcon:
                                _searchController.text.isNotEmpty
                                    ? IconButton(
                                      icon: Icon(
                                        Icons.clear,
                                        color: Colors.grey,
                                      ),
                                      onPressed: () {
                                        _searchController.clear();
                                      },
                                    )
                                    : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),

                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.02),

                      // FAQ Categories
                      if (groupedFAQs.isEmpty)
                        _buildNoResultsWidget()
                      else
                        ...groupedFAQs.entries.map((entry) {
                          return _buildCategorySection(
                            entry.key,
                            entry.value,
                            screenWidth,
                            screenHeight,
                          );
                        }).toList(),
                    ],
                  ),
                ),
              ),
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
          ),
          SizedBox(height: 16),
          Text(
            "Loading FAQs...",
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 60, color: Colors.red[400]),
            SizedBox(height: 16),
            Text(
              "Failed to load FAQs",
              style: TextStyle(
                fontSize: 18,
                fontFamily: 'Outfit-SemiBold',
                color: Colors.red[600],
              ),
            ),
            SizedBox(height: 8),

            Text(
              _errorMessage ?? "An error occurred",
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
                fontFamily: 'Outfit-Regular',
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: _fetchFAQs,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mediumGreen,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: Text(
                "Retry",
                style: TextStyle(fontFamily: 'Outfit-SemiBold'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoResultsWidget() {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            "No FAQs found",
            style: TextStyle(
              fontSize: 18,
              fontFamily: 'Outfit-SemiBold',
              color: Colors.grey[600],
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Try searching with different keywords",
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
              fontFamily: 'Outfit-Regular',
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySection(
    String category,
    List<Map<String, dynamic>> faqs,
    double screenWidth,
    double screenHeight,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.mediumGreen.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            category,
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
        ),
        SizedBox(height: 12),
        ...faqs.map((faq) {
          return FAQItem(
            question: faq["question"],
            answer: faq["answer"],
            icon: faq["icon"] ?? _getIconForSubject(category),
          );
        }).toList(),
        SizedBox(height: screenHeight * 0.02),
      ],
    );
  }
}

class FAQItem extends StatefulWidget {
  final String question;
  final String answer;
  final IconData icon;

  const FAQItem({
    super.key,
    required this.question,
    required this.answer,
    required this.icon,
  });

  @override
  _FAQItemState createState() => _FAQItemState();
}

class _FAQItemState extends State<FAQItem> {
  bool isExpanded = false;

  void _toggleExpansion() {
    setState(() {
      isExpanded = !isExpanded;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: _toggleExpansion,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      widget.icon,
                      color: AppColors.mediumGreen,
                      size: 20,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.question,
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.mediumGreen,
                    size: 24,
                  ),
                ],
              ),
            ),
          ),
          if (isExpanded)
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 1,
                    color: Colors.grey[200],
                    margin: EdgeInsets.only(bottom: 12),
                  ),
                  Text(
                    widget.answer,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.gray,
                      fontFamily: 'Outfit-Regular',
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
