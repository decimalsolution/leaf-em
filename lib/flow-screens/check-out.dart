import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:leaf_em/dialogue-boxes/check-out-dialog.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:path/path.dart' as path;
import 'package:leaf_em/services/file_service.dart';
import 'package:leaf_em/services/appointment_service.dart';

class CheckOutScreen extends StatefulWidget {
  final String appointmentId;
  const CheckOutScreen({super.key, required this.appointmentId});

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
  bool _isDropzonePressed = false;
  bool _isLoading = false;
  String? _errorMessage;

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
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.darkGreen,
            size: 20,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          'Check-Out',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        centerTitle: false,
        titleSpacing: 0,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [AppColors.cream, AppColors.cream],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.05,
                vertical: screenHeight * 0.02,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Checking Out with Confidence',
                    style: TextStyle(
                      fontSize: 24,
                      fontFamily: 'Unbounded-Medium',
                      fontWeight: FontWeight.w900,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Text(
                    'Your Green Task Is Done',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit-Medium',
                      color: AppColors.primaryButton,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.02),
                  Text(
                    'Great job completing your plant-sitting appointment! Now, let\'s capture the moment by uploading some photos as evidence of your excellent care.',
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.03),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(screenWidth * 0.04),
                    ),
                    color: Colors.white,
                    elevation: 3,
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.04),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Upload Pictures',
                            style: TextStyle(
                              fontFamily: 'Outfit-Medium',
                              fontSize: 17,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          SizedBox(height: screenHeight * 0.012),
                          GestureDetector(
                            onTapDown:
                                (_) =>
                                    setState(() => _isDropzonePressed = true),
                            onTapUp:
                                (_) =>
                                    setState(() => _isDropzonePressed = false),
                            onTapCancel:
                                () =>
                                    setState(() => _isDropzonePressed = false),
                            onTap: _pickImage,
                            child: AnimatedScale(
                              scale: _isDropzonePressed == true ? 0.97 : 1.0,
                              duration: Duration(milliseconds: 120),
                              child: DottedBorder(
                                borderType: BorderType.RRect,
                                radius: Radius.circular(screenWidth * 0.03),
                                dashPattern: const [12, 6],
                                color: AppColors.primaryButton,
                                strokeWidth: 2.2,
                                child: Container(
                                  width: double.infinity,
                                  height: screenHeight * 0.18,
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        AppColors.coral.withValues(alpha: 0.01),
                                        Colors.white,
                                      ],
                                      begin: Alignment.topLeft,
                                      end: Alignment.bottomRight,
                                    ),
                                    borderRadius: BorderRadius.circular(
                                      screenWidth * 0.03,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.coral.withValues(
                                          alpha: 0.03,
                                        ),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          // Icon(
                                          //   Icons.eco_outlined,
                                          //   size: screenWidth * 0.09,
                                          //   color: AppColors.lightGreen,
                                          // ),
                                          // SizedBox(
                                          //   height: screenHeight * 0.006,
                                          // ),
                                          Icon(
                                            Icons.cloud_upload_outlined,
                                            size: screenWidth * 0.11,
                                            color: AppColors.primaryButton,
                                          ),
                                          SizedBox(
                                            height: screenHeight * 0.008,
                                          ),
                                          Text(
                                            'Tap to upload',
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontFamily: 'Outfit-Medium',
                                              color: AppColors.primaryButton,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          SizedBox(
                                            height: screenHeight * 0.008,
                                          ),
                                          Text(
                                            'PDF, JPG, PNG (max. 10MB)',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.gray,
                                              fontFamily: 'Outfit-Medium',
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.025),
                  if (_images.isNotEmpty)
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(screenWidth * 0.04),
                      ),
                      color: Colors.white,
                      elevation: 3,
                      child: Padding(
                        padding: EdgeInsets.all(screenWidth * 0.04),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Uploaded Images',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 17,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: screenHeight * 0.012),
                            GridView.builder(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: 3,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                    childAspectRatio: 0.7,
                                  ),
                              itemCount: _images.length,
                              itemBuilder: (context, index) {
                                final ImageItem image = _images[index];
                                return Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: Image.file(
                                        image.file,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Positioned(
                                      top: 6,
                                      right: 6,
                                      child: GestureDetector(
                                        onTap: () => _deleteImage(index),
                                        child: Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: AppColors.primaryButton,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                    if (image.isUploading)
                                      Positioned(
                                        bottom: 0,
                                        left: 0,
                                        right: 0,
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
                                            SizedBox(height: 2),
                                            Text(
                                              "${(image.uploadProgress * 100).toInt()}%",
                                              style: TextStyle(
                                                fontFamily: 'Outfit-Medium',
                                                fontSize: 11,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                  SizedBox(height: screenHeight * 0.02),
                  if (_isLoading)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 24),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  if (_errorMessage != null)
                    Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.only(bottom: screenHeight * 0.01),
                    child: CustomButton(
                      text: 'CONTINUE',
                      onPressed:
                          _isLoading
                              ? null
                              : () async {
                                final confirmed = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => const CheckOutDialog(),
                                );
                                if (confirmed != true) return;
                                setState(() {
                                  _isLoading = true;
                                  _errorMessage = null;
                                });
                                try {
                                  // Upload images
                                  final files =
                                      _images.map((img) => img.file).toList();
                                  final uploadResult = await FileService()
                                      .uploadFiles(files);
                                  if (uploadResult['success'] != true) {
                                    setState(() {
                                      _isLoading = false;
                                      _errorMessage =
                                          uploadResult['message'] ??
                                          'Failed to upload images.';
                                    });
                                    return;
                                  }
                                  final List<dynamic> uploaded =
                                      uploadResult['data'] as List<dynamic>;
                                  print("Uploaded: $uploaded");
                                  final imageIds =
                                      uploaded
                                          .map((e) => e['id'].toString())
                                          .toList();
                                  print("Image IDs: $imageIds");
                                  // Patch checkout
                                  final checkoutResult =
                                      await AppointmentService()
                                          .checkOutAppointment(
                                            widget.appointmentId,
                                            imageIds: imageIds,
                                          );
                                  if (checkoutResult['success'] == true) {
                                    setState(() {
                                      _isLoading = false;
                                    });
                                    // You can navigate or show a success dialog here
                                  } else {
                                    setState(() {
                                      _isLoading = false;
                                      _errorMessage =
                                          checkoutResult['message'] ??
                                          'Failed to check out.';
                                    });
                                  }
                                } catch (e) {
                                  setState(() {
                                    _isLoading = false;
                                    _errorMessage =
                                        'An error occurred. Please try again.';
                                  });
                                }
                              },
                      height: 56,
                      borderRadius: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
