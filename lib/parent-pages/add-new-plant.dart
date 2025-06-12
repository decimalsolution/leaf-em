import 'dart:io';
import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/utils/validators.dart';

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
                elevation: 4,
                borderRadius: BorderRadius.circular(size.width * 0.03),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                    border: Border.all(color: AppColors.darkGreen),
                  ),
                  constraints: BoxConstraints(maxHeight: size.height * 0.2),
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
                                    horizontal: size.width * 0.03,
                                    vertical: size.height * 0.015,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selectedCategory == category
                                            ? AppColors.mediumGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.white,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.darkGreen.withOpacity(
                                          0.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    category,
                                    style: TextStyle(
                                      color:
                                          selectedCategory == category
                                              ? AppColors.darkGreen
                                              : Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit',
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
                elevation: 4,
                borderRadius: BorderRadius.circular(size.width * 0.03),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                    border: Border.all(color: AppColors.darkGreen),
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
                                    horizontal: size.width * 0.03,
                                    vertical: size.height * 0.015,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        selectedAddress == address
                                            ? AppColors.mediumGreen.withOpacity(
                                              0.1,
                                            )
                                            : Colors.white,
                                    border: Border(
                                      bottom: BorderSide(
                                        color: AppColors.darkGreen.withOpacity(
                                          0.2,
                                        ),
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    address,
                                    style: TextStyle(
                                      color:
                                          selectedAddress == address
                                              ? AppColors.darkGreen
                                              : Colors.black,
                                      fontSize: 16,
                                      fontFamily: 'Outfit',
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
    // Remove listeners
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

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
            Text(
              'Add New Plant',
              style: TextStyle(
                color: AppColors.mediumGreen,
                fontSize: 24,
                fontFamily: 'Unbounded-Bold',
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GestureDetector(
                onTap: () {
                  showModalBottomSheet<void>(
                    context: context,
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
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      onPressed:
                                          () => _pickImage(ImageSource.camera),
                                      icon: Icon(
                                        Icons.camera,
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
                                      color: Colors.red,
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      onPressed:
                                          () => _pickImage(ImageSource.gallery),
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
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.w500,
                                      color: Colors.black,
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
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _image == null
                        ? DottedBorder(
                          borderType: BorderType.RRect,
                          radius: const Radius.circular(12),
                          dashPattern: const [8, 4],
                          color: Colors.grey,
                          strokeWidth: 2,
                          child: Padding(
                            padding: EdgeInsets.symmetric(
                              vertical: size.height * 0.02,
                              horizontal: size.width * 0.05,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Container(
                                  padding: EdgeInsets.all(size.width * 0.03),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.grey[300],
                                  ),
                                  child: const Icon(
                                    Icons.file_upload_outlined,
                                    size: 28,
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: size.width * 0.05),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Upload Plant Photo',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Outfit',
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        const Text(
                                          "Choose from ",
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const Text(
                                          "gallery",
                                          style: TextStyle(
                                            fontSize: 14,
                                            decoration:
                                                TextDecoration.underline,
                                            fontFamily: 'Outfit',
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        )
                        : Container(
                          height: size.height * 0.2,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.mediumGreen,
                              width: 2,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              children: [
                                Image.file(
                                  _image!,
                                  width: double.infinity,
                                  height: double.infinity,
                                  fit: BoxFit.cover,
                                ),
                                Positioned(
                                  right: 10,
                                  top: 10,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: IconButton(
                                      icon: const Icon(
                                        Icons.edit,
                                        color: Colors.white,
                                      ),
                                      onPressed: () {
                                        showModalBottomSheet<void>(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return SizedBox(
                                              height: size.height * 0.2,
                                              child: Center(
                                                child: Row(
                                                  mainAxisAlignment:
                                                      MainAxisAlignment
                                                          .spaceEvenly,
                                                  children: [
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                                color:
                                                                    Colors.red,
                                                                shape:
                                                                    BoxShape
                                                                        .circle,
                                                              ),
                                                          child: IconButton(
                                                            onPressed:
                                                                () => _pickImage(
                                                                  ImageSource
                                                                      .camera,
                                                                ),
                                                            icon: Icon(
                                                              Icons.camera,
                                                              size:
                                                                  size.width *
                                                                  0.1,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height:
                                                              size.height *
                                                              0.01,
                                                        ),
                                                        const Text(
                                                          'Camera',
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.black,
                                                            fontFamily:
                                                                'Outfit',
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    Column(
                                                      mainAxisAlignment:
                                                          MainAxisAlignment
                                                              .center,
                                                      children: [
                                                        Container(
                                                          decoration:
                                                              BoxDecoration(
                                                                color:
                                                                    Colors.red,
                                                                shape:
                                                                    BoxShape
                                                                        .circle,
                                                              ),
                                                          child: IconButton(
                                                            onPressed:
                                                                () => _pickImage(
                                                                  ImageSource
                                                                      .gallery,
                                                                ),
                                                            icon: Icon(
                                                              Icons.image,
                                                              size:
                                                                  size.width *
                                                                  0.1,
                                                              color:
                                                                  Colors.white,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          height:
                                                              size.height *
                                                              0.01,
                                                        ),
                                                        const Text(
                                                          'Gallery',
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontFamily:
                                                                'Outfit',
                                                            fontWeight:
                                                                FontWeight.w500,
                                                            color: Colors.black,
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
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    if (imageError != null)
                      Padding(
                        padding: EdgeInsets.only(top: size.height * 0.005),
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
              SizedBox(height: size.height * 0.02),
              buildTextField(
                "Enter your Plant Name",
                "e.g. Snake Plant",
                plantNameController,
              ),
              Text(
                'Select Plant Category',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Outfit',
                ),
              ),
              SizedBox(height: size.height * 0.01),
              CompositedTransformTarget(
                link: _categoryLayerLink,
                child: Container(
                  decoration: BoxDecoration(
                    border: Border.all(
                      color:
                          categoryError != null
                              ? AppColors.coral
                              : AppColors.darkGreen,
                    ),
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                    color: Colors.white,
                  ),
                  child: InkWell(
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
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.03,
                        vertical: size.height * 0.015,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                selectedCategory ?? 'Select a Category',
                                style: TextStyle(
                                  color:
                                      selectedCategory == null
                                          ? AppColors.gray
                                          : Colors.black,
                                  fontSize: 18,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                              Icon(
                                isCategoryDropdownOpen
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color:
                                    categoryError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                              ),
                            ],
                          ),
                          if (categoryError != null)
                            Padding(
                              padding: EdgeInsets.only(
                                top: size.height * 0.005,
                              ),
                              child: Text(
                                categoryError!,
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
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.01),
              buildTextArea(
                "Description",
                "Type your text here...",
                descriptionController,
              ),
              Text(
                'Add Plant Address',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Outfit',
                ),
              ),
              SizedBox(height: size.height * 0.01),
              CompositedTransformTarget(
                link: _addressLayerLink,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(
                      color:
                          addressError != null
                              ? AppColors.coral
                              : AppColors.darkGreen,
                    ),
                    borderRadius: BorderRadius.circular(size.width * 0.03),
                  ),
                  child: InkWell(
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
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: size.width * 0.03,
                        vertical: size.height * 0.015,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                selectedAddress ?? 'Select an Address',
                                style: TextStyle(
                                  color:
                                      selectedAddress == null
                                          ? AppColors.gray
                                          : Colors.black,
                                  fontSize: 18,
                                  fontFamily: 'Outfit',
                                ),
                              ),
                              Icon(
                                isAddressDropdownOpen
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color:
                                    addressError != null
                                        ? AppColors.coral
                                        : AppColors.darkGreen,
                              ),
                            ],
                          ),
                          if (addressError != null)
                            Padding(
                              padding: EdgeInsets.only(
                                top: size.height * 0.005,
                              ),
                              child: Text(
                                addressError!,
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
                  ),
                ),
              ),
              SizedBox(height: size.height * 0.01),
              buildTextField(
                "Enter your Plant Location",
                "e.g. Living Room",
                locationController,
              ),
              buildTextArea(
                "Enter Care Instructions",
                "List your care instructions here...",
                careInstructionsController,
              ),
              SizedBox(height: size.height * 0.01),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        side: BorderSide(color: AppColors.mediumGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.03,
                          ),
                        ),
                      ),
                      child: Text(
                        "CANCEL",
                        style: TextStyle(
                          color: AppColors.darkGreen,
                          fontFamily: 'Outfit-Bold',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: size.width * 0.05),
                  Expanded(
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
                        backgroundColor: AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.03,
                          ),
                        ),
                      ),
                      child: const Text(
                        "ADD PLANT",
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Outfit-Bold',
                          fontSize: 14,
                        ),
                      ),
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
  }

  Widget buildTextField(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    final size = MediaQuery.of(context).size;
    String? errorText;
    if (label == "Enter your Plant Name") {
      errorText = plantNameError;
    } else if (label == "Enter your Plant Location") {
      errorText = locationError;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.015),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'Outfit',
            ),
          ),
          SizedBox(height: size.height * 0.01),
          TextField(
            controller: controller,
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontFamily: 'Outfit',
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              disabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              errorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.coral),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.coral),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit-Light',
              ),
              errorText: errorText,
              errorStyle: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit',
              ),
              contentPadding: EdgeInsets.symmetric(
                vertical: size.height * 0.02,
                horizontal: size.width * 0.04,
              ),
            ),
            onChanged: (value) {
              if (label == "Enter your Plant Name") {
                _validatePlantName();
              } else if (label == "Enter your Plant Location") {
                _validateLocation();
              }
            },
          ),
        ],
      ),
    );
  }

  Widget buildTextArea(
    String label,
    String hint,
    TextEditingController controller,
  ) {
    final size = MediaQuery.of(context).size;
    String? errorText;
    if (label == "Description") {
      errorText = descriptionError;
    } else if (label == "Enter Care Instructions") {
      errorText = careInstructionsError;
    }

    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.015),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'Outfit',
            ),
          ),
          SizedBox(height: size.height * 0.01),
          TextField(
            controller: controller,
            maxLines: 3,
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontFamily: 'Outfit',
            ),
            decoration: InputDecoration(
              filled: true,
              fillColor: Colors.white,
              enabledBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(
                  color:
                      errorText != null ? AppColors.coral : AppColors.darkGreen,
                ),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              errorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.coral),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.coral),
                borderRadius: BorderRadius.circular(size.width * 0.03),
              ),
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit-Light',
              ),
              errorText: errorText,
              errorStyle: TextStyle(
                color: AppColors.coral,
                fontSize: 14,
                fontFamily: 'Outfit',
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.01,
              ),
            ),
            onChanged: (value) {
              if (label == "Description") {
                _validateDescription();
              } else if (label == "Enter Care Instructions") {
                _validateCareInstructions();
              }
            },
          ),
        ],
      ),
    );
  }
}
