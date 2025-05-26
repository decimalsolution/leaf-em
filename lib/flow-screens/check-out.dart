import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:leaf_em/dialogue-boxes/check-out-dialog.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:path/path.dart' as path;

class CheckOutScreen extends StatefulWidget {
  const CheckOutScreen({super.key});

  @override
  _CheckOutScreenState createState() => _CheckOutScreenState();
}

class ImageItem {
  final File file;
  final String fileName;
  final String fileSize;
  double uploadProgress;
  bool isUploading;

  ImageItem({
    required this.file,
    required this.fileName,
    required this.fileSize,
    this.uploadProgress = 0.0,
    this.isUploading = true,
  });
}

class _CheckOutScreenState extends State<CheckOutScreen> {
  final List<ImageItem> _images = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final size = MediaQuery.of(context).size;

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(size.width * 0.05),
        ),
      ),
      builder: (BuildContext context) {
        return SizedBox(
          height: size.height * 0.2,
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _getImage(ImageSource.camera);
                        },
                        icon: Icon(
                          Icons.camera_alt_outlined,
                          size: size.width * 0.1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.01),
                    const Text(
                      'Camera',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.coral,
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          _getImage(ImageSource.gallery);
                        },
                        icon: Icon(
                          Icons.image,
                          size: size.width * 0.1,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: size.height * 0.01),
                    const Text(
                      'Gallery',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontFamily: 'Outfit',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      final File imageFile = File(pickedFile.path);
      final String fileName = path.basename(imageFile.path);
      final int fileSize = await imageFile.length();
      final String formattedSize = _formatFileSize(fileSize);

      final newImage = ImageItem(
        file: imageFile,
        fileName: fileName,
        fileSize: formattedSize,
      );
      setState(() {
        _images.add(newImage);
      });
      final int imageIndex = _images.length - 1;
      Timer.periodic(Duration(milliseconds: 300), (timer) {
        setState(() {
          _images[imageIndex].uploadProgress += 0.2;
          if (_images[imageIndex].uploadProgress >= 1.0) {
            _images[imageIndex].uploadProgress = 1.0;
            _images[imageIndex].isUploading = false;
            timer.cancel();
          }
        });
      });
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
  }

  void _deleteImage(int index) {
    setState(() {
      _images.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: Icon(Icons.arrow_back_ios, color: AppColors.darkGreen),
        ),
        titleSpacing: -screenWidth * 0.03,
        title: Text(
          'Check-Out',
          style: TextStyle(color: AppColors.darkGreen, fontSize: 24),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(screenWidth * 0.03),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Checking Out with Confidence: \nYour Green Task Is Done',
              style: TextStyle(
                fontSize: 24,
                fontFamily: 'Unbounded-Medium',
                fontWeight: FontWeight.w900,
                color: AppColors.darkGreen,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Text(
              '''Great job completing your plant-sitting appointment! \nNow, let's capture the moment by uploading some photos as evidence of your excellent care.''',
              style: TextStyle(
                color: Colors.black54,
                fontSize: 16,
                fontFamily: 'Outfit-Thin',
                fontWeight: FontWeight.w900,
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(screenWidth * 0.03),
              ),
              color: Colors.white,
              elevation: 2,
              child: Padding(
                padding: EdgeInsets.all(screenWidth * 0.03),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upload Pictures',
                      style: TextStyle(
                        fontFamily: 'Outfit-Medium',
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.015),
                    GestureDetector(
                      onTap: _pickImage,
                      child: DottedBorder(
                        borderType: BorderType.RRect,
                        radius: Radius.circular(screenWidth * 0.03),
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
                                size: screenWidth * 0.09,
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
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            if (_images.isNotEmpty)
              Expanded(
                child: Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(screenWidth * 0.03),
                  ),
                  color: Colors.white,
                  elevation: 2,
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.03),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Uploaded Images',
                          style: TextStyle(
                            fontFamily: 'Outfit-Medium',
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        SizedBox(height: screenHeight * 0.015),
                        Expanded(
                          child: ListView.builder(
                            itemCount: _images.length,
                            itemBuilder: (context, index) {
                              final ImageItem image = _images[index];
                              return Padding(
                                padding: EdgeInsets.only(
                                  bottom: screenHeight * 0.02,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(
                                        screenWidth * 0.03,
                                      ),
                                      decoration: BoxDecoration(
                                        color: Colors.grey.shade100,
                                        borderRadius: BorderRadius.circular(
                                          screenWidth * 0.03,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          CircleAvatar(
                                            backgroundImage: FileImage(
                                              image.file,
                                            ),
                                            radius: screenWidth * 0.07,
                                          ),
                                          SizedBox(width: screenWidth * 0.03),
                                          Expanded(
                                            child: Text(
                                              "${image.fileName}\n${image.fileSize}",
                                              style: TextStyle(
                                                fontSize: 14,
                                                fontFamily: 'Outfit-Medium',
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ),
                                          IconButton(
                                            onPressed:
                                                () => _deleteImage(index),
                                            icon: Icon(
                                              Icons.delete_outline,
                                              color: AppColors.primaryButton,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (image.isUploading)
                                      Padding(
                                        padding: EdgeInsets.symmetric(
                                          vertical: screenHeight * 0.01,
                                        ),
                                        child: Column(
                                          children: [
                                            LinearProgressIndicator(
                                              value: image.uploadProgress,
                                              backgroundColor: Colors.grey[300],
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    AppColors.lightGreen,
                                                  ),
                                            ),
                                            SizedBox(
                                              height: screenHeight * 0.01,
                                            ),
                                            Align(
                                              alignment: Alignment.centerRight,
                                              child: Text(
                                                "${(image.uploadProgress * 100).toInt()}%",
                                                style: TextStyle(
                                                  fontFamily: 'Outfit-Medium',
                                                  fontSize: 12,
                                                  color: Colors.grey,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              Expanded(child: SizedBox()),
            SizedBox(height: screenHeight * 0.02),
            CustomButton(
              text: 'CONTINUE',
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) {
                    return const CheckOutDialog();
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
