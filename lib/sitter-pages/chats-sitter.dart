import 'package:flutter/material.dart';

class ChatsSitter extends StatelessWidget {
  const ChatsSitter({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.green[900],
        title: Text(
          'Chats',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.w800,
          ),
        ),
        actions: [
          Text(
            'Edit',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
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
            padding: const EdgeInsets.all(16),
            child: TextField(
              style: TextStyle(fontSize: 14),
              cursorColor: Colors.green[900],
              onChanged: (query) {},
              decoration: InputDecoration(
                fillColor: Colors.white,
                filled: true,
                hintText: 'Search...',
                hintStyle: TextStyle(fontSize: 17),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.green[900],
                  size: size.width * 0.06,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(size.width * 0.02),
                  borderSide: BorderSide(color: Colors.green[900]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide(color: Colors.green[900]!),
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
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
              fontWeight: FontWeight.w800,
            ),
          ),
          Spacer(),
        ],
      ),
    );
  }
}
