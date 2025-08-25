import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:leaf_em/app-colors.dart';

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

  final String _privacyPolicyHtml = '''
    <h1 style="color: #375B2E; font-size: 24px; font-weight: bold; margin-bottom: 24px; text-align: center;">
      Privacy Policy
    </h1>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 20px;">
      <strong>Leaf'Em, Inc. Privacy Policy</strong>
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 20px;">
      This Privacy Policy was last modified on August 22, 2023.
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 20px;">
      This Privacy Policy (this "<strong>Privacy Policy</strong>") describes the treatment of information provided or collected on any Leaf'Em Platforms operated by Leaf'Em, Inc., a Texas corporation, and its parent, subsidiaries, and affiliated companies (collectively, "<strong>Leaf'Em</strong>," "<strong>we</strong>," "<strong>us</strong>," or "<strong>our</strong>"). The purpose of this Privacy Policy is to describe how we collect, share and secure information provided by you or obtained from you. Therefore, before you provide us with any information, including Personal Information (as defined in Section 1 below), you should read through this Privacy Policy in its entirety and understand its terms. We may update this Privacy Policy from time to time in accordance with Section 12 below. We encourage you to review the terms of this Privacy Policy frequently for modifications. Ultimately, our goal is to provide a Privacy Policy that is transparent in how we handle your information.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      TABLE OF CONTENTS
    </h2>
    <ol style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 20px; padding-left: 20px;">
      <li style="margin-bottom: 6px;">INFORMATION WE COLLECT</li>
      <li style="margin-bottom: 6px;">PAYMENT AND TAX INFORMATION</li>
      <li style="margin-bottom: 6px;">BACKGROUND CHECKS</li>
      <li style="margin-bottom: 6px;">HOW WE COLLECT YOUR INFORMATION AND COOKIES</li>
      <li style="margin-bottom: 6px;">WHAT WE DO WITH YOUR INFORMATION</li>
      <li style="margin-bottom: 6px;">SHARING YOUR INFORMATION</li>
      <li style="margin-bottom: 6px;">LINKS TO OTHER WEBSITES</li>
      <li style="margin-bottom: 6px;">YOUR CONTROLS AND CHOICES</li>
      <li style="margin-bottom: 6px;">SECURITY MEASURES</li>
      <li style="margin-bottom: 6px;">TRANSFER OF YOUR INFORMATION</li>
      <li style="margin-bottom: 6px;">CHILDREN</li>
      <li style="margin-bottom: 6px;">CHANGES TO THIS PRIVACY POLICY</li>
      <li style="margin-bottom: 6px;">NOTICE TO CALIFORNIA RESIDENTS</li>
      <li style="margin-bottom: 6px;">CALIFORNIA DO NOT TRACK NOTICE DISCLOSURES</li>
      <li style="margin-bottom: 6px;">ADDITIONAL INFORMATION FOR CALIFORNIA RESIDENTS</li>
      <li style="margin-bottom: 6px;">CONTACT US</li>
      <li style="margin-bottom: 6px;">GENERAL TERMS</li>
    </ol>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      1. INFORMATION WE COLLECT
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      When using the Platforms, you may choose to provide Leaf'Em with information about yourself which is "personally identifiable information." The term "personally identifiable information" means information that is collected, by which you may be personally identified, such as your first and last name, date of birth, address, e-mail, phone number, location, social security or social insurance number, and any other information that you provide to us (the "<strong>Personal Information</strong>"). Your use of the Platforms may also entail you providing information that is not Personal Information, meaning that such information is not connected to your name and is, therefore, anonymous information and which does not identify and cannot reasonably be used to identify an individual User. It is your choice whether to provide us with Personal Information and the provision of such Personal Information is not required when visiting the Platforms. However, if you provide us with Personal Information, such as by creating an account, we may store that Personal Information and we may then contact you from time to time.
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 12px;">
      Some examples of the information we may collect while you are using our Platforms are as follows:
    </p>
    <ul style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px; padding-left: 20px;">
      <li style="margin-bottom: 8px;">Information necessary to create an account, edit your profile, or list your Plant Care Services</li>
      <li style="margin-bottom: 8px;">Payment information, such as credit card information and the total amount for Plant Care Services purchased</li>
      <li style="margin-bottom: 8px;">Location information when you visit our Platforms, including location information either provided by a mobile device interacting with our Platforms (including through beacon technologies) or associated with your IP address, where we are permitted by law to process this information</li>
      <li style="margin-bottom: 8px;">Usage, viewing, and technical data, including your device identifier or IP address, when you visit our Platforms, or open communications that we may send you</li>
    </ul>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      2. PAYMENT AND TAX INFORMATION
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      Although payment card transactions are processed by our third-party payment processor, we may collect payment information you provide to us, such as the date and time of a transaction, the total amount, and your payment card information.
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      If you are a Plant Sitter, we and our third-party payment processor may also collect certain payment disbursement information, as well as your tax identification number, in order to distribute your revenue for the Plant Care Services you provide to Plant Parents through our Platforms.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      3. BACKGROUND CHECKS
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      If you are creating an account to become a Plant Sitter, we may collect certain sensitive personal information from you, such as your social security or social insurance number, for purposes of verifying your identity, verifying your information, and reviewing local and court records.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      4. HOW WE COLLECT YOUR INFORMATION AND COOKIES
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      <strong>a. GOOGLE ANALYTICS</strong>. Our Platforms may use Google Analytics to help us understand how visitors engage with our Platforms. Your web browser will automatically send certain information to Google such as your IP address. Google may also set cookies on your web browser or collect cookies that are already there. For further information on how Google uses data when you use our Platforms, you may visit <a href="http://www.google.com/policies/privacy/partners/" style="color: #7FB069;">www.google.com/policies/privacy/partners/</a>.
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      <strong>b. LOG DATA</strong>. We may collect information through statistical packages such as Google Analytics to analyze trends in how our Platforms are accessed and utilized. This log of data may include without limitation information such as your computer's internet protocol ("IP") address, geographic location, browser type, browser version, internet service provider, device type, the pages of our Platforms that you visit, the time and date stamp of your visit, the time spent on those pages, how you have interacted with our Platforms, and keywords used to find our Platforms via various search engines. This information is anonymous and cannot be directly linked to individual Users. We may use it to identify high and low levels of interaction with our Platforms, identify and respond to problem areas on our Platforms, analyze trends, determine the effectiveness of any of our promotional campaigns, and to evaluate, improve, and customize User experience with our Platforms.
    </p>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      <strong>c. COOKIES</strong>. We also collect information through technology such as cookies (which is information stored on your computer or mobile device by your browser to save your preferences while you are visiting our Platforms) and web beacons (small pieces of data that are embedded in images on the pages of our Platforms) when you visit our Platforms. This tracking data is used for many purposes including, for example, to provide useful features to simplify your experience when you return to our Platforms, usage patterns and location, to monitor and evaluate the use and operation of our Platforms, and to analyze traffic to-and-from the Platforms. We may associate this tracking data with your account or the like, in which case we will treat it as Personal Information. If you choose, you can set your browser to reject cookies or you can manually delete individual cookies or all the cookies on your computer or mobile device by following your browser's help file directions. Please be aware that, if you opt out from and do not agree to certain cookies, your experience on our Platforms may be diminished and some features may not work as intended depending on the cookie.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      5. WHAT WE DO WITH YOUR INFORMATION
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 12px;">
      Leaf'Em may use any information, including Personal Information, provided by you on our Platforms for the following purposes:
    </p>
    <ul style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px; padding-left: 20px;">
      <li style="margin-bottom: 8px;">To provide, maintain and optimize our services connected to your use on our Platforms</li>
      <li style="margin-bottom: 8px;">To review, approve, create and your account</li>
      <li style="margin-bottom: 8px;">To conduct a background check prior on prospective Plant Sitters before the Plant Sitter can list its Plant Care Services on our Platforms</li>
      <li style="margin-bottom: 8px;">To manage and monitor your account and registration of your account</li>
      <li style="margin-bottom: 8px;">To contact you by email, telephone, text message, or other equivalent forms of electronic communication, such as mobile application's push notifications regarding updates or information communications related to the services connected to our Platforms and your account. <strong>By submitting your email and/or phone number to us, you consent to RECEIVING email, phone calls and/or text messages from Leaf'Em.</strong></li>
      <li style="margin-bottom: 8px;">To provide you with news and other general information we think will be of interest to you</li>
      <li style="margin-bottom: 8px;">To communicate contests, sweepstakes and promotions and processing and delivering entries and rewards, if any</li>
      <li style="margin-bottom: 8px;">To attend and manage any of your comments, questions, and requests to us</li>
      <li style="margin-bottom: 8px;">To facilitate and process transactions and send you related information, including booking and payment confirmations and tax documentation (where required)</li>
      <li style="margin-bottom: 8px;">To facilitate revenue distribution to Plant Sitters and for related accounting purposes</li>
      <li style="margin-bottom: 8px;">To create a payment disbursement account with our third-party payment processor on your behalf</li>
      <li style="margin-bottom: 8px;">For other purposes, consistent with federal, state and local laws that may be available to you, such as location information, computer and connection information, statistics on page views, traffic to and from the Leaf'Em Platforms, advertisement data, IP address data, Page URL and timestamp</li>
      <li style="margin-bottom: 8px;">To personalize content and experiences</li>
      <li style="margin-bottom: 8px;">To optimize or improve our services and operations</li>
      <li style="margin-bottom: 8px;">To notify you about changes to our Platforms or services we offer or provide though it</li>
      <li style="margin-bottom: 8px;">To identify usage trends and determine the effectiveness of any of our advertising and/or promotional campaigns and to evaluate, improve, and customize your experience with our services, Platforms and marketing efforts</li>
      <li style="margin-bottom: 8px;">To notify you about changes to your account</li>
      <li style="margin-bottom: 8px;">To carry out our obligations and enforce our rights arising from any contracts entered between you and us</li>
      <li style="margin-bottom: 8px;">To respond to your feedback, comments, and concerns regarding your use of our Platforms or your account</li>
      <li style="margin-bottom: 8px;">To detect, investigate and prevent harmful activities that may violate our Terms of Service, this Privacy Policy, or be illegal</li>
      <li style="margin-bottom: 8px;">To fulfill any other purpose for which you provide</li>
      <li style="margin-bottom: 8px;">To collect aggregated statistical information for purposes of improving our services. This data does not contain Personal Information. An example might be location data, mouse movements or links clicked that might be used to improve our User experience</li>
    </ul>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      6. SHARING YOUR INFORMATION
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      Personal Information about our customers is important to us and we are not in the business of selling this Personal Information to others. We share Personal Information only as set forth below:
    </p>
    <ul style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px; padding-left: 20px;">
      <li style="margin-bottom: 8px;"><strong>Plant Sitters</strong>. We share certain Plant Sitter information so Plant Parents can use their independent judgement before engaging any Plant Sitters</li>
      <li style="margin-bottom: 8px;"><strong>Plant Parents</strong>. We share certain Plant Parent Information with Plant Sitters once an Appointment is accepted by the Plant Sitter so the parties can engage with one another and the Plant Sitter can provide Plant Care Services at the Plant Parent's designated address</li>
      <li style="margin-bottom: 8px;"><strong>Internal Process/Employees</strong>. Leaf'Em allows a limited number of employees to have access to your Personal Information. These employees are trained on our security practices and are deeply committed to maintaining your privacy. They are authorized to access your account information on an "as-needed" basis to provide technical support, or at your request</li>
      <li style="margin-bottom: 8px;"><strong>Service Providers</strong>. We may disclose Personal Information we collect from you to service providers, contractors, and other parties we use to support our business and who are bound by contractual obligations to keep Personal Information confidential and use it only for the purposes for which we disclose it to them</li>
      <li style="margin-bottom: 8px;"><strong>Law Enforcement</strong>. We may report to law enforcement agencies any activities that we reasonably believe to be unlawful, or that we reasonably believe may aid a law enforcement investigation into unlawful activity. In addition, we reserve the right to release your Personal Information to law enforcement agencies if we determine, in our sole judgment, that either you have violated our policies, or the release of your Personal Information may protect the rights, property, or safety of Leaf'Em or another person</li>
      <li style="margin-bottom: 8px;"><strong>Legal Process</strong>. We may share your information with others as required by, or permitted by, law. This may include sharing your Personal Information with government entities, or third parties in response to subpoenas, court orders, other legal process, or as we believe is necessary to exercise our legal rights, to defend against legal claims that have been brought against us, or to defend against possible legal claims that we determine in our sole discretion might be brought against us</li>
    </ul>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      7. YOUR CONTROLS AND CHOICES
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 12px;">
      We provide you with the ability to exercise certain controls and choices regarding our collection, use, and sharing of your Personal Information as described in this Section 7 below:
    </p>
    <ul style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px; padding-left: 20px;">
      <li style="margin-bottom: 8px;">You may correct, update, and delete your registration account except as otherwise prohibited by our Platforms</li>
      <li style="margin-bottom: 8px;">You may change your choices for subscriptions, newsletters, notifications and/or alerts</li>
      <li style="margin-bottom: 8px;">You may choose whether to receive offers, promotions, newsletters, and other marketing and advertising messages from us</li>
      <li style="margin-bottom: 8px;">You may choose whether we share your Personal Information with other companies so they can send you offers and promotions about their products and services</li>
      <li style="margin-bottom: 8px;">You may choose whether to receive targeted advertising from many advertising networks, data exchanges, marketing analytics and other service providers</li>
      <li style="margin-bottom: 8px;">You may request access to the Personal Information we hold about you, including any Personal Information that we amend or delete</li>
      <li style="margin-bottom: 8px;">You may set your browser to refuse all or some browser cookies, or to alert you when cookies are being sent</li>
    </ul>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      8. SECURITY MEASURES
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      The security, integrity and confidentiality of your information, including your Personal Information, is extremely important to us. We take all reasonable and appropriate measures to secure your Personal Information once we receive it, and to help prevent it from being disclosed to individuals who are not described in this Privacy Policy. Please be aware though that, despite our best efforts, no security measures are perfect or impenetrable and, therefore, we cannot guarantee that Personal Information will remain secure in all circumstances. While we strive to use commercially acceptable means to protect Personal Information, we cannot guarantee its absolute security.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      9. CHILDREN
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      Leaf'Em is committed to protecting the online privacy of children and making the internet safe. We do not provide services to children, or knowingly collect or solicit Personal Information from children under 18 years of age. Any communication we get that is identified as being from a child under 18 will not be kept by Leaf'Em. We encourage parents or guardians of children under 18 to regularly check and monitor their children's use of email and other activities online.
    </p>

    <h2 style="color: #375B2E; font-size: 18px; font-weight: bold; margin: 24px 0 12px 0;">
      10. CONTACT US
    </h2>
    <p style="color: #43483D; font-size: 14px; line-height: 1.6; margin-bottom: 16px;">
      If you have any questions about our Privacy Policy, you can contact us at <a href="mailto:support@leafemapp.com" style="color: #7FB069;">support@leafemapp.com</a>. If we need, or are required, to contact you concerning any event that involves your Personal Information, we may do so by email or telephone.
    </p>

    <p style="color: #43483D; font-size: 12px; line-height: 1.5; margin-top: 24px; text-align: center; font-style: italic;">
      Last modified: August 22, 2023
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
          _buildPrivacyCard(screenWidth, screenHeight),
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
          // Background pattern
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                color: Colors.white.withOpacity(0.1),
              ),
              child: CustomPaint(painter: PrivacyPatternPainter()),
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
                    Icons.privacy_tip_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Privacy Policy',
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
                  'Your privacy is our priority 🔐',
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
              data: _privacyPolicyHtml,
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
                "h2": Style(
                  fontSize: FontSize(18),
                  fontWeight: FontWeight.bold,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-Bold',
                  margin: Margins.only(top: 24, bottom: 12),
                ),
                "p": Style(
                  fontSize: FontSize(14),
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.neutralGray,
                  margin: Margins.only(bottom: 16),
                  lineHeight: const LineHeight(1.6),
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
                  margin: Margins.only(bottom: 16),
                  padding: HtmlPaddings.only(left: 20),
                ),
                "ol": Style(
                  margin: Margins.only(bottom: 20),
                  padding: HtmlPaddings.only(left: 20),
                ),
                "li": Style(
                  fontSize: FontSize(14),
                  fontFamily: 'Outfit-Regular',
                  color: AppColors.neutralGray,
                  margin: Margins.only(bottom: 8),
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
