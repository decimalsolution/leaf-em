import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:webview_flutter/webview_flutter.dart';

class OurStory extends StatefulWidget {
  final String title;
  final String url;

  const OurStory({super.key, required this.title, required this.url});

  @override
  _OurStoryState createState() => _OurStoryState();
}

class _OurStoryState extends State<OurStory> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    _controller =
        WebViewController()..loadRequest(Uri.parse(widget.url)); // Load URL
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.green.withOpacity(0.01),
        titleSpacing: -15,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.green[700], size: 24),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          widget.title,
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/home-back.jpg',
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              height: screenHeight * 0.7,
              decoration: BoxDecoration(
                color: Colors.green[50],
                // borderRadius: BorderRadius.only(
                //   topLeft: Radius.circular(screenWidth * 0.09),
                //   topRight: Radius.circular(screenWidth * 0.09),
                // ),
              ),
              padding: EdgeInsets.all(screenWidth * 0.09),
              child: WebViewWidget(controller: _controller),
            ),
          ),
        ],
      ),
    );
  }
}
