import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';

class DisputeScreen extends StatefulWidget {
  const DisputeScreen({super.key});

  @override
  State<DisputeScreen> createState() => _DisputeScreenState();
}

class _DisputeScreenState extends State<DisputeScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _image;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final pickedImage = await _picker.pickImage(source: source);
      if (pickedImage != null) {
        setState(() {
          _image = pickedImage;
        });
      }
    } catch (e) {
      print("Error picking image: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        titleSpacing: -screenWidth * 0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.darkGreen),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Dispute',
          style: TextStyle(color: AppColors.darkGreen, fontSize: 24),
        ),
        backgroundColor: Colors.transparent,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          children: [
            SingleChildScrollView(
              child: Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'APPOINTMENT NO.',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: '37',
                      keyboardType: TextInputType.number,
                      maxLines: 1,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'TITLE',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    CustomTextInput(
                      placeholder: 'Plant Care',
                      keyboardType: TextInputType.text,
                      maxLines: 1,
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'REASON',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Padding(
                      padding: EdgeInsets.only(right: screenWidth * 0.05),
                      child: TextField(
                        maxLines: 3,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontFamily: 'Outfit-Thin',
                          fontWeight: FontWeight.w900,
                        ),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: Colors.white,
                          hintText:
                              'Please provide a brief description of the issue.....',
                          hintStyle: TextStyle(
                            color: Color(0xff6C6963),
                            fontSize: 16,
                            fontFamily: 'Outfit-Thin',
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.035,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.035,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.035,
                            ),
                            borderSide: BorderSide(
                              color: Color(0xFF304D0A),
                              width: screenWidth * 0.003,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    Text(
                      'UPLOAD PICTURES',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.02),
                    GestureDetector(
                      onTap: () {
                        _pickImage(ImageSource.gallery);
                      },
                      child:
                          _image == null
                              ? DottedBorder(
                                borderType: BorderType.RRect,
                                radius: const Radius.circular(12),
                                dashPattern: const [8, 4],
                                color: Colors.grey,
                                strokeWidth: 2,
                                child: Container(
                                  width: double.infinity,
                                  height: screenHeight * 0.15,
                                  alignment: Alignment.center,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.cloud_upload_outlined,
                                        size: 28,
                                        color: AppColors.primaryButton,
                                      ),
                                      SizedBox(height: screenHeight * 0.005),
                                      Text(
                                        'Click to upload',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColors.primaryButton,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                      SizedBox(height: screenHeight * 0.01),
                                      Text(
                                        'PDF, JPG, PNG (max. 10MB)',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                          fontFamily: 'Outfit-Medium',
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              : Image.file(
                                File(_image!.path),
                                height: screenHeight * 0.15,
                                width: double.infinity,
                                fit: BoxFit.cover,
                              ),
                    ),
                  ],
                ),
              ),
            ),
            Spacer(),
            CustomButton(text: 'SUBMIT', onPressed: () {}),
            SizedBox(height: screenHeight * 0.01),
          ],
        ),
      ),
    );
  }
}
