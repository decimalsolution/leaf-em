import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:leaf_em/dialogue-boxes/check-out-dialog.dart';
import 'package:leaf_em/sitter-pages/appointment-cards/past-appt-cards/sitter-completed.dart';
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
    this.uploadProgress = 100.0,
    this.isUploading = false,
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
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(size.width * 0.06),
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.all(size.width * 0.06),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: size.width * 0.12,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.neutralBeige,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: size.height * 0.025),
                  Text(
                    'Select Image Source',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkGreen,
                      fontFamily: 'Unbounded-Medium',
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                  Row(
                    children: [
                      Expanded(
                        child: _buildImageSourceOption(
                          context,
                          icon: Icons.camera_alt_outlined,
                          label: 'Camera',
                          onTap: () {
                            Navigator.of(context).pop();
                            _getImage(ImageSource.camera);
                          },
                        ),
                      ),
                      SizedBox(width: size.width * 0.04),
                      Expanded(
                        child: _buildImageSourceOption(
                          context,
                          icon: Icons.photo_library_outlined,
                          label: 'Gallery',
                          onTap: () {
                            Navigator.of(context).pop();
                            _getImage(ImageSource.gallery);
                          },
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: size.height * 0.02),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildImageSourceOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final size = MediaQuery.of(context).size;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          vertical: size.height * 0.025,
          horizontal: size.width * 0.04,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.lightGreen.withValues(alpha: 0.1),
              AppColors.green.withValues(alpha: 0.3),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(size.width * 0.04),
          border: Border.all(
            color: AppColors.lightGreen.withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(size.width * 0.04),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.mediumGreen.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: size.width * 0.08, color: Colors.white),
            ),
            SizedBox(height: size.height * 0.015),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
                fontFamily: 'Outfit-Medium',
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _getImage(ImageSource source) async {
    if (source == ImageSource.gallery) {
      final List<XFile>? pickedFiles = await _picker.pickMultiImage();
      if (pickedFiles != null && pickedFiles.isNotEmpty) {
        for (final pickedFile in pickedFiles) {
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
        }
      }
    } else {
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
      }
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
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: EdgeInsets.all(screenWidth * 0.02),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: AppColors.darkGreen,
              size: 18,
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
        ),
        title: Text(
          'Check-Out',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 24,
            fontWeight: FontWeight.bold,
            fontFamily: 'Unbounded-Medium',
          ),
        ),
        centerTitle: true,
        titleSpacing: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.05,
              vertical: screenHeight * 0.01,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Section
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.symmetric(
                    horizontal: screenWidth * 0.05,
                    vertical: screenHeight * 0.03,
                  ),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.green,
                        AppColors.neutralBeige.withValues(alpha: 0.5),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(screenWidth * 0.05),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.sage.withValues(alpha: 0.1),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: EdgeInsets.all(screenWidth * 0.03),
                            decoration: BoxDecoration(
                              color: AppColors.mediumGreen,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mediumGreen.withValues(
                                    alpha: 0.3,
                                  ),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.task_alt,
                              color: Colors.white,
                              size: screenWidth * 0.06,
                            ),
                          ),
                          SizedBox(width: screenWidth * 0.04),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Checking Out with Confidence',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontFamily: 'Unbounded-Medium',
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.darkGreen,
                                    height: 1.2,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: screenHeight * 0.02),
                      Text(
                        'Your Green Task Is Done',
                        style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Outfit-Medium',
                          fontWeight: FontWeight.w500,
                          color: AppColors.sage,
                        ),
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      Text(
                        'Great job completing your plant-sitting appointment! Now, let\'s capture the moment by uploading some photos as evidence of your excellent care.',
                        style: TextStyle(
                          color: AppColors.neutralGray.withValues(alpha: 0.8),
                          fontSize: 15,
                          fontFamily: 'Outfit',
                          fontWeight: FontWeight.w400,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                SizedBox(height: screenHeight * 0.03),

                // Upload Section
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(screenWidth * 0.05),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.darkGreen.withValues(alpha: 0.08),
                        blurRadius: 20,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.cloud_upload_outlined,
                              color: AppColors.mediumGreen,
                              size: screenWidth * 0.06,
                            ),
                            SizedBox(width: screenWidth * 0.03),
                            Text(
                              'Upload Pictures',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 20,
                                fontWeight: FontWeight.w600,
                                color: AppColors.darkGreen,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: screenHeight * 0.02),
                        GestureDetector(
                          onTapDown:
                              (_) => setState(() => _isDropzonePressed = true),
                          onTapUp:
                              (_) => setState(() => _isDropzonePressed = false),
                          onTapCancel:
                              () => setState(() => _isDropzonePressed = false),
                          onTap: _pickImage,
                          child: AnimatedScale(
                            scale: _isDropzonePressed ? 0.98 : 1.0,
                            duration: Duration(milliseconds: 150),
                            child: DottedBorder(
                              borderType: BorderType.RRect,
                              radius: Radius.circular(screenWidth * 0.04),
                              dashPattern: const [15, 8],
                              color: AppColors.mediumGreen,
                              strokeWidth: 2.5,
                              child: Container(
                                width: double.infinity,
                                height: screenHeight * 0.2,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      AppColors.green.withValues(alpha: 0.3),
                                      Colors.white,
                                      AppColors.neutralBeige.withValues(
                                        alpha: 0.2,
                                      ),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(
                                    screenWidth * 0.04,
                                  ),
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(
                                        screenWidth * 0.04,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.mediumGreen.withValues(
                                          alpha: 0.1,
                                        ),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        Icons.add_photo_alternate_outlined,
                                        size: screenWidth * 0.12,
                                        color: AppColors.mediumGreen,
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.015),
                                    Text(
                                      'Tap to upload photos',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Outfit-Medium',
                                        color: AppColors.mediumGreen,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: screenHeight * 0.008),
                                    Text(
                                      'JPG, PNG (max. 10MB each)',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: AppColors.gray,
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.w400,
                                      ),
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

                // Uploaded Images Section
                if (_images.isNotEmpty)
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(screenWidth * 0.05),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.darkGreen.withValues(alpha: 0.08),
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.photo_library_outlined,
                                color: AppColors.sage,
                                size: screenWidth * 0.06,
                              ),
                              SizedBox(width: screenWidth * 0.03),
                              Text(
                                'Uploaded Images (${_images.length})',
                                style: TextStyle(
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 20,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: screenHeight * 0.02),
                          GridView.builder(
                            shrinkWrap: true,
                            physics: NeverScrollableScrollPhysics(),
                            gridDelegate:
                                SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 16,
                                  mainAxisSpacing: 16,
                                  childAspectRatio: 1.0,
                                ),
                            itemCount: _images.length,
                            itemBuilder: (context, index) {
                              final ImageItem image = _images[index];
                              return Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.sage.withValues(
                                        alpha: 0.2,
                                      ),
                                      blurRadius: 8,
                                      offset: Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(16),
                                      child: Image.file(
                                        image.file,
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    if (image.isUploading)
                                      Container(
                                        decoration: BoxDecoration(
                                          color: Colors.black.withValues(
                                            alpha: 0.3,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: Center(
                                          child: Column(
                                            mainAxisAlignment:
                                                MainAxisAlignment.center,
                                            children: [
                                              SizedBox(
                                                width: 40,
                                                height: 40,
                                                child: CircularProgressIndicator(
                                                  value: image.uploadProgress,
                                                  backgroundColor: Colors.white
                                                      .withValues(alpha: 0.3),
                                                  valueColor:
                                                      AlwaysStoppedAnimation<
                                                        Color
                                                      >(AppColors.lightGreen),
                                                  strokeWidth: 3,
                                                ),
                                              ),
                                              SizedBox(height: 8),
                                              Text(
                                                "${(image.uploadProgress * 100).toInt()}%",
                                                style: TextStyle(
                                                  fontFamily: 'Outfit-Medium',
                                                  fontSize: 14,
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    Positioned(
                                      top: 8,
                                      right: 8,
                                      child: GestureDetector(
                                        onTap: () => _deleteImage(index),
                                        child: Container(
                                          padding: EdgeInsets.all(6),
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withValues(
                                                  alpha: 0.2,
                                                ),
                                                blurRadius: 8,
                                                offset: Offset(0, 2),
                                              ),
                                            ],
                                          ),
                                          child: Icon(
                                            Icons.close,
                                            color: AppColors.coral,
                                            size: 16,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),

                SizedBox(height: screenHeight * 0.03),

                // Error Message
                if (_errorMessage != null)
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(screenWidth * 0.04),
                    margin: EdgeInsets.only(bottom: screenHeight * 0.02),
                    decoration: BoxDecoration(
                      color: AppColors.coral.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(screenWidth * 0.03),
                      border: Border.all(
                        color: AppColors.coral.withValues(alpha: 0.3),
                        width: 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.error_outline,
                          color: AppColors.coral,
                          size: 20,
                        ),
                        SizedBox(width: screenWidth * 0.03),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            screenWidth * 0.05,
            0,
            screenWidth * 0.05,
            screenHeight * 0.02,
          ),
          child: CustomButton(
            text: _isLoading ? 'PROCESSING...' : 'COMPLETE CHECK-OUT',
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
                        final files = _images.map((img) => img.file).toList();
                        final uploadResult = await FileService().uploadFiles(
                          files,
                        );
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
                            uploaded.map((e) => e['id'].toString()).toList();
                        print("Image IDs: $imageIds");
                        // Patch checkout
                        final checkoutResult = await AppointmentService()
                            .checkOutAppointment(
                              widget.appointmentId,
                              imageIds: imageIds,
                            );
                        if (checkoutResult['success'] == true) {
                          setState(() {
                            _isLoading = false;
                          });
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Check-Out Successful',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 16,
                                ),
                              ),
                              backgroundColor: AppColors.darkGreen,
                            ),
                          );

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder:
                                  (context) => SitterCompletedAppointment(),
                            ),
                          );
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
            height: 60,
            borderRadius: 16,
          ),
        ),
      ),
    );
  }
}
