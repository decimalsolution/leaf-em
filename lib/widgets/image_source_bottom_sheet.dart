import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:leaf_em/app-colors.dart';

class ImageSourceBottomSheet extends StatelessWidget {
  final void Function(File imageFile) onImageSelected;
  final bool enableCropping;
  final String cropTitle;
  final CropAspectRatio? aspectRatio;

  const ImageSourceBottomSheet({
    Key? key,
    required this.onImageSelected,
    this.enableCropping = false,
    this.cropTitle = 'Crop Image',
    this.aspectRatio,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              SizedBox(height: 24),
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.lightGreen.withOpacity(0.1),
                      AppColors.mediumGreen.withOpacity(0.1),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(
                  Icons.photo_camera,
                  color: AppColors.mediumGreen,
                  size: 32,
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Select Image Source',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: AppColors.darkGreen,
                  fontFamily: 'Outfit-SemiBold',
                ),
              ),
              SizedBox(height: 8),
              Text(
                enableCropping
                    ? 'Choose how you\'d like to add photos (with cropping)'
                    : 'Choose how you\'d like to add photos',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'Outfit',
                ),
              ),
              SizedBox(height: 32),
              Row(
                children: [
                  Expanded(
                    child: _buildImageSourceOption(
                      context,
                      icon: Icons.camera_alt_outlined,
                      label: 'Camera',
                      description:
                          enableCropping ? 'Take & crop' : 'Take new photos',
                      gradient: [AppColors.mediumGreen, AppColors.lightGreen],
                      onTap: () {
                        Navigator.of(context).pop();
                        _handleImageSelection(ImageSource.camera);
                      },
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildImageSourceOption(
                      context,
                      icon: Icons.photo_library_outlined,
                      label: 'Gallery',
                      description:
                          enableCropping ? 'Choose & crop' : 'Choose existing',
                      gradient: [AppColors.sage, AppColors.lightGreen],
                      onTap: () {
                        Navigator.of(context).pop();
                        _handleImageSelection(ImageSource.gallery);
                      },
                    ),
                  ),
                ],
              ),
              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleImageSelection(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(source: source);

      if (image != null) {
        File imageFile = File(image.path);

        if (enableCropping) {
          final croppedFile = await _cropImage(imageFile);
          if (croppedFile != null) {
            onImageSelected(croppedFile);
          }
        } else {
          onImageSelected(imageFile);
        }
      }
    } catch (e) {
      print('Error selecting image: $e');
    }
  }

  Future<File?> _cropImage(File imageFile) async {
    try {
      final croppedFile = await ImageCropper().cropImage(
        sourcePath: imageFile.path,
        aspectRatio: aspectRatio,
        uiSettings: [
          AndroidUiSettings(
            toolbarTitle: cropTitle,
            toolbarColor: AppColors.darkGreen,
            toolbarWidgetColor: Colors.white,
            activeControlsWidgetColor: AppColors.primaryButton,
            backgroundColor: Colors.white,
            cropGridColor: AppColors.lightGreen,
            cropFrameColor: AppColors.darkGreen,
            dimmedLayerColor: Colors.black.withOpacity(0.8),
            statusBarColor: AppColors.darkGreen,
            lockAspectRatio: aspectRatio != null,
          ),
          IOSUiSettings(
            title: cropTitle,
            doneButtonTitle: 'Done',
            cancelButtonTitle: 'Cancel',
            aspectRatioLockEnabled: aspectRatio != null,
            resetAspectRatioEnabled: false,
            rotateButtonsHidden: false,
          ),
        ],
      );

      if (croppedFile != null) {
        return File(croppedFile.path);
      }
    } catch (e) {
      print('Error cropping image: $e');
    }
    return null;
  }

  Widget _buildImageSourceOption(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String description,
    required List<Color> gradient,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: gradient.map((c) => c.withOpacity(0.1)).toList(),
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: gradient.first.withOpacity(0.3),
            width: 1.5,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: gradient,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: gradient.first.withOpacity(0.3),
                    blurRadius: 8,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(icon, size: 24, color: Colors.white),
            ),
            SizedBox(height: 12),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: AppColors.darkGreen,
                fontFamily: 'Outfit-SemiBold',
              ),
            ),
            SizedBox(height: 4),
            Text(
              description,
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
                fontFamily: 'Outfit',
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
