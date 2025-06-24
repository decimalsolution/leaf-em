import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

class AddNewPlant extends StatefulWidget {
  const AddNewPlant({super.key});

  @override
  State<AddNewPlant> createState() => _AddNewPlantState();
}

class _AddNewPlantState extends State<AddNewPlant> {
  final TextEditingController plantNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController careInstructionsController =
      TextEditingController();
  final TextEditingController categorycontroller = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  String? plantNameError;
  String? categoryError;
  String? descriptionError;
  String? addressError;
  String? locationError;
  String? careInstructionsError;
  String? imageError;

  String? selectedCategory;
  String? selectedAddress;
  bool isCategoryDropdownOpen = false;
  bool isAddressDropdownOpen = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _categoryLayerLink = LayerLink();
  final LayerLink _addressLayerLink = LayerLink();
  File? _image;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    plantNameController.addListener(_validatePlantName);
    descriptionController.addListener(_validateDescription);
    locationController.addListener(_validateLocation);
    careInstructionsController.addListener(_validateCareInstructions);
  }

  void _validatePlantName() {
    setState(() {
      if (plantNameController.text.isEmpty) {
        plantNameError = 'Please enter a plant name';
      } else if (plantNameController.text.length < 3) {
        plantNameError = 'Plant name must be at least 3 characters long';
      } else if (!RegExp(
        r'^[a-zA-Z0-9\s-]+$',
      ).hasMatch(plantNameController.text)) {
        plantNameError =
            'Plant name should contain only letters, numbers, spaces and hyphens';
      } else {
        plantNameError = null;
      }
    });
  }

  void _validateDescription() {
    setState(() {
      if (descriptionController.text.isEmpty) {
        descriptionError = 'Please enter a plant description';
      } else if (descriptionController.text.length < 10) {
        descriptionError = 'Description must be at least 10 characters long';
      } else if (descriptionController.text.length > 500) {
        descriptionError = 'Description cannot exceed 500 characters';
      } else {
        descriptionError = null;
      }
    });
  }

  void _validateLocation() {
    setState(() {
      if (locationController.text.isEmpty) {
        locationError = 'Please enter the plant location';
      } else if (locationController.text.length < 3) {
        locationError = 'Location must be at least 3 characters long';
      } else if (!RegExp(
        r'^[a-zA-Z0-9\s-]+$',
      ).hasMatch(locationController.text)) {
        locationError =
            'Location should contain only letters, numbers, spaces and hyphens';
      } else {
        locationError = null;
      }
    });
  }

  void _validateCareInstructions() {
    setState(() {
      if (careInstructionsController.text.isEmpty) {
        careInstructionsError = 'Please enter care instructions';
      } else if (careInstructionsController.text.length < 10) {
        careInstructionsError =
            'Care instructions must be at least 10 characters long';
      } else if (careInstructionsController.text.length > 1000) {
        careInstructionsError =
            'Care instructions cannot exceed 1000 characters';
      } else {
        careInstructionsError = null;
      }
    });
  }

  void _validateCategory() {
    setState(() {
      if (selectedCategory == null) {
        categoryError = 'Please select a plant category';
      } else {
        categoryError = null;
      }
    });
  }

  void _validateAddress() {
    setState(() {
      if (selectedAddress == null) {
        addressError = 'Please select a plant address';
      } else {
        addressError = null;
      }
    });
  }

  void _validateImage() {
    setState(() {
      if (_image == null) {
        imageError = 'Please add a plant photo';
      } else {
        imageError = null;
      }
    });
  }

  bool _validateForm() {
    _validatePlantName();
    _validateDescription();
    _validateLocation();
    _validateCareInstructions();
    _validateCategory();
    _validateAddress();
    _validateImage();

    return plantNameError == null &&
        descriptionError == null &&
        locationError == null &&
        careInstructionsError == null &&
        categoryError == null &&
        addressError == null &&
        imageError == null;
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _showCategoryDropdown() {
    _removeOverlay();
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width * 0.9,
            child: CompositedTransformFollower(
              link: _categoryLayerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height * 0.06),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                shadowColor: AppColors.darkGreen.withOpacity(0.3),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.darkGreen.withOpacity(0.1),
                    ),
                  ),
                  constraints: BoxConstraints(maxHeight: size.height * 0.25),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children:
                        ['Herbs', 'Shrubs', 'Trees', 'Climbers', 'Creepers']
                            .map(
                              (category) => InkWell(
                                onTap: () {
                                  setState(() {
                                    selectedCategory = category;
                                    categorycontroller.text = category;
                                    categoryError = null;
                                  });
                                  _removeOverlay();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selectedCategory == category
                                            ? AppColors.lightGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.white,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.darkGreen.withOpacity(
                                          0.1,
                                        ),
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      color:
                                          selectedCategory == category
                                              ? AppColors.darkGreen
                                              : AppColors.neutralGray,
                                      fontSize: 16,
                                      fontFamily: 'Outfit',
                                      fontWeight:
                                          selectedCategory == category
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _showAddressDropdown() {
    _removeOverlay();
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;

    _overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width * 0.9,
            child: CompositedTransformFollower(
              link: _addressLayerLink,
              showWhenUnlinked: false,
              offset: Offset(0, size.height * 0.06),
              child: Material(
                elevation: 8,
                borderRadius: BorderRadius.circular(16),
                shadowColor: AppColors.darkGreen.withOpacity(0.3),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: AppColors.darkGreen.withOpacity(0.1),
                    ),
                  ),
                  constraints: BoxConstraints(maxHeight: size.height * 0.2),
                  child: ListView(
                    shrinkWrap: true,
                    padding: EdgeInsets.zero,
                    children:
                        ['Home', 'Office']
                            .map(
                              (address) => InkWell(
                                onTap: () {
                                  setState(() {
                                    selectedAddress = address;
                                    addressController.text = address;
                                    addressError = null;
                                  });
                                  _removeOverlay();
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 20,
                                    vertical: 16,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selectedAddress == address
                                            ? AppColors.lightGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.white,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.darkGreen.withOpacity(
                                          0.1,
                                        ),
                                        width: 0.5,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    address,
                                    style: TextStyle(
                                      color:
                                          selectedAddress == address
                                              ? AppColors.darkGreen
                                              : AppColors.neutralGray,
                                      fontSize: 16,
                                      fontFamily: 'Outfit',
                                      fontWeight:
                                          selectedAddress == address
                                              ? FontWeight.w600
                                              : FontWeight.w500,
                                    ),
                                  ),
                                ),
                              ),
                            )
                            .toList(),
                  ),
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  @override
  void dispose() {
    _removeOverlay();
    plantNameController.removeListener(() {});
    descriptionController.removeListener(() {});
    locationController.removeListener(() {});
    careInstructionsController.removeListener(() {});
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        imageError = null;
      });
      Navigator.of(context).pop();
    }
  }

  void _showImagePicker() {
    final size = MediaQuery.of(context).size;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.03,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gray.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  SizedBox(height: size.height * 0.02),
                  Text(
                    'Select Image Source',
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Outfit-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.03),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildImageSourceOption(
                        'Camera',
                        Icons.camera_alt,
                        () => _pickImage(ImageSource.camera),
                        size,
                      ),
                      _buildImageSourceOption(
                        'Gallery',
                        Icons.photo_library,
                        () => _pickImage(ImageSource.gallery),
                        size,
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
    String title,
    IconData icon,
    VoidCallback onTap,
    Size size,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size.width * 0.35,
        padding: EdgeInsets.symmetric(vertical: size.height * 0.025),
        decoration: BoxDecoration(
          color: AppColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: AppColors.mediumGreen.withOpacity(0.3),
            width: 1,
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mediumGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 28, color: Colors.white),
            ),
            SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontFamily: 'Outfit-Medium',
                color: AppColors.darkGreen,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.cream,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: AppColors.darkGreen,
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.of(context).pop(),
            ),
            Text(
              'Add New Plant',
              style: TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontFamily: 'Unbounded-Bold',
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image Upload Section
              _buildImageUploadSection(size),
              SizedBox(height: size.height * 0.025),

              // Plant Information Card
              _buildPlantInfoCard(size),
              SizedBox(height: size.height * 0.025),

              // Care Instructions Card
              _buildCareInstructionsCard(size),
              SizedBox(height: size.height * 0.04),

              // Action Buttons
              _buildActionButtons(size),
              SizedBox(height: size.height * 0.02),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageUploadSection(Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.local_florist,
                    color: AppColors.mediumGreen,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Plant Photo',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            GestureDetector(
              onTap: _showImagePicker,
              child:
                  _image == null
                      ? DottedBorder(
                        borderType: BorderType.RRect,
                        radius: const Radius.circular(16),
                        dashPattern: const [12, 6],
                        color: AppColors.mediumGreen,
                        strokeWidth: 2,
                        child: Container(
                          width: double.infinity,
                          height: size.height * 0.2,
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen.withOpacity(0.05),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: AppColors.mediumGreen.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  Icons.add_a_photo,
                                  size: 32,
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Add Plant Photo',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.darkGreen,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Tap to choose from camera or gallery',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                  color: AppColors.gray,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      : Container(
                        height: size.height * 0.2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: AppColors.mediumGreen,
                            width: 2,
                          ),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Stack(
                            children: [
                              Image.file(
                                _image!,
                                width: double.infinity,
                                height: double.infinity,
                                fit: BoxFit.cover,
                              ),
                              Positioned(
                                right: 12,
                                top: 12,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.edit,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    onPressed: _showImagePicker,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
            ),
            if (imageError != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  imageError!,
                  style: TextStyle(
                    color: AppColors.coral,
                    fontSize: 14,
                    fontFamily: 'Outfit',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlantInfoCard(Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.info_outline,
                    color: AppColors.mediumGreen,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Plant Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            SizedBox(height: 20),

            // Plant Name
            CustomTextInput(
              placeholder: 'Plant Name *',
              controller: plantNameController,
              keyboardType: TextInputType.text,
              maxLines: 1,
              hasError: plantNameError != null,
              errorText: plantNameError,
            ),
            SizedBox(height: 16),

            // Category Dropdown
            _buildSectionLabel('Plant Category'),
            SizedBox(height: 8),
            CompositedTransformTarget(
              link: _categoryLayerLink,
              child: _buildDropdown(
                selectedValue: selectedCategory,
                placeholder: 'Select Category',
                errorText: categoryError,
                onTap: () {
                  setState(() {
                    isCategoryDropdownOpen = !isCategoryDropdownOpen;
                    if (isCategoryDropdownOpen) {
                      _showCategoryDropdown();
                    } else {
                      _removeOverlay();
                    }
                  });
                },
                isOpen: isCategoryDropdownOpen,
              ),
            ),
            SizedBox(height: 16),

            // Description
            _buildSectionLabel('Description'),
            SizedBox(height: 8),
            CustomTextInput(
              placeholder: 'Describe your plant...',
              controller: descriptionController,
              keyboardType: TextInputType.multiline,
              maxLines: 3,
              hasError: descriptionError != null,
              errorText: descriptionError,
            ),
            SizedBox(height: 16),

            // Address Dropdown
            _buildSectionLabel('Plant Address'),
            SizedBox(height: 8),
            CompositedTransformTarget(
              link: _addressLayerLink,
              child: _buildDropdown(
                selectedValue: selectedAddress,
                placeholder: 'Select Address',
                errorText: addressError,
                onTap: () {
                  setState(() {
                    isAddressDropdownOpen = !isAddressDropdownOpen;
                    if (isAddressDropdownOpen) {
                      _showAddressDropdown();
                    } else {
                      _removeOverlay();
                    }
                  });
                },
                isOpen: isAddressDropdownOpen,
              ),
            ),
            SizedBox(height: 16),

            // Location
            CustomTextInput(
              placeholder: 'Plant Location (e.g., Living Room)',
              controller: locationController,
              keyboardType: TextInputType.text,
              maxLines: 1,
              hasError: locationError != null,
              errorText: locationError,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCareInstructionsCard(Size size) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.darkGreen.withOpacity(0.1),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.lightGreen.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.eco,
                    color: AppColors.mediumGreen,
                    size: 20,
                  ),
                ),
                SizedBox(width: 12),
                Text(
                  'Care Instructions',
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: 'Outfit-Bold',
                    color: AppColors.darkGreen,
                  ),
                ),
              ],
            ),
            SizedBox(height: 16),
            CustomTextInput(
              placeholder: 'Enter detailed care instructions...',
              controller: careInstructionsController,
              keyboardType: TextInputType.multiline,
              maxLines: 4,
              hasError: careInstructionsError != null,
              errorText: careInstructionsError,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 16,
        fontFamily: 'Outfit-Medium',
        color: AppColors.darkGreen,
      ),
    );
  }

  Widget _buildDropdown({
    required String? selectedValue,
    required String placeholder,
    required String? errorText,
    required VoidCallback onTap,
    required bool isOpen,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(
            color: errorText != null ? AppColors.coral : AppColors.darkGreen,
            width: 1,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  selectedValue ?? placeholder,
                  style: TextStyle(
                    color:
                        selectedValue == null
                            ? AppColors.gray
                            : AppColors.neutralGray,
                    fontSize: 16,
                    fontFamily: 'Outfit',
                  ),
                ),
                Icon(
                  isOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
              ],
            ),
            if (errorText != null)
              Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  errorText,
                  style: TextStyle(
                    color: AppColors.coral,
                    fontSize: 14,
                    fontFamily: 'Outfit',
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(Size size) {
    return Row(
      children: [
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.gray.withOpacity(0.2),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.darkGreen,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: AppColors.mediumGreen, width: 1.5),
                ),
                elevation: 0,
              ),
              child: Text(
                "CANCEL",
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
        SizedBox(width: size.width * 0.04),
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.mediumGreen.withOpacity(0.4),
                  blurRadius: 15,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: ElevatedButton(
              onPressed: () {
                if (_validateForm()) {
                  final newPlant = Plant(
                    name:
                        plantNameController.text.isNotEmpty
                            ? plantNameController.text
                            : "Unnamed Plant",
                    description: descriptionController.text,
                    location: locationController.text,
                    address: selectedAddress ?? "Home",
                    careInstructions: careInstructionsController.text,
                    imagePath: _image?.path,
                    category: selectedCategory,
                  );
                  Navigator.pop(context, newPlant);
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.mediumGreen,
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: Text(
                "ADD PLANT",
                style: TextStyle(
                  fontFamily: 'Outfit-Bold',
                  fontSize: 16,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
