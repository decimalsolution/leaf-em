import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/widgets/custom-button.dart';
// import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:leaf_em/utils/validators.dart';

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
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _reasonController = TextEditingController();
  // List<String> _selectedDisputeTypes = [];

  String? _titleError;
  String? _reasonError;
  String? _imagesError;

  @override
  void initState() {
    super.initState();
    _titleController.addListener(_validateTitle);
    _reasonController.addListener(_validateReason);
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

  void _validateImages() {
    setState(() {
      if (_images.isNotEmpty) {
        _imagesError = null;
      } else {
        _imagesError = 'At least one image is required';
      }
    });
  }

  bool _validateAllFields() {
    _validateTitle();
    _validateReason();
    _validateImages();
    return _titleError == null && _reasonError == null && _imagesError == null;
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
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Only JPG, JPEG, PNG and PDF files are allowed'),
              backgroundColor: AppColors.coral,
            ),
          );
        }

        if (invalidSizeImages.isNotEmpty) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Files should not exceed 10MB'),
              backgroundColor: AppColors.coral,
            ),
          );
        }

        if (validImages.isNotEmpty) {
          final remainingSlots = _maxFiles - _images.length;
          final imagesToAdd = validImages.take(remainingSlots).toList();

          setState(() {
            _images.addAll(imagesToAdd);
            _validateImages();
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

  String _getFileName(String path) {
    return path.split('/').last;
  }

  String _getTimeTaken(XFile file) {
    final now = DateTime.now();
    return '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
  }

  void _removeImage(int index) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Delete Image',
            style: TextStyle(color: AppColors.darkGreen, fontSize: 20),
          ),
          content: Text(
            'Are you sure you want to delete this image?',
            style: TextStyle(fontFamily: 'Outfit-Medium', fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
              },
              child: Text('Cancel', style: TextStyle(color: AppColors.gray)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close dialog
                setState(() {
                  _images.removeAt(index);
                  _validateImages();
                });
              },
              child: Text('Delete', style: TextStyle(color: AppColors.coral)),
            ),
          ],
        );
      },
    );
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
                        controller: _titleController,
                        hasError: _titleError != null,
                        errorText: _titleError,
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
                          controller: _reasonController,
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
                            errorText: _reasonError,
                            errorStyle: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Medium',
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _reasonError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedErrorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            errorBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color: AppColors.coral,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _reasonError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                                width: screenWidth * 0.003,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                screenWidth * 0.035,
                              ),
                              borderSide: BorderSide(
                                color:
                                    _reasonError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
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
                          color:
                              _imagesError != null
                                  ? AppColors.coral
                                  : Colors.grey,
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
                      SizedBox(height: screenHeight * 0.01),
                      if (_imagesError != null)
                        Center(
                          child: Text(
                            _imagesError!,
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 12,
                              fontFamily: 'Outfit-Medium',
                            ),
                          ),
                        ),
                      if (_images.isNotEmpty) ...[
                        SizedBox(height: screenHeight * 0.02),
                        Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              screenWidth * 0.03,
                            ),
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
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemCount: _images.length,
                                  itemBuilder: (context, index) {
                                    final image = _images[index];
                                    return Padding(
                                      padding: EdgeInsets.only(
                                        bottom: screenHeight * 0.02,
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            padding: EdgeInsets.all(
                                              screenWidth * 0.03,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade100,
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    screenWidth * 0.03,
                                                  ),
                                            ),
                                            child: Row(
                                              children: [
                                                CircleAvatar(
                                                  backgroundImage: FileImage(
                                                    File(image.path),
                                                  ),
                                                  radius: screenWidth * 0.07,
                                                ),
                                                SizedBox(
                                                  width: screenWidth * 0.03,
                                                ),
                                                Expanded(
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      Text(
                                                        _getFileName(
                                                          image.path,
                                                        ),
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontFamily:
                                                              'Outfit-Medium',
                                                          fontWeight:
                                                              FontWeight.w500,
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        height:
                                                            screenHeight *
                                                            0.005,
                                                      ),
                                                      Text(
                                                        'Taken at ${_getTimeTaken(image)}',
                                                        style: TextStyle(
                                                          fontSize: 12,
                                                          color: Colors.grey,
                                                          fontFamily:
                                                              'Outfit-Medium',
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                                IconButton(
                                                  onPressed:
                                                      () => _removeImage(index),
                                                  icon: Icon(
                                                    Icons.delete_outline,
                                                    color:
                                                        AppColors.primaryButton,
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
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              CustomButton(
                text: 'SUBMIT',
                onPressed: () {
                  if (!_validateAllFields()) {
                    return;
                  }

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
