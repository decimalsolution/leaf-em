import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class FAQsScreen extends StatefulWidget {
  const FAQsScreen({super.key});

  @override
  _FAQsScreenState createState() => _FAQsScreenState();
}

class _FAQsScreenState extends State<FAQsScreen> with TickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> filteredFaqs = [];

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
    filteredFaqs = faqs;
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _animationController.forward();
    _searchController.addListener(_filterFAQs);
  }

  @override
  void dispose() {
    _animationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _filterFAQs() {
    String searchTerm = _searchController.text.toLowerCase();
    setState(() {
      filteredFaqs =
          faqs.where((faq) {
            return faq["question"].toLowerCase().contains(searchTerm) ||
                faq["answer"].toLowerCase().contains(searchTerm) ||
                faq["category"].toLowerCase().contains(searchTerm);
          }).toList();
    });
  }

  Map<String, List<Map<String, dynamic>>> _groupFAQsByCategory() {
    Map<String, List<Map<String, dynamic>>> grouped = {};
    for (var faq in filteredFaqs) {
      String category = faq["category"];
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
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenHeight * 0.25,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.mediumGreen,
            leading: IconButton(
              icon: Container(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AppColors.mediumGreen, AppColors.darkGreen],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: screenWidth * 0.05,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(height: screenHeight * 0.05),
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Row(
                            children: [
                              Container(
                                padding: EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.help_outline,
                                  color: Colors.white,
                                  size: 32,
                                ),
                              ),
                              SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "FAQs",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'Outfit-Bold',
                                      ),
                                    ),
                                    Text(
                                      "Find answers to common questions",
                                      style: TextStyle(
                                        color: Colors.white.withOpacity(0.9),
                                        fontSize: 16,
                                        fontFamily: 'Outfit-Light',
                                      ),
                                    ),
                                  ],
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
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.all(screenWidth * 0.05),
              child: Column(
                children: [
                  // Search Bar
                  FadeTransition(
                    opacity: _fadeAnimation,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: "Search FAQs...",
                          hintStyle: TextStyle(
                            color: Colors.grey[500],
                            fontFamily: 'Outfit-Light',
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            color: AppColors.mediumGreen,
                          ),
                          suffixIcon:
                              _searchController.text.isNotEmpty
                                  ? IconButton(
                                    icon: Icon(Icons.clear, color: Colors.grey),
                                    onPressed: () {
                                      _searchController.clear();
                                    },
                                  )
                                  : null,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),

                  // FAQ Categories
                  if (filteredFaqs.isEmpty)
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
        ],
      ),
    );
  }

  Widget _buildNoResultsWidget() {
    return Container(
      padding: EdgeInsets.all(40),
      child: Column(
        children: [
          Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            "No FAQs found",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: Colors.grey[600],
              fontFamily: 'Outfit-Medium',
            ),
          ),
          SizedBox(height: 8),
          Text(
            "Try searching with different keywords",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[500],
              fontFamily: 'Outfit-Light',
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
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.mediumGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              category,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
          ),
          SizedBox(height: 16),
          ...faqs.asMap().entries.map((entry) {
            int index = entry.key;
            Map<String, dynamic> faq = entry.value;
            return AnimatedContainer(
              duration: Duration(milliseconds: 300 + (index * 100)),
              child: FAQItem(
                question: faq["question"],
                answer: faq["answer"],
                icon: faq["icon"],
                index: index,
              ),
            );
          }).toList(),
          SizedBox(height: screenHeight * 0.03),
        ],
      ),
    );
  }
}

class FAQItem extends StatefulWidget {
  final String question;
  final String answer;
  final IconData icon;
  final int index;

  const FAQItem({
    super.key,
    required this.question,
    required this.answer,
    required this.icon,
    required this.index,
  });

  @override
  _FAQItemState createState() => _FAQItemState();
}

class _FAQItemState extends State<FAQItem> with SingleTickerProviderStateMixin {
  bool isExpanded = false;
  late AnimationController _controller;
  late Animation<double> _expandAnimation;
  late Animation<double> _iconRotation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _expandAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );
    _iconRotation = Tween<double>(
      begin: 0.0,
      end: 0.5,
    ).animate(_expandAnimation);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpansion() {
    setState(() {
      isExpanded = !isExpanded;
      if (isExpanded) {
        _controller.forward();
      } else {
        _controller.reverse();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            InkWell(
              onTap: _toggleExpansion,
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: EdgeInsets.all(20),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.mediumGreen.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        widget.icon,
                        color: AppColors.mediumGreen,
                        size: 24,
                      ),
                    ),
                    SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        widget.question,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                          fontFamily: 'Outfit-SemiBold',
                        ),
                      ),
                    ),
                    RotationTransition(
                      turns: _iconRotation,
                      child: Icon(
                        Icons.keyboard_arrow_down,
                        color: AppColors.mediumGreen,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizeTransition(
              sizeFactor: _expandAnimation,
              child: Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(20, 0, 20, 20),
                decoration: BoxDecoration(color: Colors.grey[50]),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 1,
                      color: Colors.grey[200],
                      margin: EdgeInsets.only(bottom: 16),
                    ),
                    Text(
                      widget.answer,
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey[700],
                        fontFamily: 'Outfit-Regular',
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
