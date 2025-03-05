import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/screens/main-navigation.dart';
import 'dart:io';

import 'package:leaf_em/widgets/custom-button.dart';

class ProfilePictureScreen extends StatefulWidget {
  @override
  _ProfilePictureScreenState createState() => _ProfilePictureScreenState();
}

class _ProfilePictureScreenState extends State<ProfilePictureScreen> {
  File? _image;

  Future<void> _pickImage() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
    );

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.green[900]),
          onPressed: () {},
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) {
                    return MainScreen();
                  },
                ),
              );
            },
            child: Text(
              "SKIP",
              style: TextStyle(
                color: Colors.green[700],
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.03),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Divider(
                color: Colors.amber,
                thickness: 2,
                endIndent: size.width * 0.05,
              ),
              SizedBox(height: size.height * 0.03),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Set your profile picture",
                  textAlign: TextAlign.start,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: const Color.fromARGB(255, 68, 163, 69),
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.01),
              Text(
                "This photo will be added to your profile and shared with plant parents during appointments.",
                textAlign: TextAlign.start,
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.black,
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: size.height * 0.03),
              GestureDetector(
                onTap: _pickImage,
                child: SizedBox(
                  width: size.width * 0.4,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(size.width * 0.2),
                        child:
                            _image != null
                                ? Image.file(
                                  _image!,
                                  width: 120,
                                  height: 120,
                                  fit: BoxFit.cover,
                                )
                                : Container(
                                  width: 120,
                                  height: 120,
                                  color: Colors.grey[300],
                                  child: Icon(
                                    Icons.person_sharp,
                                    size: size.width * 0.2,
                                    color: Colors.grey[600],
                                  ),
                                ),
                      ),
                      Positioned(
                        bottom: -15,
                        child: CircleAvatar(
                          backgroundColor: Color.fromRGBO(250, 128, 110, 1),
                          radius: 20,
                          child: Icon(Icons.add, color: Colors.white, size: 22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Spacer(),
              CustomButton(text: 'UPLOAD PHOTO', onPressed: () {}),
              // ElevatedButton(
              //   onPressed: () {},
              //   style: ElevatedButton.styleFrom(
              //     backgroundColor: Color.fromRGBO(216, 97, 78, 1),
              //     shape: RoundedRectangleBorder(
              //       borderRadius: BorderRadius.circular(8),
              //     ),
              //     minimumSize: Size(double.infinity, 60),
              //   ),
              //   child: Text(
              //     "UPLOAD PHOTO",
              //     style: TextStyle(fontSize: 16, color: Colors.white),
              //   ),
              // ),
              SizedBox(height: size.height * 0.03),
            ],
          ),
        ),
      ),
    );
  }
}
