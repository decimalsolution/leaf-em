import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/services/http_client.dart';
import 'package:dio/dio.dart';

class TermsScreen extends StatefulWidget {
  final String title;
  final String url;

  const TermsScreen({super.key, required this.title, required this.url});

  @override
  _TermsScreenState createState() => _TermsScreenState();
}

class _TermsScreenState extends State<TermsScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  // API related state
  bool _isLoading = true;
  String? _errorMessage;
  String _termsContent = '';
  String _termsTitle = 'Terms & Conditions';

  // HTTP client
  final Dio _dio = HttpClient.instance.dio;

  final String _termsHtml = '''
    <h1>Terms &amp; Conditions</h1>
    <p><strong>Leaf'Em, Inc. Terms of Service</strong></p>
    <p>These Terms of Service were last updated on August 23, 2023.</p>

    <h2>1. INTRODUCTION</h2>
    <p>1.1 Terms of Service. These Terms of Service (the "<strong>Terms of Service</strong>," "<strong>Terms</strong>," or "<strong>Agreement</strong>") govern your use of our website at <a href="http://www.leafemapp.com">www.leafemapp.com</a> (the "<strong>Website</strong>"), software applications, social media channels, content, resources, plant care services, and any other services or products we may offer from time to time (individually and collectively each, the "<strong>Platform</strong>" or "<strong>Platforms</strong>") operated by Leaf'Em, Inc., a Texas corporation, and its parent, subsidiaries, and affiliated companies (collectively, "<strong>Leaf'Em</strong>," "<strong>we</strong>," "<strong>us</strong>," or "<strong>our</strong>"). Further, these Terms apply to all visitors to any of our Platforms, and persons who sign up as a plant care service provider or a plant owner. PLEASE READ THESE TERMS CAREFULLY, AS THEY CONSTITUTE A LEGAL AND BINDING AGREEMENT BETWEEN YOU AND LEAF'EM.</p>
    <p>1.2 Acceptance of Terms and Modifications. By creating an account or by viewing, using, or accessing any of our Platforms, with or without an account, you ("<strong>you</strong>," "<strong>your</strong>," or "<strong>User</strong>") confirm your agreement to be bound by these Terms, including the information set forth in our privacy policy, located at <a href="http://www.leafmapp.com/privacy">www.leafmapp.com/privacy</a> (the "<strong>Privacy Policy</strong>"). Further, you expressly represent that you are legally competent to enter into this agreement and agree to be bound by these Terms. Leaf'Em reserves the right to make any changes, from time to time, to these Terms of Service and/or our Privacy Policy (which is incorporated herein by reference) without prior notification to you. It is your responsibility to review these Terms periodically. If we make changes to our Terms of Service or Privacy Policy and you continue to use our Platforms, such as continuing to maintain an account with Leaf'Em, you are impliedly agreeing to the Terms expressed herein and our Privacy Policy. This version of the Terms of Service supersedes any prior existing versions of the Terms of Service. If you do not agree to these outlined Terms, your only recourse is to discontinue your use of all Platforms operated by Leaf'Em and cancel any current account or refrain from obtaining an account. If your use of any Platform or account is terminated for any reason, then these Terms will continue to apply and be binding upon you in respect of your prior use of the Platforms (and any unauthorized further use of your account), including your indemnification obligations.</p>
    <p><strong>IMPORTANT:</strong> PLEASE REVIEW THE ARBITRATION CLAUSE SET FORTH BELOW CAREFULLY, AS IT WILL REQUIRE YOU TO RESOLVE DISPUTES WITH LEAF'EM ON AN INDIVIDUAL BASIS THROUGH FINAL AND BINDING ARBITRATION. BY ENTERING THIS AGREEMENT, YOU EXPRESSLY ACKNOWLEDGE THAT YOU HAVE READ AND UNDERSTAND ALL OF THE TERMS OF THIS AGREEMENT AND HAVE TAKEN TIME TO CONSIDER THE CONSEQUENCES OF THIS IMPORTANT DECISION.</p>

    <h2>2. LEAF'EM PLATFORMS</h2>
    <p>2.1 Leaf'Em Platforms. Our Platforms consists of a Website, mobile software applications, social media channels, content, resources, plant care services, and any other services or products and other related tools, support and services that plant owners ("<strong>Plant Parent</strong>" or "<strong>Plant Parents</strong>") and plant care service providers ("<strong>Plant Sitter</strong>" or "<strong>Plant Sitters</strong>") can use to find, communicate, interact and enter into transactions with each other. Please be aware that we may charge fees for some aspects of the Leaf'Em Platforms, as described below in Section 10.</p>
    <p>2.2 Leaf'Em Does Not Provide Plant Care Services. Leaf'Em has created a virtual venue platform for Plant Parents and Plant Sitters to interact. Leaf'Em is not a Plant Sitter, and except for emergency support and other resources and support specifically described herein, it does not provide plant care services. We make no representations or warranties about the quality of plant care services, including without limitation, trimming and pruning, repotting, harvesting, watering, misting, fertilizing, and pest control, provided by Plant Sitters ("<strong>Plant Care Services</strong>"), or about your interactions and dealings with one another. Plant Sitters listed on Leaf'Em are independent contractors. Plant Sitters are not under the direction or control of Leaf'Em, and Plant Sitters determine, in their own discretion, how to provide Plant Care Services. Though we may provide general guidance to Plant Sitters about safety and plant care, and to Plant Parents about selecting and engaging Plant Sitters, Leaf'Em does not employ, recommend, or endorse Plant Sitters or Plant Parents, and, to the maximum extent permitted by applicable law, we will not be responsible or liable for the performance, actions, or conduct of Plant Sitters or Plant Parents, whether online or offline our Platforms. We conduct an initial review of each Plant Sitter's proposed profile and we facilitate Background Checks, as defined in Section 3.3, on Plant Sitters conducted by a third-party service, but, except where explicitly specified herein (and then only to the extent specified), we do not otherwise screen Plant Sitters or Plant Parents. As a Plant Parent or Plant Sitter, you should exercise caution and use your independent judgment before interacting with one another via our Platforms. Plant Parents and Plant Sitters are solely responsible for making decisions that are in the best interests of themselves, their plants, and their property.</p>

    <h2>3. ACCOUNT SIGN-UP</h2>
    <p>3.1 Registration and Account Security. In order to use certain aspects of our Platforms, you will be required to create an account. If you elect to create an account, you agree to provide accurate information about yourself and keep this information up-to-date. You agree not to impersonate anyone else and not to maintain more than one account (or, if Leaf'Em suspends or terminates your account, not to create additional accounts). You are responsible for maintaining the confidentiality of your login information when using our Platforms and you are responsible for all activity under your account. You agree to notify us promptly of any unauthorized use of your account.</p>
    <p>3.2 Plant Sitter Account Sign–Up. To become a Plant Sitter, you have to go through our account sign-up process. Our account sign up process may require you to provide your full name, date of birth, zip code, home address, work address, email address, phone number, social security or social insurance number, and/or other identifying information. Once you submit your application, you should hear back from Leaf'Em within thirty (30) business days via email if your account is approved. Once you pass your Background Check and your account is approved, your profile will be visible on our Platforms and Plant Parents will be able to contact you for an Appointment.</p>
    <p>3.3 Background Checks. Leaf'Em may provide Plant Sitters with access to third-party consumer reporting agencies that perform, among other things, personal identification verification services or criminal record checks, sex offender registry checks, motor vehicle record checks and/or identification verifications (collectively, "<strong>Background Checks</strong>"). We do not independently verify information in the Background Checks, and we do not provide, and are not responsible or liable in any manner for, the Background Checks. Furthermore, we do not endorse or make any representations or warranties regarding the reliability of such Background Checks or the accuracy, timeliness, or completeness of any information in the Background Checks.</p>

    <h2>4. PERSONAL INFORMATION/PRIVACY POLICY</h2>
    <p>4.1 Exclusivity of Your Account. Some features of our Platforms may require you to create an account, and to receive confirmation from Leaf'Em before you can use particular features. While you may view, access, and/or use some of the functionality of any Platform without registration, specific tools and services on the Platforms require registration and your submission of certain information. You agree that you will not create more than one account or create an account for anyone other than yourself without first receiving permission from the other person. In exchange for your use of any Platform, you agree to provide accurate, current, and complete information when and as required for accessing and/or using any of our Platforms. If you provide any information that is untrue, inaccurate, not current, incomplete, or misleading, or if Leaf'Em has reasonable grounds to suspect that such information is untrue, inaccurate, not current, incomplete, or misleading, Leaf'Em reserves the right to terminate your account and suspend your use of any Platform.</p>

    <h2>5. USE AND RESTRICTIONS</h2>
    <p>5.1 Your Use of Our Platforms. The Platforms may be accessed and used only by individuals who are eighteen (18) years of age or older, and who are not barred from using any Platform under applicable laws. You may access and use any Platform only in accordance with these Terms of Service and all applicable laws and regulations. You acknowledge and agree that Leaf'Em, in its sole discretion and without notice or any further obligation to you, may temporarily suspend or permanently discontinue and refuse any and all current and future access to or use of any of our Platforms. You acknowledge and agree that upon termination of your account by Leaf'Em, you may lose any and all information, records, and/or documentation associated with your account.</p>

    <h2>6. PROHIBITED CONDUCT</h2>
    <p>You agree not to use any of our Platforms in any manner that does or constitutes any of the following:</p>
    <ul>
      <li>Impairs, modifies, limits, prohibits, interferes with, disrupts, damages, or breaches the functionality of, access to, or use of any Platform, services connected to any Platform, or any systems, databases, or networks that support any Platform.</li>
      <li>Violates or circumvents the security or security features or functionality of any Platform.</li>
      <li>Infringes any patent, trademark, trade secret, copyright, or other intellectual property or other proprietary rights of any other person or entity.</li>
      <li>Links to materials or other content to which you do not have a right to link.</li>
      <li>Violates confidentiality when communications are meant to be confidential.</li>
      <li>Copies, modifies, creates a derivative work of, reverse engineers, decompiles, or otherwise attempts to extract the source code of the software underlying any Platform, or any portion thereof.</li>
      <li>Consists of any unsolicited or unauthorized advertising, promotional materials, junk mail, spam, chain letters, pyramid schemes, or any other form of solicitation.</li>
      <li>Consists of the use of the Leaf'Em Platforms to arrange for the provisions and purchase of Plant Care Services with another user, then complete the transactions for those Plant Care Services outside of the Leaf'Em Platform.</li>
      <li>Consists of the use of the Leaf'Em Platforms for purposes of competing with Leaf'Em or to promote other products or services.</li>
      <li>Is false, inaccurate, misleading, harmful, threatening, abusive, harassing, tortious, defamatory, vulgar, profane, sexually oriented, obscene, libelous, invasive of another's privacy, hateful, or racially, ethnically, or otherwise objectionable, as determined by Leaf'Em in our sole discretion.</li>
      <li>Accesses, or attempts to access data, information, accounts, servers, software, hardware, files, or equipment which you are not authorized to access.</li>
      <li>Violates, or encourages another party to violate, these Terms of Service or our Privacy Policy.</li>
      <li>Violates, or encourages another party to violate, any applicable law, regulation, or order.</li>
    </ul>

    <h2>7. FEES AND PAYMENT</h2>
    <p>7.1 Fees for Plant Parents. Plant Parents may request Plant Care Services from a Plant Sitter by requesting an Appointment as described in Section 2.5. If you are a Plant Parent, and you enter into a transaction with a Plant Sitter, when the Plant Sitter accepts an Appointment request, you agree to pay the total price amount for the Plant Care Service(s) and any other fees associated with the Appointment, which may include any service fees payable to Leaf'Em (the "<strong>Appointment Information</strong>"). The Plant Sitter, not Leaf'Em, is responsible for setting his or her own prices and performing the Plant Care Services. Where required by law, the amount charged may be inclusive of applicable taxes.</p>
    <p>7.2 Fees for Plant Sitters. Plant Sitters may agree to provide Plant Care Services to a Plant Parent by accepting an Appointment as described in Section 2.5. If you are a Plant Sitter, you must confirm the Appointment before it expires or the Plant Parent will have no obligation to complete the transaction. Once an Appointment request is accepted by the Plant Sitter, the Plant Sitter agrees to honor the price set forth on the Appointment Information. The purchase of Plant Care Services is a transaction between the Plant Parent and the Plant Sitter. Leaf'Em's exclusive role is to facilitate the transaction. We will (either directly or indirectly through an authorized third-party) collect payment from the Plant Parent at the time the Appointment is accepted. Except to the extent of any payment hold pursuant to Section 10.5, we will initiate payment to the Plant Sitter's account within seven (7) calendar days after completion of the Appointment.</p>

    <h2>8. LIMITATION OF LIABILITY</h2>
    <p>TO THE FULLEST EXTENT PERMITTED BY LAW, LEAF'EM AND ITS AFFILIATES, PARENT COMPANY, SUBSIDIARIES, LICENSORS, SUPPLIERS, EMPLOYEES, AGENTS, MEMBERS, OFFICERS, DIRECTORS, AND OTHER REPRESENTATIVES, (ALL OF THE FOREGOING BEING COLLECTIVELY, "<strong>LEAF'EM PARTIES</strong>"), DISCLAIM AND IN NO EVENT WILL BE LIABLE FOR ANY DIRECT, INDIRECT, PUNITIVE, SPECIAL, INCIDENTAL, CONSEQUENTIAL OR EXEMPLARY DAMAGES (INCLUDING, WITHOUT LIMITATION, TRAVEL EXPENSES, PROPERTY DAMAGE, PERSONAL INJURY, DEATH, PAIN AND SUFFERING, EMOTIONAL DISTRESS, LOSS OF BUSINESS, REVENUE, PROFITS, GOODWILL, USE, DATA, ELECTRONICALLY TRANSMITTED ORDERS OR OTHER ECONOMIC ADVANTAGE, AND/OR ANY OTHER DAMAGES RESULTING FROM RELIANCE ON INFORMATION OR CONTENT POSTED ON OR TRANSMITTED THROUGH OUR PLATFORMS, OR FOR ANY INTERACTIONS ONLINE OR OFFLINE OF OUR PLATFORMS) ("<strong>DAMAGES</strong>") ARISING OUT OF OR IN CONNECTION WITH ANY OF OUR PLATFORMS, OR THE CONTENT OF ANY PLATFORM, EVEN IF LEAF'EM HAS PREVIOUSLY BEEN ADVISED OF, OR REASONABLY COULD HAVE FORESEEN, THE POSSIBILITY OF SUCH DAMAGES, HOWEVER THEY ARISE, WHETHER IN BREACH OF CONTRACT, TORT (INCLUDING NEGLIGENCE), OR OTHERWISE.</p>

    <h2>9. CONTACT INFORMATION</h2>
    <p>The Platforms are operated by Leaf'Em. Any feedback, questions, comments, concerns or requests for technical support, and other communications relating to any Platform or these Terms of Service should be directed to Leaf'Em through our "Contact Support" mechanisms or to our email at <a href="mailto:support@leafemapp.com">support@leafemapp.com</a>.</p>

    <p>Last updated: August 23, 2023</p>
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
    _fetchTermsAndConditions();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  /// Fetches terms and conditions from the API
  Future<void> _fetchTermsAndConditions() async {
    try {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });

      final response = await _dio.get(
        '/legal-documents/public/terms-conditions',
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'];
        if (data != null) {
          setState(() {
            _termsTitle = data['title'] ?? 'Terms & Conditions';
            _termsContent = data['content'] ?? _termsHtml;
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
          _errorMessage = 'Failed to load terms and conditions';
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
    _fetchTermsAndConditions();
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
                  'Loading Terms & Conditions...',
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
                        'An error occurred while loading the terms and conditions.',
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
                              _termsContent = _termsHtml;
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
        onRefresh: _fetchTermsAndConditions,
        color: AppColors.darkGreen,
        backgroundColor: Colors.white,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            children: [
              _buildHeroSection(screenWidth, screenHeight),
              SizedBox(height: screenHeight * 0.03),
              _buildTermsCard(screenWidth, screenHeight),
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
            AppColors.darkGreen.withOpacity(0.8),
            AppColors.mediumGreen.withOpacity(0.9),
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
                    Icons.gavel_rounded,
                    size: 36,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _termsTitle,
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
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Legal framework for our services 📋',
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

  Widget _buildTermsCard(double screenWidth, double screenHeight) {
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
                          Icons.verified_user,
                          size: 24,
                          color: AppColors.darkGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Leaf\'Em Inc.',
                          style: TextStyle(
                            fontSize: 16,
                            fontFamily: 'Outfit-Bold',
                            color: AppColors.darkGreen,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.eco, size: 24, color: AppColors.mediumGreen),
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
              data: _termsContent.isNotEmpty ? _termsContent : _termsHtml,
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
            AppColors.lightGreen.withOpacity(0.15),
            AppColors.mediumGreen.withOpacity(0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.darkGreen.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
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
              color: AppColors.darkGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.handshake_rounded,
              size: 36,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Your Agreement',
            style: TextStyle(
              fontSize: 22,
              fontFamily: 'Unbounded-Bold',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'By using Leaf\'Em, you agree to these terms.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We\'ve designed these terms to be fair and protect both Plant Parents and Plant Sitters in our community.',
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
              'Questions? Contact us at support@leafemapp.com',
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

class LegalPatternPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = Colors.white.withOpacity(0.1)
          ..style = PaintingStyle.fill;

    // Draw some simple legal-themed shapes
    final path = Path();

    // Draw scales of justice pattern
    for (int i = 0; i < 4; i++) {
      final double x = (size.width / 5) * (i + 1);
      final double y = size.height * 0.3 + (i.isEven ? 10 : -10);

      // Draw scale base
      path.moveTo(x, y);
      path.lineTo(x, y + 20);

      // Draw scale pans
      path.moveTo(x - 15, y);
      path.lineTo(x + 15, y);
      path.moveTo(x - 10, y - 5);
      path.lineTo(x - 20, y - 5);
      path.moveTo(x + 10, y - 5);
      path.lineTo(x + 20, y - 5);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
