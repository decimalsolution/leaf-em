import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:dio/dio.dart';

class PrivacyPolicyScreen extends StatefulWidget {
  final String title;
  final String url;

  const PrivacyPolicyScreen({
    super.key,
    required this.title,
    required this.url,
  });

  @override
  _PrivacyPolicyScreenState createState() => _PrivacyPolicyScreenState();
}

class _PrivacyPolicyScreenState extends State<PrivacyPolicyScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // API related state
  bool _isLoading = true;
  String? _errorMessage;
  String _privacyContent = '';
  String _privacyTitle = 'Privacy Policy';

  // HTTP client
  final Dio _dio = HttpClient.instance.dio;

  final String _privacyPolicyHtml = '''
    <h1>Privacy Policy</h1>
    <p><strong>Leaf'Em, Inc. Privacy Policy</strong></p>
    <p>This Privacy Policy was last modified on August 22, 2023.</p>
    <p>This Privacy Policy (this "<strong>Privacy Policy</strong>") describes the treatment of information provided or collected on any Leaf'Em Platforms operated by Leaf'Em, Inc., a Texas corporation, and its parent, subsidiaries, and affiliated companies (collectively, "<strong>Leaf'Em</strong>," "<strong>we</strong>," "<strong>us</strong>," or "<strong>our</strong>"). The purpose of this Privacy Policy is to describe how we collect, share and secure information provided by you or obtained from you. Therefore, before you provide us with any information, including Personal Information (as defined in Section 1 below), you should read through this Privacy Policy in its entirety and understand its terms. We may update this Privacy Policy from time to time in accordance with Section 12 below. We encourage you to review the terms of this Privacy Policy frequently for modifications. Ultimately, our goal is to provide a Privacy Policy that is transparent in how we handle your information.</p>

    <h2>TABLE OF CONTENTS</h2>
    <ol>
      <li>INFORMATION WE COLLECT</li>
      <li>PAYMENT AND TAX INFORMATION</li>
      <li>BACKGROUND CHECKS</li>
      <li>HOW WE COLLECT YOUR INFORMATION AND COOKIES</li>
      <li>WHAT WE DO WITH YOUR INFORMATION</li>
      <li>SHARING YOUR INFORMATION</li>
      <li>LINKS TO OTHER WEBSITES</li>
      <li>YOUR CONTROLS AND CHOICES</li>
      <li>SECURITY MEASURES</li>
      <li>TRANSFER OF YOUR INFORMATION</li>
      <li>CHILDREN</li>
      <li>CHANGES TO THIS PRIVACY POLICY</li>
      <li>NOTICE TO CALIFORNIA RESIDENTS</li>
      <li>CALIFORNIA DO NOT TRACK NOTICE DISCLOSURES</li>
      <li>ADDITIONAL INFORMATION FOR CALIFORNIA RESIDENTS</li>
      <li>CONTACT US</li>
      <li>GENERAL TERMS</li>
    </ol>

    <h2>1. INFORMATION WE COLLECT</h2>
    <p>When using the Platforms, you may choose to provide Leaf'Em with information about yourself which is "personally identifiable information." The term "personally identifiable information" means information that is collected, by which you may be personally identified, such as your first and last name, date of birth, address, e-mail, phone number, location, social security or social insurance number, and any other information that you provide to us (the "<strong>Personal Information</strong>"). Your use of the Platforms may also entail you providing information that is not Personal Information, meaning that such information is not connected to your name and is, therefore, anonymous information and which does not identify and cannot reasonably be used to identify an individual User. It is your choice whether to provide us with Personal Information and the provision of such Personal Information is not required when visiting the Platforms. However, if you provide us with Personal Information, such as by creating an account, we may store that Personal Information and we may then contact you from time to time.</p>
    <p>Some examples of the information we may collect while you are using our Platforms are as follows:</p>
    <ul>
      <li>Information necessary to create an account, edit your profile, or list your Plant Care Services</li>
      <li>Payment information, such as credit card information and the total amount for Plant Care Services purchased</li>
      <li>Location information when you visit our Platforms, including location information either provided by a mobile device interacting with our Platforms (including through beacon technologies) or associated with your IP address, where we are permitted by law to process this information</li>
      <li>Usage, viewing, and technical data, including your device identifier or IP address, when you visit our Platforms, or open communications that we may send you</li>
    </ul>

    <h2>2. PAYMENT AND TAX INFORMATION</h2>
    <p>Although payment card transactions are processed by our third-party payment processor, we may collect payment information you provide to us, such as the date and time of a transaction, the total amount, and your payment card information.</p>
    <p>If you are a Plant Sitter, we and our third-party payment processor may also collect certain payment disbursement information, as well as your tax identification number, in order to distribute your revenue for the Plant Care Services you provide to Plant Parents through our Platforms.</p>

    <h2>3. BACKGROUND CHECKS</h2>
    <p>If you are creating an account to become a Plant Sitter, we may collect certain sensitive personal information from you, such as your social security or social insurance number, for purposes of verifying your identity, verifying your information, and reviewing local and court records.</p>

    <h2>4. HOW WE COLLECT YOUR INFORMATION AND COOKIES</h2>
    <p><strong>a. GOOGLE ANALYTICS</strong>. Our Platforms may use Google Analytics to help us understand how visitors engage with our Platforms. Your web browser will automatically send certain information to Google such as your IP address. Google may also set cookies on your web browser or collect cookies that are already there. For further information on how Google uses data when you use our Platforms, you may visit <a href="http://www.google.com/policies/privacy/partners/">www.google.com/policies/privacy/partners/</a>.</p>
    <p><strong>b. LOG DATA</strong>. We may collect information through statistical packages such as Google Analytics to analyze trends in how our Platforms are accessed and utilized. This log of data may include without limitation information such as your computer's internet protocol ("IP") address, geographic location, browser type, browser version, internet service provider, device type, the pages of our Platforms that you visit, the time and date stamp of your visit, the time spent on those pages, how you have interacted with our Platforms, and keywords used to find our Platforms via various search engines. This information is anonymous and cannot be directly linked to individual Users. We may use it to identify high and low levels of interaction with our Platforms, identify and respond to problem areas on our Platforms, analyze trends, determine the effectiveness of any of our promotional campaigns, and to evaluate, improve, and customize User experience with our Platforms.</p>
    <p><strong>c. COOKIES</strong>. We also collect information through technology such as cookies (which is information stored on your computer or mobile device by your browser to save your preferences while you are visiting our Platforms) and web beacons (small pieces of data that are embedded in images on the pages of our Platforms) when you visit our Platforms. This tracking data is used for many purposes including, for example, to provide useful features to simplify your experience when you return to our Platforms, usage patterns and location, to monitor and evaluate the use and operation of our Platforms, and to analyze traffic to-and-from the Platforms. We may associate this tracking data with your account or the like, in which case we will treat it as Personal Information. If you choose, you can set your browser to reject cookies or you can manually delete individual cookies or all the cookies on your computer or mobile device by following your browser's help file directions. Please be aware that, if you opt out from and do not agree to certain cookies, your experience on our Platforms may be diminished and some features may not work as intended depending on the cookie.</p>

    <h2>5. WHAT WE DO WITH YOUR INFORMATION</h2>
    <p>Leaf'Em may use any information, including Personal Information, provided by you on our Platforms for the following purposes:</p>
    <ul>
      <li>To provide, maintain and optimize our services connected to your use on our Platforms</li>
      <li>To review, approve, create and your account</li>
      <li>To conduct a background check prior on prospective Plant Sitters before the Plant Sitter can list its Plant Care Services on our Platforms</li>
      <li>To manage and monitor your account and registration of your account</li>
      <li>To contact you by email, telephone, text message, or other equivalent forms of electronic communication, such as mobile application's push notifications regarding updates or information communications related to the services connected to our Platforms and your account. <strong>By submitting your email and/or phone number to us, you consent to RECEIVING email, phone calls and/or text messages from Leaf'Em.</strong></li>
      <li>To provide you with news and other general information we think will be of interest to you</li>
      <li>To communicate contests, sweepstakes and promotions and processing and delivering entries and rewards, if any</li>
      <li>To attend and manage any of your comments, questions, and requests to us</li>
      <li>To facilitate and process transactions and send you related information, including booking and payment confirmations and tax documentation (where required)</li>
      <li>To facilitate revenue distribution to Plant Sitters and for related accounting purposes</li>
      <li>To create a payment disbursement account with our third-party payment processor on your behalf</li>
      <li>For other purposes, consistent with federal, state and local laws that may be available to you, such as location information, computer and connection information, statistics on page views, traffic to and from the Leaf'Em Platforms, advertisement data, IP address data, Page URL and timestamp</li>
      <li>To personalize content and experiences</li>
      <li>To optimize or improve our services and operations</li>
      <li>To notify you about changes to our Platforms or services we offer or provide though it</li>
      <li>To identify usage trends and determine the effectiveness of any of our advertising and/or promotional campaigns and to evaluate, improve, and customize your experience with our services, Platforms and marketing efforts</li>
      <li>To notify you about changes to your account</li>
      <li>To carry out our obligations and enforce our rights arising from any contracts entered between you and us</li>
      <li>To respond to your feedback, comments, and concerns regarding your use of our Platforms or your account</li>
      <li>To detect, investigate and prevent harmful activities that may violate our Terms of Service, this Privacy Policy, or be illegal</li>
      <li>To fulfill any other purpose for which you provide</li>
      <li>To collect aggregated statistical information for purposes of improving our services. This data does not contain Personal Information. An example might be location data, mouse movements or links clicked that might be used to improve our User experience</li>
    </ul>

    <h2>6. SHARING YOUR INFORMATION</h2>
    <p>Personal Information about our customers is important to us and we are not in the business of selling this Personal Information to others. We share Personal Information only as set forth below:</p>
    <ul>
      <li><strong>Plant Sitters</strong>. We share certain Plant Sitter information so Plant Parents can use their independent judgement before engaging any Plant Sitters</li>
      <li><strong>Plant Parents</strong>. We share certain Plant Parent Information with Plant Sitters once an Appointment is accepted by the Plant Sitter so the parties can engage with one another and the Plant Sitter can provide Plant Care Services at the Plant Parent's designated address</li>
      <li><strong>Internal Process/Employees</strong>. Leaf'Em allows a limited number of employees to have access to your Personal Information. These employees are trained on our security practices and are deeply committed to maintaining your privacy. They are authorized to access your account information on an "as-needed" basis to provide technical support, or at your request</li>
      <li><strong>Service Providers</strong>. We may disclose Personal Information we collect from you to service providers, contractors, and other parties we use to support our business and who are bound by contractual obligations to keep Personal Information confidential and use it only for the purposes for which we disclose it to them</li>
      <li><strong>Law Enforcement</strong>. We may report to law enforcement agencies any activities that we reasonably believe to be unlawful, or that we reasonably believe may aid a law enforcement investigation into unlawful activity. In addition, we reserve the right to release your Personal Information to law enforcement agencies if we determine, in our sole judgment, that either you have violated our policies, or the release of your Personal Information may protect the rights, property, or safety of Leaf'Em or another person</li>
      <li><strong>Legal Process</strong>. We may share your information with others as required by, or permitted by, law. This may include sharing your Personal Information with government entities, or third parties in response to subpoenas, court orders, other legal process, or as we believe is necessary to exercise our legal rights, to defend against legal claims that have been brought against us, or to defend against possible legal claims that we determine in our sole discretion might be brought against us</li>
    </ul>

    <h2>7. YOUR CONTROLS AND CHOICES</h2>
    <p>We provide you with the ability to exercise certain controls and choices regarding our collection, use, and sharing of your Personal Information as described in this Section 7 below:</p>
    <ul>
      <li>You may correct, update, and delete your registration account except as otherwise prohibited by our Platforms</li>
      <li>You may change your choices for subscriptions, newsletters, notifications and/or alerts</li>
      <li>You may choose whether to receive offers, promotions, newsletters, and other marketing and advertising messages from us</li>
      <li>You may choose whether we share your Personal Information with other companies so they can send you offers and promotions about their products and services</li>
      <li>You may choose whether to receive targeted advertising from many advertising networks, data exchanges, marketing analytics and other service providers</li>
      <li>You may request access to the Personal Information we hold about you, including any Personal Information that we amend or delete</li>
      <li>You may set your browser to refuse all or some browser cookies, or to alert you when cookies are being sent</li>
    </ul>

    <h2>8. SECURITY MEASURES</h2>
    <p>The security, integrity and confidentiality of your information, including your Personal Information, is extremely important to us. We take all reasonable and appropriate measures to secure your Personal Information once we receive it, and to help prevent it from being disclosed to individuals who are not described in this Privacy Policy. Please be aware though that, despite our best efforts, no security measures are perfect or impenetrable and, therefore, we cannot guarantee that Personal Information will remain secure in all circumstances. While we strive to use commercially acceptable means to protect Personal Information, we cannot guarantee its absolute security.</p>

    <h2>9. CHILDREN</h2>
    <p>Leaf'Em is committed to protecting the online privacy of children and making the internet safe. We do not provide services to children, or knowingly collect or solicit Personal Information from children under 18 years of age. Any communication we get that is identified as being from a child under 18 will not be kept by Leaf'Em. We encourage parents or guardians of children under 18 to regularly check and monitor their children's use of email and other activities online.</p>

    <h2>10. CONTACT US</h2>
    <p>If you have any questions about our Privacy Policy, you can contact us at <a href="mailto:support@leafemapp.com">support@leafemapp.com</a>. If we need, or are required, to contact you concerning any event that involves your Personal Information, we may do so by email or telephone.</p>

    <p>Last modified: August 22, 2023</p>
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
    _fetchPrivacyPolicy();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Fetches privacy policy from the API
  Future<void> _fetchPrivacyPolicy() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await _dio.get('/legal-documents/public/privacy-policy');

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        if (data != null) {
          setState(() {
            _privacyTitle = data['title'] ?? 'Privacy Policy';
            _privacyContent = data['content'] ?? _privacyPolicyHtml;
            _isLoading = false;
          });
        } else {
          setState(() {
            _errorMessage = 'No content available';
            _isLoading = false;
          });
        }
      } else {
        setState(() {
          _errorMessage = 'Failed to load privacy policy';
          _isLoading = false;
        });
      }
    } on DioException catch (e) {
      setState(() {
        _errorMessage = e.response?.data['message'] ?? 'Network error occurred';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'An unexpected error occurred';
        _isLoading = false;
      });
    }
  }

  /// Retry method for failed API calls
  void _retryFetch() {
    _fetchPrivacyPolicy();
  }

  /// Builds the loading state UI
  Widget _buildLoadingState(double screenWidth, double screenHeight) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: screenWidth * 0.8,
            height: screenHeight * 0.3,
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
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppColors.darkGreen,
                  ),
                  strokeWidth: 3,
                ),
                const SizedBox(height: 24),
                Text(
                  'Loading Privacy Policy...',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Medium',
                    color: AppColors.darkGreen,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Please wait while we fetch the latest content.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontFamily: 'Outfit-Regular',
                    color: AppColors.gray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Builds the error state UI
  Widget _buildErrorState(double screenWidth, double screenHeight) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(screenWidth * 0.05),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(screenWidth * 0.06),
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
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.error_outline,
                      size: 48,
                      color: Colors.red[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Unable to Load Content',
                    style: TextStyle(
                      fontSize: 22,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _errorMessage ??
                        'An error occurred while loading the privacy policy.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.gray,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _retryFetch,
                          icon: const Icon(Icons.refresh, color: Colors.white),
                          label: const Text(
                            'Try Again',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.darkGreen,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            setState(() {
                              _privacyContent = _privacyPolicyHtml;
                              _errorMessage = null;
                              _isLoading = false;
                            });
                          },
                          icon: Icon(
                            Icons.description,
                            color: AppColors.darkGreen,
                          ),
                          label: Text(
                            'Use Offline',
                            style: TextStyle(
                              color: AppColors.darkGreen,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            side: BorderSide(color: AppColors.darkGreen),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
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
      title: Row(
        children: [
          Expanded(
            child: Text(
              widget.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontFamily: 'Unbounded-Bold',
              ),
            ),
          ),
          if (_isLoading)
            Container(
              margin: const EdgeInsets.only(left: 8),
              child: const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
        ],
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
    if (_isLoading) {
      return _buildLoadingState(screenWidth, screenHeight);
    } else if (_errorMessage != null) {
      return _buildErrorState(screenWidth, screenHeight);
    } else {
      return RefreshIndicator(
        onRefresh: _fetchPrivacyPolicy,
        color: AppColors.darkGreen,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            children: [
              _buildHeroSection(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.03),
              _buildPrivacyCard(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.03),
              _buildSummaryCard(screenWidth),
            ],
          ),
        ),
      );
    }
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
            AppColors.mediumGreen.withOpacity(0.8),
            AppColors.lightGreen.withOpacity(0.9),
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
                    Icons.privacy_tip_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _privacyTitle,
                  style: TextStyle(
                    fontSize: 24,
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
                  'Your privacy is our priority 🔐',
                  style: TextStyle(
                    fontSize: 14,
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

  Widget _buildPrivacyCard(double screenWidth, double screenHeight) {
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
          // Header section
          Container(
            width: double.infinity,
            height: screenHeight * 0.15,
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Stack(
              children: [
                // Background pattern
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
                        Icon(
                          Icons.security,
                          size: 24,
                          color: AppColors.mediumGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Data Protection',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          Icons.shield,
                          size: 24,
                          color: AppColors.darkGreen,
                        ),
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
              data:
                  _privacyContent.isNotEmpty
                      ? _privacyContent
                      : _privacyPolicyHtml,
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
                  margin: Margins.only(bottom: 16),
                  textAlign: TextAlign.center,
                ),
                "h2": Style(
                  fontSize: FontSize(18),
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                  margin: Margins.only(top: 16, bottom: 8),
                ),
                "p": Style(
                  fontSize: FontSize(14),
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.neutralGray,
                  margin: Margins.only(bottom: 12),
                  lineHeight: const LineHeight(1.5),
                ),
                "strong": Style(
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                ),
                "a": Style(
                  color: AppColors.lightGreen,
                  textDecoration: TextDecoration.underline,
                ),
                "ul": Style(
                  margin: Margins.only(bottom: 12),
                  padding: HtmlPaddings.only(left: 20),
                ),
                "ol": Style(
                  margin: Margins.only(bottom: 12),
                  padding: HtmlPaddings.only(left: 20),
                ),
                "li": Style(
                  fontSize: FontSize(14),
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.neutralGray,
                  margin: Margins.only(bottom: 6),
                  lineHeight: const LineHeight(1.5),
                ),
                "hr": Style(
                  margin: Margins.only(top: 12, bottom: 12),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.gray.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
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
            AppColors.mediumGreen.withOpacity(0.15),
            AppColors.lightGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.mediumGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.mediumGreen.withOpacity(0.1),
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
            child: Icon(
              Icons.privacy_tip_outlined,
              size: 36,
              color: AppColors.mediumGreen,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Your Privacy Matters',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'We\'re committed to protecting your personal information.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This policy explains how we collect, use, and safeguard your data to provide you with the best possible experience.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-Regular',
              color: AppColors.gray,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.lightGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Questions about privacy? Email us at support@leafemapp.com',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class PrivacyPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..style = PaintingStyle.fill;

    // Draw some simple privacy-themed shapes
    final path = Path();

    // Draw shield patterns
    for (int i = 0; i < 4; i++) {
      final double x = (size.width / 5) * (i + 1);
      final double y = size.height * 0.3 + (i.isEven ? 10 : -10);

      // Draw shield shape
      path.moveTo(x, y);
      path.lineTo(x - 10, y - 15);
      path.lineTo(x + 10, y - 15);
      path.lineTo(x, y);
      path.lineTo(x - 8, y + 12);
      path.lineTo(x + 8, y + 12);
      path.lineTo(x, y);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
