import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class ChatsSitter extends StatelessWidget {
  const ChatsSitter({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        title: Text(
          'Chats',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          Text(
            'Edit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontFamily: 'Outfit',
              fontWeight: FontWeight.w600,
            ),
          ),
          SizedBox(width: size.width * 0.02),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.all(size.width * 0.03),
            child: TextField(
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit-Light',
              ),
              onChanged: (query) {},
              decoration: InputDecoration(
                fillColor: Colors.white,
                filled: true,
                hintText: 'Search...',
                hintStyle: TextStyle(
                  color: AppColors.gray,
                  fontSize: 18,
                  fontFamily: 'Outfit-Light',
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.darkGray,
                  size: size.width * 0.06,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.035),
                  borderSide: BorderSide(color: Colors.green[900]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.035),
                  borderSide: BorderSide(color: Colors.green[900]!),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.035),
                  borderSide: BorderSide(color: Colors.green[900]!),
                ),
              ),
            ),
          ),
          Spacer(),
          Text(
            'No Result Found',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontFamily: 'Outfit-Bold',
            ),
          ),
          Spacer(),
        ],
      ),
    );
  }
}
