import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/widgets/custom-dropdown.dart';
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
  List<XFile> _images = [];
  final int _maxFiles = 5;
  final List<String> _allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];
  // List<String> _selectedDisputeTypes = [];

  bool _isValidFileType(String path) {
    final extension = path.split('.').last.toLowerCase();
    return _allowedExtensions.contains(extension);
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (_images.length >= _maxFiles) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Maximum $_maxFiles files allowed'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      final pickedImages = await _picker.pickMultiImage();
      if (pickedImages.isNotEmpty) {
        final validImages =
            pickedImages
                .where((image) => _isValidFileType(image.path))
                .toList();
        final invalidImages =
            pickedImages
                .where((image) => !_isValidFileType(image.path))
                .toList();

        if (invalidImages.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Only JPG, JPEG, PNG and PDF files are allowed'),
              backgroundColor: AppColors.coral,
            ),
          );
        }

        if (validImages.isNotEmpty) {
          final remainingSlots = _maxFiles - _images.length;
          final imagesToAdd = validImages.take(remainingSlots).toList();

          setState(() {
            _images.addAll(imagesToAdd);
          });

          if (validImages.length > remainingSlots) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Only $remainingSlots more file(s) can be added'),
                backgroundColor: Colors.orange,
              ),
            );
          }
        }
      }
    } catch (e) {
      print("Error picking images: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking images'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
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
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(screenWidth * 0.03),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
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
                        readOnly: true,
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
                      // SizedBox(height: screenHeight * 0.02),
                      // Text(
                      //   'Type of Dispute',
                      //   style: TextStyle(
                      //     fontSize: 12,
                      //     color: AppColors.gray,
                      //     fontFamily: 'Outfit-Medium',
                      //   ),
                      // ),
                      // SizedBox(height: screenHeight * 0.01),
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
                              color: AppColors.gray,
                              fontSize: 16,
                              fontFamily: 'Outfit-Thin',
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.darkGreen,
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
                        child: DottedBorder(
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
                                  'JPG, JPEG, PNG, PDF (max. 5 files)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                    fontFamily: 'Outfit-Medium',
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                if (_images.isNotEmpty) ...[
                                  SizedBox(height: screenHeight * 0.01),
                                  Text(
                                    '${_images.length}/$_maxFiles files selected',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.primaryButton,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (_images.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.02),
                        GridView.builder(
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          gridDelegate:
                              SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                              ),
                          itemCount: _images.length,
                          itemBuilder: (context, index) {
                            return Stack(
                              children: [
                                Image.file(
                                  File(_images[index].path),
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  right: 0,
                                  top: 0,
                                  child: IconButton(
                                    icon: Icon(Icons.close, color: Colors.red),
                                    onPressed: () => _removeImage(index),
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              CustomButton(
                text: 'SUBMIT',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: Text(
                          'Confirm Submission',
                          style: TextStyle(
                            color: AppColors.darkGreen,
                            fontSize: 20,
                          ),
                        ),
                        content: Text(
                          'Are you sure you want to submit this dispute?',
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            fontSize: 16,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close dialog
                            },
                            child: Text(
                              'Cancel',
                              style: TextStyle(color: AppColors.gray),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Dispute has been successfully submitted',
                                  ),
                                  backgroundColor: AppColors.darkGreen,
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            child: Text(
                              'OK',
                              style: TextStyle(color: AppColors.darkGreen),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
              SizedBox(height: screenHeight * 0.01),
            ],
          ),
        ),
      ),
    );
  }
}
