import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:leaf_em/utils/validators.dart';
import 'package:leaf_em/widgets/local_image_gallery.dart';
import 'package:leaf_em/services/dispute_service.dart';
import 'package:leaf_em/screens/dispute-details.dart';

class DisputeScreen extends StatefulWidget {
  final String appointmentId;
  const DisputeScreen({super.key, required this.appointmentId});

  @override
  State<DisputeScreen> createState() => _DisputeScreenState();
}

class _DisputeScreenState extends State<DisputeScreen> {
  final ImagePicker _picker = ImagePicker();
  final DisputeService _disputeService = DisputeService();
  List<XFile> _images = [];
  final int _maxFiles = 5;
  final List<String> _allowedExtensions = ['jpg', 'jpeg', 'png', 'pdf'];
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  // List<String> _selectedDisputeTypes = [];

  String? _titleError;
  String? _reasonError;
  String? _imagesError;
  String? _categoryError;
  bool _isSubmitting = false;

  String? _selectedCategory;
  final List<String> _disputeCategories = [
    'Service Quality Issues',
    'Payment/Billing Problems',
    'Appointment Scheduling Issues',
    'Sitter Conduct/Behavior',
    'Plant Damage/Loss',
    'Communication Problems',
    'Safety Concerns',
    'Other Issues',
  ];

  // Mapping display categories to API categories
  final Map<String, String> _categoryMapping = {
    'Service Quality Issues': 'service_quality',
    'Payment/Billing Problems': 'payment',
    'Appointment Scheduling Issues': 'no_show',
    'Sitter Conduct/Behavior': 'behavior',
    'Plant Damage/Loss': 'damage',
    'Communication Problems': 'other',
    'Safety Concerns': 'other',
    'Other Issues': 'other',
  };

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_validateTitle);
    _reasonController.addListener(_validateReason);
    _checkExistingDispute();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _validateTitle() {
    setState(() {
      _titleError = Validators.validateDisputeTitle(_titleController.text);
    });
  }

  void _validateReason() {
    setState(() {
      _reasonError = Validators.validateDisputeReason(_reasonController.text);
    });
  }

  void _validateCategory() {
    setState(() {
      if (_selectedCategory == null) {
        _categoryError = 'Please select a dispute category';
      } else {
        _categoryError = null;
      }
    });
  }

  void _validateImages() {
    setState(() {
      if (_images.isNotEmpty) {
        _imagesError = null;
      } else {
        _imagesError = 'At least one image is required';
      }
    });
  }

  Future<void> _checkExistingDispute() async {
    try {
      final result = await _disputeService.checkDisputeExists(
        widget.appointmentId,
      );

      if (result['success'] == true && result['exists'] == true) {
        // Show modal that dispute already exists
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _showExistingDisputeModal(result['data']);
        });
      }
    } catch (e) {
      // Silently handle errors - if the check fails, allow user to proceed
      print('Error checking existing dispute: $e');
    }
  }

  bool _validateAllFields() {
    _validateTitle();
    _validateReason();
    _validateCategory();
    _validateImages();
    return _titleError == null &&
        _reasonError == null &&
        _categoryError == null &&
        _imagesError == null;
  }

  Future<void> _submitDispute() async {
    if (!_validateAllFields()) {
      _showSnackBar('Please fill in all required fields', AppColors.coral);
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      // Get the API category from the selected display category
      final apiCategory = _categoryMapping[_selectedCategory]!;

      // For now, using hardcoded appointment ID.
      // In a real app, this would come from navigation arguments or context
      final appointmentId = widget.appointmentId;

      final result = await _disputeService.createDispute(
        appointmentId: appointmentId,
        category: apiCategory,
        title: _titleController.text.trim(),
        description: _reasonController.text.trim(),
        imagePaths: _images.map((image) => image.path).toList(),
      );

      if (result['success']) {
        // Success - show confirmation and navigate back
        Navigator.of(context).pop();
        _showSnackBar(
          'Dispute submitted successfully! You will receive a confirmation email.',
          AppColors.darkGreen,
        );
      } else {
        // Error from API
        _showSnackBar(
          result['message'] ?? 'Failed to submit dispute',
          AppColors.coral,
        );
      }
    } catch (e) {
      // Unexpected error
      _showSnackBar(
        'An unexpected error occurred. Please try again.',
        AppColors.coral,
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  bool _isValidFileType(String path) {
    final extension = path.split('.').last.toLowerCase();
    return _allowedExtensions.contains(extension);
  }

  bool _isValidFileSize(String path) {
    final file = File(path);
    final sizeInBytes = file.lengthSync();
    final sizeInMB = sizeInBytes / (1024 * 1024);
    return sizeInMB <= 10;
  }

  String _getFileSize(String path) {
    final file = File(path);
    final sizeInBytes = file.lengthSync();
    final sizeInMB = sizeInBytes / (1024 * 1024);
    if (sizeInMB < 1) {
      final sizeInKB = sizeInBytes / 1024;
      return '${sizeInKB.toStringAsFixed(1)} KB';
    }
    return '${sizeInMB.toStringAsFixed(1)} MB';
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      if (_images.length >= _maxFiles) {
        _showSnackBar('Maximum $_maxFiles files allowed', AppColors.coral);
        return;
      }

      final pickedImages = await _picker.pickMultiImage();
      if (pickedImages.isNotEmpty) {
        final validImages =
            pickedImages
                .where(
                  (image) =>
                      _isValidFileType(image.path) &&
                      _isValidFileSize(image.path),
                )
                .toList();

        final invalidTypeImages =
            pickedImages
                .where((image) => !_isValidFileType(image.path))
                .toList();

        final invalidSizeImages =
            pickedImages
                .where(
                  (image) =>
                      _isValidFileType(image.path) &&
                      !_isValidFileSize(image.path),
                )
                .toList();

        if (invalidTypeImages.isNotEmpty) {
          _showSnackBar(
            'Only JPG, JPEG, PNG and PDF files are allowed',
            AppColors.coral,
          );
        }

        if (invalidSizeImages.isNotEmpty) {
          _showSnackBar('Files should not exceed 10MB', AppColors.coral);
        }

        if (validImages.isNotEmpty) {
          final remainingSlots = _maxFiles - _images.length;
          final imagesToAdd = validImages.take(remainingSlots).toList();

          setState(() {
            _images.addAll(imagesToAdd);
            _validateImages();
          });

          if (validImages.length > remainingSlots) {
            _showSnackBar(
              'Only $remainingSlots more file(s) can be added',
              Colors.orange,
            );
          }
        }
      }
    } catch (e) {
      print("Error picking images: $e");
      _showSnackBar('Error picking images', AppColors.coral);
    }
  }

  void _showSnackBar(String message, Color backgroundColor) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  void _showExistingDisputeModal(dynamic disputeData) {
    print("Dispute Data $disputeData");
    final screenWidth = MediaQuery.of(context).size.width;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth * 0.85,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with icon
                Container(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.warning_rounded,
                          color: Colors.orange,
                          size: 32,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Dispute Already Exists',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 22,
                          fontFamily: 'Outfit-SemiBold',
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  child: Column(
                    children: [
                      Text(
                        'A dispute has already been submitted for this appointment.',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 16,
                          color: AppColors.darkGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 16),
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.3),
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.info_rounded,
                                  color: Colors.orange,
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'You can track the progress of your existing dispute in your account.',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColors.darkGreen,
                                      fontFamily: 'Outfit-Regular',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Action button
                Container(
                  padding: EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close modal
                              Navigator.of(
                                context,
                              ).pop(); // Go back to previous screen
                            },
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: AppColors.gray.withOpacity(0.3),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Go Back',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 6),
                      Expanded(
                        child: SizedBox(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop(); // Close modal
                              Navigator.of(
                                context,
                              ).pop(); // Go back to previous screen
                              // Navigate to dispute details
                              if (disputeData != null &&
                                  disputeData['_id'] != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder:
                                        (context) => DisputeDetails(
                                          disputeId:
                                              disputeData['_id'].toString(),
                                        ),
                                  ),
                                );
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primaryButton,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  'View Dispute',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 13,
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
              ],
            ),
          ),
        );
      },
    );
  }

  String _getFileName(String path) {
    return path.split('/').last;
  }

  String _getTimeTaken(XFile file) {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _showImageGallery(int initialIndex) {
    showLocalImageGallery(
      context: context,
      images: _images,
      initialIndex: initialIndex,
    );
  }

  void _removeImage(int index) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final image = _images[index];
    final fileName = _getFileName(image.path);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: Container(
            width: screenWidth * 0.85,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 20,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header with icon
                Container(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          color: AppColors.coral.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delete_outline,
                          color: AppColors.coral,
                          size: 32,
                        ),
                      ),
                      SizedBox(height: 16),
                      Text(
                        'Delete Evidence',
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 22,
                          fontFamily: 'Outfit-SemiBold',
                        ),
                      ),
                    ],
                  ),
                ),

                // Image preview
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 24),
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.neutralBeige.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.lightGreen.withOpacity(0.3),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.lightGreen,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.file(
                            File(image.path),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              fileName,
                              style: TextStyle(
                                fontSize: 14,
                                fontFamily: 'Outfit-Medium',
                                color: AppColors.darkGreen,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            SizedBox(height: 4),
                            Text(
                              _getFileSize(image.path),
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Regular',
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Message
                Container(
                  padding: EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Text(
                        'Are you sure you want to delete this evidence?',
                        style: TextStyle(
                          fontFamily: 'Outfit-Medium',
                          fontSize: 16,
                          color: AppColors.darkGreen,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'This action cannot be undone and will remove the image from your dispute.',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.gray,
                          fontFamily: 'Outfit-Regular',
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Action buttons
                Container(
                  padding: EdgeInsets.only(left: 24, right: 24, bottom: 24),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 48,
                          child: OutlinedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: AppColors.gray.withOpacity(0.3),
                                width: 1.5,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              'Cancel',
                              style: TextStyle(
                                color: AppColors.gray,
                                fontFamily: 'Outfit-Medium',
                                fontSize: 16,
                              ),
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          height: 48,
                          child: ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              setState(() {
                                _images.removeAt(index);
                                _validateImages();
                              });

                              // Show success feedback
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle_outline,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Evidence deleted successfully',
                                        style: TextStyle(
                                          fontFamily: 'Outfit-Medium',
                                        ),
                                      ),
                                    ],
                                  ),
                                  backgroundColor: AppColors.darkGreen,
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  duration: Duration(seconds: 2),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.coral,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.delete_outline, size: 18),
                                SizedBox(width: 6),
                                Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontFamily: 'Outfit-Medium',
                                    fontSize: 16,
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
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionTitle(String title, {bool isRequired = false}) {
    return Row(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.gray,
            fontFamily: 'Outfit-Medium',
            letterSpacing: 0.5,
          ),
        ),
        if (isRequired) ...[
          SizedBox(width: 4),
          Text(
            '*',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.coral,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildHelpText(String text) {
    return Container(
      margin: EdgeInsets.only(top: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: AppColors.gray.withOpacity(0.8),
          fontFamily: 'Outfit-Regular',
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(screenWidth * 0.025),
            border: Border.all(
              color:
                  _categoryError != null
                      ? AppColors.coral
                      : AppColors.darkGreen,
              width: screenWidth * 0.003,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: _selectedCategory,
            hint: Text(
              'Select dispute category',
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 16,
                fontFamily: 'Outfit-Thin',
              ),
            ),
            decoration: InputDecoration(
              contentPadding: EdgeInsets.symmetric(
                vertical: screenHeight * 0.02,
                horizontal: screenWidth * 0.04,
              ),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              focusedErrorBorder: InputBorder.none,
            ),
            icon: Icon(Icons.keyboard_arrow_down, color: AppColors.darkGreen),
            items:
                _disputeCategories.map((String category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Text(
                      category,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  );
                }).toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedCategory = newValue;
                _validateCategory();
              });
            },
          ),
        ),
        if (_categoryError != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 4),
            child: Text(
              _categoryError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReasonField() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final currentLength = _reasonController.text.length;
    final maxLength = 500;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(screenWidth * 0.025),
            border: Border.all(
              color:
                  _reasonError != null ? AppColors.coral : AppColors.darkGreen,
              width: screenWidth * 0.003,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 4,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              TextField(
                controller: _reasonController,
                maxLines: 4,
                maxLength: maxLength,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 16,
                  fontFamily: 'Outfit-Thin',
                  fontWeight: FontWeight.w900,
                ),
                decoration: InputDecoration(
                  contentPadding: EdgeInsets.symmetric(
                    vertical: screenHeight * 0.02,
                    horizontal: screenWidth * 0.04,
                  ),
                  hintText:
                      'Please provide a detailed description of the issue...',
                  hintStyle: TextStyle(
                    color: AppColors.gray,
                    fontSize: 16,
                    fontFamily: 'Outfit-Thin',
                  ),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  errorBorder: InputBorder.none,
                  focusedErrorBorder: InputBorder.none,
                  counterText: '',
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.neutralBeige.withOpacity(0.3),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(screenWidth * 0.025),
                    bottomRight: Radius.circular(screenWidth * 0.025),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Be specific about what happened and when',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Regular',
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    Text(
                      '$currentLength/$maxLength',
                      style: TextStyle(
                        fontSize: 11,
                        color:
                            currentLength > maxLength * 0.9
                                ? AppColors.coral
                                : AppColors.gray,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (_reasonError != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 4),
            child: Text(
              _reasonError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUploadSection() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: () => _pickImage(ImageSource.gallery),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(screenWidth * 0.025),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: DottedBorder(
              borderType: BorderType.RRect,
              radius: Radius.circular(screenWidth * 0.025),
              dashPattern: const [8, 4],
              color: _imagesError != null ? AppColors.coral : AppColors.gray,
              strokeWidth: 2,
              child: Container(
                padding: EdgeInsets.symmetric(
                  vertical: screenHeight * 0.04,
                  horizontal: screenWidth * 0.04,
                ),
                width: double.infinity,
                // height: screenHeight * 0.15,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.primaryButton.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.file_upload_rounded,
                        size: 28,
                        color: AppColors.primaryButton,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      'Click to upload evidence',
                      style: TextStyle(
                        fontSize: 16,
                        color: AppColors.primaryButton,
                        fontFamily: 'Outfit-Medium',
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.005),
                    Text(
                      'JPG, JPEG, PNG, PDF (max. 5 files, 10MB each)',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.gray,
                        fontFamily: 'Outfit-Regular',
                      ),
                    ),
                    if (_images.isNotEmpty) ...[
                      SizedBox(height: screenHeight * 0.01),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryButton.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '${_images.length}/$_maxFiles files selected',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.primaryButton,
                            fontFamily: 'Outfit-Medium',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        if (_imagesError != null)
          Padding(
            padding: EdgeInsets.only(left: screenWidth * 0.03, top: 8),
            child: Text(
              _imagesError!,
              style: TextStyle(
                color: AppColors.coral,
                fontSize: 12,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUploadedImages() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(screenWidth * 0.025),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.photo_library_rounded,
                color: AppColors.primaryButton,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Uploaded Evidence',
                style: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  fontSize: 16,
                  color: AppColors.darkGreen,
                ),
              ),
              Spacer(),
              Text(
                '${_images.length}/$_maxFiles',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.gray,
                  fontFamily: 'Outfit-Regular',
                ),
              ),
            ],
          ),
          SizedBox(height: screenHeight * 0.015),
          Text(
            'Tap any image to view in full screen',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.gray.withOpacity(0.8),
              fontFamily: 'Outfit-Regular',
              fontStyle: FontStyle.italic,
            ),
          ),
          SizedBox(height: screenHeight * 0.015),
          ListView.separated(
            shrinkWrap: true,
            physics: NeverScrollableScrollPhysics(),
            itemCount: _images.length,
            separatorBuilder: (context, index) => SizedBox(height: 12),
            itemBuilder: (context, index) {
              final image = _images[index];
              return Container(
                padding: EdgeInsets.all(screenWidth * 0.03),
                decoration: BoxDecoration(
                  color: AppColors.neutralBeige.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(screenWidth * 0.025),
                  border: Border.all(
                    color: AppColors.lightGreen.withOpacity(0.3),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => _showImageGallery(index),
                      child: Container(
                        width: screenWidth * 0.14,
                        height: screenWidth * 0.14,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: AppColors.lightGreen,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Hero(
                            tag: 'dispute_image_$index',
                            child: Image.file(
                              File(image.path),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: screenWidth * 0.03),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _getFileName(image.path),
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-Medium',
                              color: AppColors.darkGreen,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                'Uploaded at ${_getTimeTaken(image)}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.gray,
                                  fontFamily: 'Outfit-Regular',
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppColors.lightGreen.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _getFileSize(image.path),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppColors.darkGreen,
                                    fontFamily: 'Outfit-Medium',
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.coral.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        onPressed: () => _removeImage(index),
                        icon: Icon(
                          Icons.delete_outline,
                          color: AppColors.coral,
                          size: 20,
                        ),
                        padding: EdgeInsets.all(8),
                        constraints: BoxConstraints(),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.lightGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(screenWidth * 0.025),
        border: Border.all(
          color: AppColors.lightGreen.withOpacity(0.3),
          width: 1,
        ),
      ),
      padding: EdgeInsets.all(screenWidth * 0.04),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.tips_and_updates_rounded,
                color: AppColors.primaryButton,
                size: 20,
              ),
              SizedBox(width: 8),
              Text(
                'Tips for Effective Disputes',
                style: TextStyle(
                  fontFamily: 'Outfit-Medium',
                  fontSize: 14,
                  color: AppColors.darkGreen,
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          _buildTipItem('Be specific about dates, times, and what happened'),
          _buildTipItem('Include clear photos or documentation as evidence'),
          _buildTipItem('Stay factual and avoid emotional language'),
          _buildTipItem('Mention any attempts to resolve the issue directly'),
          SizedBox(height: 8),
          Container(
            padding: EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: AppColors.neutralBeige.withOpacity(0.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_rounded,
                  color: AppColors.gray,
                  size: 16,
                ),
                SizedBox(width: 6),
                Text(
                  'Expected response time: 2-3 business days',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.gray,
                    fontFamily: 'Outfit-Medium',
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipItem(String tip) {
    return Padding(
      padding: EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: EdgeInsets.only(top: 6, right: 8),
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.primaryButton,
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: Text(
              tip,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.darkGreen,
                fontFamily: 'Outfit-Regular',
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        titleSpacing: 0,
        leading: Container(
          margin: const EdgeInsets.only(left: 8),
          child: IconButton(
            icon: Icon(
              Icons.arrow_back_ios_new,
              size: 20,
              color: AppColors.darkGreen,
            ),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ),
        title: Text(
          'Submit Dispute',
          style: TextStyle(
            fontSize: 18,
            fontFamily: 'Unbounded-Medium',
            color: AppColors.darkGreen,
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        shadowColor: Colors.black12,
      ),
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tips Section
                      _buildTipsSection(),
                      SizedBox(height: screenHeight * 0.024),

                      // Category Section
                      _buildSectionTitle('DISPUTE CATEGORY', isRequired: true),
                      _buildHelpText(
                        'Select the category that best describes your issue',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      _buildCategoryDropdown(),
                      SizedBox(height: screenHeight * 0.024),

                      // Title Section
                      _buildSectionTitle('DISPUTE TITLE', isRequired: true),
                      _buildHelpText(
                        'Brief summary of the issue (e.g., "Plant damage during service")',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      CustomTextInput(
                        placeholder: 'Brief summary of your issue',
                        keyboardType: TextInputType.text,
                        maxLines: 1,
                        controller: _titleController,
                        hasError: _titleError != null,
                        errorText: _titleError,
                        applyConstraints: false,
                      ),
                      SizedBox(height: screenHeight * 0.024),

                      // Reason Section
                      _buildSectionTitle(
                        'DETAILED DESCRIPTION',
                        isRequired: true,
                      ),
                      _buildHelpText(
                        'Provide a thorough explanation of what happened',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      _buildReasonField(),
                      SizedBox(height: screenHeight * 0.024),

                      // Upload Section
                      _buildSectionTitle('EVIDENCE/PHOTOS', isRequired: true),
                      _buildHelpText(
                        'Upload photos, screenshots, or documents that support your dispute',
                      ),
                      SizedBox(height: screenHeight * 0.01),
                      _buildUploadSection(),

                      // Uploaded Images Section
                      if (_images.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.024),
                        _buildUploadedImages(),
                      ],

                      SizedBox(height: screenHeight * 0.024),
                    ],
                  ),
                ),
              ),

              // Bottom Section
              Container(
                padding: EdgeInsets.all(screenWidth * 0.04),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 4,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.info_rounded,
                          size: 16,
                          color: AppColors.gray,
                        ),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'All fields marked with * are required',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Regular',
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 12),
                    CustomButton(
                      text: _isSubmitting ? 'SUBMITTING...' : 'SUBMIT DISPUTE',
                      onPressed:
                          _isSubmitting
                              ? null
                              : () {
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return Dialog(
                                      backgroundColor: Colors.transparent,
                                      child: Container(
                                        width: screenWidth * 0.85,
                                        constraints: BoxConstraints(
                                          maxHeight: screenHeight * 0.8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(
                                            20,
                                          ),
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black.withOpacity(
                                                0.2,
                                              ),
                                              blurRadius: 20,
                                              offset: Offset(0, 10),
                                            ),
                                          ],
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            // Header with icon
                                            Container(
                                              padding: EdgeInsets.all(24),
                                              child: Column(
                                                children: [
                                                  Container(
                                                    width: 64,
                                                    height: 64,
                                                    decoration: BoxDecoration(
                                                      color: AppColors
                                                          .primaryButton
                                                          .withOpacity(0.1),
                                                      shape: BoxShape.circle,
                                                    ),
                                                    child: Icon(
                                                      Icons.gavel_rounded,
                                                      color:
                                                          AppColors
                                                              .primaryButton,
                                                      size: 32,
                                                    ),
                                                  ),
                                                  SizedBox(height: 16),
                                                  Text(
                                                    'Submit Dispute',
                                                    style: TextStyle(
                                                      color:
                                                          AppColors.darkGreen,
                                                      fontSize: 22,
                                                      fontFamily:
                                                          'Outfit-SemiBold',
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),

                                            // Scrollable content
                                            Flexible(
                                              child: SingleChildScrollView(
                                                child: Container(
                                                  padding: EdgeInsets.symmetric(
                                                    horizontal: 24,
                                                  ),
                                                  child: Column(
                                                    children: [
                                                      Text(
                                                        'Are you ready to submit your dispute?',
                                                        style: TextStyle(
                                                          fontFamily:
                                                              'Outfit-Medium',
                                                          fontSize: 16,
                                                          color:
                                                              AppColors
                                                                  .darkGreen,
                                                        ),
                                                        textAlign:
                                                            TextAlign.center,
                                                      ),
                                                      SizedBox(height: 16),
                                                      Container(
                                                        padding: EdgeInsets.all(
                                                          16,
                                                        ),
                                                        decoration: BoxDecoration(
                                                          color: AppColors
                                                              .lightGreen
                                                              .withOpacity(0.1),
                                                          borderRadius:
                                                              BorderRadius.circular(
                                                                12,
                                                              ),
                                                          border: Border.all(
                                                            color: AppColors
                                                                .lightGreen
                                                                .withOpacity(
                                                                  0.3,
                                                                ),
                                                            width: 1,
                                                          ),
                                                        ),
                                                        child: Column(
                                                          children: [
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .mark_email_read_rounded,
                                                                  color:
                                                                      AppColors
                                                                          .primaryButton,
                                                                  size: 20,
                                                                ),
                                                                SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    'Confirmation email will be sent',
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color:
                                                                          AppColors
                                                                              .darkGreen,
                                                                      fontFamily:
                                                                          'Outfit-Regular',
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(height: 8),
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .timeline_rounded,
                                                                  color:
                                                                      AppColors
                                                                          .primaryButton,
                                                                  size: 20,
                                                                ),
                                                                SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    'Track progress in your account',
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color:
                                                                          AppColors
                                                                              .darkGreen,
                                                                      fontFamily:
                                                                          'Outfit-Regular',
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(height: 8),
                                                            Row(
                                                              children: [
                                                                Icon(
                                                                  Icons
                                                                      .access_time_rounded,
                                                                  color:
                                                                      AppColors
                                                                          .primaryButton,
                                                                  size: 20,
                                                                ),
                                                                SizedBox(
                                                                  width: 8,
                                                                ),
                                                                Expanded(
                                                                  child: Text(
                                                                    'Response within 2-3 business days',
                                                                    style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color:
                                                                          AppColors
                                                                              .darkGreen,
                                                                      fontFamily:
                                                                          'Outfit-Regular',
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),

                                            // Action buttons
                                            Container(
                                              padding: EdgeInsets.only(
                                                left: 20,
                                                right: 20,
                                                bottom: 24,
                                                top: 16,
                                              ),
                                              child: Row(
                                                children: [
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 48,
                                                      child: OutlinedButton(
                                                        onPressed:
                                                            () =>
                                                                Navigator.of(
                                                                  context,
                                                                ).pop(),
                                                        style: OutlinedButton.styleFrom(
                                                          side: BorderSide(
                                                            color: AppColors
                                                                .gray
                                                                .withOpacity(
                                                                  0.3,
                                                                ),
                                                            width: 1.5,
                                                          ),
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                        ),
                                                        child: Text(
                                                          'Review',
                                                          style: TextStyle(
                                                            color:
                                                                AppColors.gray,
                                                            fontFamily:
                                                                'Outfit-Medium',
                                                            fontSize: 15,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                  SizedBox(width: 12),
                                                  Expanded(
                                                    child: SizedBox(
                                                      height: 48,
                                                      child: ElevatedButton(
                                                        onPressed: () {
                                                          Navigator.of(
                                                            context,
                                                          ).pop();
                                                          _submitDispute();
                                                        },
                                                        style: ElevatedButton.styleFrom(
                                                          backgroundColor:
                                                              AppColors
                                                                  .primaryButton,
                                                          foregroundColor:
                                                              Colors.white,
                                                          elevation: 0,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  12,
                                                                ),
                                                          ),
                                                        ),
                                                        child: FittedBox(
                                                          child: Row(
                                                            mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                            children: [
                                                              Icon(
                                                                Icons
                                                                    .check_rounded,
                                                                size: 16,
                                                              ),
                                                              SizedBox(
                                                                width: 4,
                                                              ),
                                                              Text(
                                                                'Submit',
                                                                style: TextStyle(
                                                                  fontFamily:
                                                                      'Outfit-Medium',
                                                                  fontSize: 15,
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
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                );
                              },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
