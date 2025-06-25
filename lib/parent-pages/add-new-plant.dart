import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/bloc/user/user_bloc.dart';
import 'package:leaf_em/bloc/user/user_state.dart';
import 'package:leaf_em/models/address.dart';

import 'package:leaf_em/services/address_service.dart';
import 'package:leaf_em/utils/global_variables.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/services/plant_service.dart';
import 'package:leaf_em/services/file_service.dart';

class AddNewPlant extends StatefulWidget {
  final String? plantId; // null for add mode, plantId for edit mode

  const AddNewPlant({super.key, this.plantId});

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
  String? _existingImageUrl; // For storing existing image URL when editing
  bool _imageChanged = false; // Track if image was changed during editing
  final ImagePicker _picker = ImagePicker();

  // Address fetching state variables
  List<Address> userAddresses = [];
  bool isAddressesLoading = true;
  String? addressesError;

  // Loading and error states for plant data fetching
  bool _isLoadingPlant = false;
  String? _loadError;
  Map<String, dynamic>? _currentPlant; // Store the fetched plant data

  // Check if we're in edit mode
  bool get isEditMode => widget.plantId != null;

  @override
  void initState() {
    super.initState();
    _initializeWidget();
    _fetchAddresses();
    plantNameController.addListener(_validatePlantName);
    descriptionController.addListener(_validateDescription);
    locationController.addListener(_validateLocation);
    careInstructionsController.addListener(_validateCareInstructions);
  }

  Future<void> _initializeWidget() async {
    if (isEditMode) {
      await _fetchPlantData();
    }
  }

  Future<void> _fetchAddresses() async {
    setState(() {
      isAddressesLoading = true;
      addressesError = null;
    });
    try {
      final userState = context.read<UserBloc>().state;
      if (userState is! UserLoaded) {
        setState(() {
          addressesError = 'User not loaded';
          isAddressesLoading = false;
        });
        return;
      }
      final fetched = await AddressService().fetchAddresses();
      final filteredAddresses =
          fetched.where((a) => a.userId == userState.user.id).toList();
      setState(() {
        userAddresses = filteredAddresses;
        isAddressesLoading = false;
        // Set default selectedAddress to first address id if available and not already set
        if (userAddresses.isNotEmpty && selectedAddress == null) {
          selectedAddress = userAddresses.first.id;
          addressController.text = userAddresses.first.addressName;
        }
      });
    } catch (e) {
      setState(() {
        addressesError = e.toString();
        isAddressesLoading = false;
      });
    }
  }

  Future<void> _fetchPlantData() async {
    if (widget.plantId == null) return;

    setState(() {
      _isLoadingPlant = true;
      _loadError = null;
    });

    try {
      final plantService = PlantService();
      print(widget.plantId);
      final result = await plantService.fetchPlantById(widget.plantId!);

      if (result['success'] == true && result['data'] != null) {
        print(result['data']);
        final plant = result['data'];
        _currentPlant = plant;
        _populateFormFields(plant);
      } else {
        setState(() {
          _loadError = result['message'] ?? 'Failed to load plant data';
        });
      }
    } catch (e) {
      setState(() {
        _loadError =
            'An error occurred while loading plant data: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoadingPlant = false;
      });
    }
  }

  void _populateFormFields(Map<String, dynamic> plant) {
    setState(() {
      // Pre-populate all fields with existing plant data
      plantNameController.text = plant['name'] ?? '';
      descriptionController.text = plant['description'] ?? '';
      locationController.text = plant['location'] ?? '';
      careInstructionsController.text = plant['careInstructions'] ?? '';

      // Get category from summary if available
      final categoryFromSummary = plant['summary']?['categoryLabel'];
      selectedCategory =
          (categoryFromSummary != null &&
                  categoryFromSummary != 'Uncategorized')
              ? categoryFromSummary
              : null;
      categorycontroller.text = selectedCategory ?? '';

      selectedAddress = plant['address'];
      // Find the address name from userAddresses for display
      if (plant['address'] != null && userAddresses.isNotEmpty) {
        final address = userAddresses.firstWhere(
          (a) => a.id == plant['address'],
          orElse:
              () => Address(
                id: '',
                userId: '',
                addressName: '',
                isPrimary: false,
                label: '',
                createdAt: DateTime.now(),
                updatedAt: DateTime.now(),
              ),
        );
        if (address.id.isNotEmpty) {
          addressController.text = address.addressName;
        } else {
          addressController.text = plant['address'] ?? '';
        }
      } else {
        addressController.text = plant['address'] ?? '';
      }

      // Get image URL from plantImage object
      _existingImageUrl = plant['plantImage']?['url'];
    });
  }

  Future<void> _refreshPlantData() async {
    if (isEditMode) {
      await _fetchPlantData();
    }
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
      if (descriptionController.text.isNotEmpty) {
        if (descriptionController.text.length < 10) {
          descriptionError = 'Description must be at least 10 characters long';
        } else if (descriptionController.text.length > 500) {
          descriptionError = 'Description cannot exceed 500 characters';
        } else {
          descriptionError = null;
        }
      } else {
        descriptionError = null;
      }
    });
  }

  void _validateLocation() {
    setState(() {
      if (locationController.text.isNotEmpty) {
        if (locationController.text.length < 3) {
          locationError = 'Location must be at least 3 characters long';
        } else if (!RegExp(
          r'^[a-zA-Z0-9\s-]+$',
        ).hasMatch(locationController.text)) {
          locationError =
              'Location should contain only letters, numbers, spaces and hyphens';
        } else {
          locationError = null;
        }
      } else {
        locationError = null;
      }
    });
  }

  void _validateCareInstructions() {
    setState(() {
      if (careInstructionsController.text.isNotEmpty) {
        if (careInstructionsController.text.length < 10) {
          careInstructionsError =
              'Care instructions must be at least 10 characters long';
        } else if (careInstructionsController.text.length > 1000) {
          careInstructionsError =
              'Care instructions cannot exceed 1000 characters';
        } else {
          careInstructionsError = null;
        }
      } else {
        careInstructionsError = null;
      }
    });
  }

  void _validateCategory() {
    setState(() {
      categoryError = null;
    });
  }

  void _validateAddress() {
    setState(() {
      addressError = null;
    });
  }

  void _validateImage() {
    setState(() {
      // In edit mode, image is optional since there might be an existing image
      if (!isEditMode && _image == null) {
        imageError = 'Please select a plant image';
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
                  constraints: BoxConstraints(maxHeight: size.height * 0.3),
                  child:
                      isAddressesLoading
                          ? Container(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: CircularProgressIndicator(
                                color: AppColors.mediumGreen,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                          : addressesError != null
                          ? Container(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                addressesError!,
                                style: TextStyle(
                                  color: AppColors.coral,
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                          : userAddresses.isEmpty
                          ? Container(
                            padding: EdgeInsets.all(20),
                            child: Center(
                              child: Text(
                                'No saved addresses found',
                                style: TextStyle(
                                  color: AppColors.gray,
                                  fontSize: 14,
                                  fontFamily: 'Outfit',
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          )
                          : ListView(
                            shrinkWrap: true,
                            padding: EdgeInsets.zero,
                            children:
                                userAddresses
                                    .map(
                                      (address) => InkWell(
                                        onTap: () {
                                          setState(() {
                                            selectedAddress = address.id;
                                            addressController.text =
                                                address.addressName;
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
                                                selectedAddress == address.id
                                                    ? AppColors.lightGreen
                                                        .withOpacity(0.1)
                                                    : Colors.white,
                                            border: Border(
                                              bottom: BorderSide(
                                                color: AppColors.darkGreen
                                                    .withOpacity(0.1),
                                                width: 0.5,
                                              ),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                address.addressName,
                                                style: TextStyle(
                                                  color:
                                                      selectedAddress ==
                                                              address.id
                                                          ? AppColors.darkGreen
                                                          : AppColors
                                                              .neutralGray,
                                                  fontSize: 16,
                                                  fontFamily: 'Outfit',
                                                  fontWeight:
                                                      selectedAddress ==
                                                              address.id
                                                          ? FontWeight.w600
                                                          : FontWeight.w500,
                                                ),
                                              ),
                                              if (address.address != null &&
                                                  address.address!.isNotEmpty)
                                                Padding(
                                                  padding: EdgeInsets.only(
                                                    top: 4,
                                                  ),
                                                  child: Text(
                                                    address.address!,
                                                    style: TextStyle(
                                                      color: AppColors.gray,
                                                      fontSize: 14,
                                                      fontFamily: 'Outfit',
                                                    ),
                                                    maxLines: 2,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                            ],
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
        _imageChanged = true; // Mark that image was changed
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
        titleSpacing: size.width * -0.03,
        elevation: 0,
        backgroundColor: AppColors.darkGreen,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: size.width * 0.04,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEditMode ? 'Edit Plant' : 'Add New Plant',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        bottom: PreferredSize(
          preferredSize: Size.fromHeight(0),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.lightGreen.withOpacity(0.6),
                  AppColors.mediumGreen.withOpacity(0.3),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ),
      body: SafeArea(child: _buildBody(size)),
    );
  }

  Widget _buildBody(Size size) {
    // Show loading state when fetching plant data
    if (_isLoadingPlant) {
      return Center(
        child: Container(
          padding: EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(color: AppColors.mediumGreen),
              SizedBox(height: 16),
              Text(
                'Loading plant data...',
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

    // Show error state if plant data failed to load
    if (_loadError != null) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.darkGreen.withOpacity(0.1),
                      blurRadius: 15,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(Icons.error_outline, size: 48, color: AppColors.coral),
                    SizedBox(height: 16),
                    Text(
                      'Failed to Load Plant',
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Outfit-Bold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      _loadError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontFamily: 'Outfit',
                        color: AppColors.gray,
                      ),
                    ),
                    SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => Navigator.pop(context),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: AppColors.darkGreen,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: AppColors.mediumGreen,
                                  width: 1.5,
                                ),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Go Back',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: _fetchPlantData,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.mediumGreen,
                              foregroundColor: Colors.white,
                              padding: EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: Text(
                              'Retry',
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                              ),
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
      );
    }

    // Show the main form
    return SingleChildScrollView(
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
              child: _buildImageDisplay(size),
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

  Widget _buildImageDisplay(Size size) {
    // Priority: New image > Existing image > Placeholder
    if (_image != null) {
      // Show newly selected image
      return Container(
        height: size.height * 0.2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mediumGreen, width: 2),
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
                    icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                    onPressed: _showImagePicker,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else if (isEditMode &&
        _existingImageUrl != null &&
        _existingImageUrl!.isNotEmpty) {
      // Show existing image from URL

      String finalURL = apiBaseUrl.replaceAll('/api', '') + _existingImageUrl!;

      return Container(
        height: size.height * 0.2,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mediumGreen, width: 2),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: Stack(
            children: [
              Image.network(
                finalURL,
                width: double.infinity,
                height: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 32,
                            color: AppColors.gray,
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Failed to load image',
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.gray,
                              fontFamily: 'Outfit',
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return Container(
                    color: AppColors.lightGreen.withOpacity(0.1),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.mediumGreen,
                        value:
                            loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                    loadingProgress.expectedTotalBytes!
                                : null,
                      ),
                    ),
                  );
                },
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
                    icon: const Icon(Icons.edit, color: Colors.white, size: 20),
                    onPressed: _showImagePicker,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    } else {
      // Show placeholder for adding image
      return DottedBorder(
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
                isEditMode ? 'Change Plant Photo' : 'Add Plant Photo',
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
      );
    }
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
                selectedValue:
                    selectedAddress != null && userAddresses.isNotEmpty
                        ? userAddresses
                            .firstWhere(
                              (a) => a.id == selectedAddress,
                              orElse:
                                  () => Address(
                                    id: '',
                                    userId: '',
                                    addressName: 'Select Address',
                                    isPrimary: false,
                                    label: '',
                                    createdAt: DateTime.now(),
                                    updatedAt: DateTime.now(),
                                  ),
                            )
                            .addressName
                        : null,
                placeholder:
                    isAddressesLoading
                        ? 'Loading addresses...'
                        : userAddresses.isEmpty
                        ? 'No addresses available'
                        : 'Select Address',
                errorText: addressError,
                onTap: () {
                  if (!isAddressesLoading && userAddresses.isNotEmpty) {
                    setState(() {
                      isAddressDropdownOpen = !isAddressDropdownOpen;
                      if (isAddressDropdownOpen) {
                        _showAddressDropdown();
                      } else {
                        _removeOverlay();
                      }
                    });
                  }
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
              onPressed: () async {
                if (_validateForm()) {
                  // Show loading indicator
                  showDialog(
                    context: context,
                    barrierDismissible: false,
                    builder: (BuildContext context) {
                      return Center(
                        child: Container(
                          padding: EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircularProgressIndicator(
                                color: AppColors.mediumGreen,
                              ),
                              SizedBox(height: 16),
                              Text(
                                isEditMode
                                    ? 'Updating plant...'
                                    : 'Creating plant...',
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
                    },
                  );

                  try {
                    String? plantImageId;
                    bool shouldCloseDialog = true;

                    // Handle image upload only if image was changed or it's a new plant
                    if ((_image != null && _imageChanged) ||
                        (!isEditMode && _image != null)) {
                      final fileService = FileService();
                      final uploadResult = await fileService.uploadFiles([
                        _image!,
                      ]);

                      if (uploadResult['success'] == true &&
                          uploadResult['data'] != null) {
                        // Get the first uploaded file's ID
                        final files = uploadResult['data'] as List;
                        if (files.isNotEmpty) {
                          plantImageId = files[0]['_id'];
                        }
                      } else {
                        // Handle upload error
                        if (mounted && shouldCloseDialog) {
                          Navigator.pop(context); // Close loading dialog
                          shouldCloseDialog = false;
                        }
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                uploadResult['message'] ??
                                    'Failed to upload image',
                              ),
                              backgroundColor: AppColors.coral,
                            ),
                          );
                        }
                        return;
                      }
                    }

                    final plantService = PlantService();
                    Map<String, dynamic> result;

                    if (isEditMode) {
                      // Update existing plant
                      result = await plantService.updatePlant(
                        plantId: widget.plantId!,
                        plantImageId:
                            plantImageId, // Only set if image was changed
                        plantCategory: selectedCategory,
                        name:
                            plantNameController.text.isNotEmpty
                                ? plantNameController.text
                                : null,
                        description:
                            descriptionController.text.isNotEmpty
                                ? descriptionController.text
                                : null,
                        plantLocation:
                            locationController.text.isNotEmpty
                                ? locationController.text
                                : null,
                        careInstructions:
                            careInstructionsController.text.isNotEmpty
                                ? careInstructionsController.text
                                : null,
                        addressId: selectedAddress,
                      );
                    } else {
                      // Create new plant
                      result = await plantService.createPlant(
                        plantImageId: plantImageId,
                        plantCategory: selectedCategory,
                        name:
                            plantNameController.text.isNotEmpty
                                ? plantNameController.text
                                : "Unnamed Plant",
                        description:
                            descriptionController.text.isNotEmpty
                                ? descriptionController.text
                                : null,
                        plantLocation:
                            locationController.text.isNotEmpty
                                ? locationController.text
                                : null,
                        careInstructions:
                            careInstructionsController.text.isNotEmpty
                                ? careInstructionsController.text
                                : null,
                        addressId: selectedAddress,
                      );
                    }

                    // Close loading dialog safely
                    if (mounted && shouldCloseDialog) {
                      Navigator.pop(context);
                      shouldCloseDialog = false;
                    }

                    if (result['success'] == true) {
                      // Success - show success message and navigate back
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isEditMode
                                  ? 'Plant updated successfully!'
                                  : 'Plant created successfully!',
                            ),
                            backgroundColor: AppColors.mediumGreen,
                          ),
                        );
                        Navigator.pop(
                          context,
                          true,
                        ); // Return true to indicate success
                      }
                    } else {
                      // Handle API error
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              result['message'] ??
                                  (isEditMode
                                      ? 'Failed to update plant'
                                      : 'Failed to create plant'),
                            ),
                            backgroundColor: AppColors.coral,
                          ),
                        );
                      }
                    }
                  } catch (e) {
                    // Close loading dialog safely
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      if (mounted) {
                        Navigator.of(context, rootNavigator: true).pop();
                      }
                    });
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('An error occurred: ${e.toString()}'),
                          backgroundColor: AppColors.coral,
                        ),
                      );
                    }
                  }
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
                isEditMode ? "UPDATE PLANT" : "ADD PLANT",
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
