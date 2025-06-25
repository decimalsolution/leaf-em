import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/services/plant_service.dart';

class EditPlantInfo extends StatefulWidget {
  final Plant plant;
  const EditPlantInfo({super.key, required this.plant});

  @override
  State<EditPlantInfo> createState() => _EditPlantInfoState();
}

class _EditPlantInfoState extends State<EditPlantInfo> {
  late final TextEditingController plantNameController;
  late final TextEditingController descriptionController;
  late final TextEditingController locationController;
  late final TextEditingController careInstructionsController;
  late final TextEditingController addressController;
  late final TextEditingController categoryController;

  String? plantNameError;
  String? categoryError;
  String? descriptionError;
  String? addressError;
  String? locationError;
  String? careInstructionsError;

  String? selectedAddress;
  String? selectedCategory;
  bool isAddressDropdownOpen = false;
  bool isCategoryDropdownOpen = false;
  bool isLoading = false;
  OverlayEntry? _overlayEntry;
  final LayerLink _addressLayerLink = LayerLink();
  final LayerLink _categoryLayerLink = LayerLink();
  final PlantService _plantService = PlantService();

  @override
  void initState() {
    super.initState();
    plantNameController = TextEditingController(text: widget.plant.name);
    descriptionController = TextEditingController(
      text: widget.plant.description,
    );
    locationController = TextEditingController(
      text: widget.plant.location ?? '',
    );
    careInstructionsController = TextEditingController(
      text: widget.plant.careInstructions ?? '',
    );
    addressController = TextEditingController(text: widget.plant.address ?? '');
    categoryController = TextEditingController(
      text: widget.plant.category ?? '',
    );
    selectedAddress = widget.plant.address;
    selectedCategory = widget.plant.category;

    // Add validation listeners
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

  bool _validateForm() {
    _validatePlantName();
    _validateDescription();
    _validateLocation();
    _validateCareInstructions();
    _validateCategory();
    _validateAddress();

    return plantNameError == null &&
        descriptionError == null &&
        locationError == null &&
        careInstructionsError == null &&
        categoryError == null &&
        addressError == null;
  }

  void _removeOverlay() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  Future<void> _submitPlantData() async {
    if (!_validateForm()) {
      return;
    }

    setState(() {
      isLoading = true;
    });

    try {
      // Convert selected address to address_id if needed
      // For now, using the address text directly
      String? addressId = selectedAddress;

      final result = await _plantService.createPlant(
        name:
            plantNameController.text.isNotEmpty
                ? plantNameController.text
                : "Unnamed Plant",
        plantCategory: selectedCategory,
        description:
            descriptionController.text.isNotEmpty
                ? descriptionController.text
                : null,
        plantLocation:
            locationController.text.isNotEmpty ? locationController.text : null,
        careInstructions:
            careInstructionsController.text.isNotEmpty
                ? careInstructionsController.text
                : null,
        addressId: addressId,
      );

      if (result['success']) {
        // Show success message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Plant information updated successfully!',
                style: TextStyle(color: Colors.white, fontFamily: 'Outfit'),
              ),
              backgroundColor: AppColors.darkGreen,
              duration: Duration(seconds: 2),
            ),
          );

          // Create updated Plant object for local state
          final updatedPlant = Plant(
            name:
                plantNameController.text.isNotEmpty
                    ? plantNameController.text
                    : "Unnamed Plant",
            description: descriptionController.text,
            location: locationController.text,
            address: selectedAddress ?? "Home",
            careInstructions: careInstructionsController.text,
            category: selectedCategory,
            imagePath: widget.plant.imagePath,
          );

          Navigator.pop(context, updatedPlant);
        }
      } else {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                result['message'] ?? 'Failed to update plant information',
                style: TextStyle(color: Colors.white, fontFamily: 'Outfit'),
              ),
              backgroundColor: AppColors.coral,
              duration: Duration(seconds: 3),
            ),
          );
        }
      }
    } catch (e) {
      // Show error message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'An unexpected error occurred',
              style: TextStyle(color: Colors.white, fontFamily: 'Outfit'),
            ),
            backgroundColor: AppColors.coral,
            duration: Duration(seconds: 3),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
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
                                    categoryController.text = category;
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
    plantNameController.dispose();
    descriptionController.dispose();
    locationController.dispose();
    careInstructionsController.dispose();
    addressController.dispose();
    categoryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: size.width * -0.03,
        title: Text(
          'Edit Plant Information',
          style: TextStyle(
            color: AppColors.darkGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            color: AppColors.darkGreen,
            size: size.width * 0.05,
          ),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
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
                    color: Colors.white,
                    border: Border.all(
                      color:
                          categoryError != null
                              ? AppColors.coral
                              : AppColors.darkGreen,
                    ),
                    borderRadius: BorderRadius.circular(size.width * 0.03),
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
                      child: Row(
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
                            color: AppColors.darkGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (categoryError != null)
                Padding(
                  padding: EdgeInsets.only(top: size.height * 0.005),
                  child: Text(
                    categoryError!,
                    style: TextStyle(
                      color: AppColors.coral,
                      fontSize: 14,
                      fontFamily: 'Outfit',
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
                      child: Row(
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
                            color: AppColors.darkGreen,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (addressError != null)
                Padding(
                  padding: EdgeInsets.only(top: size.height * 0.005),
                  child: Text(
                    addressError!,
                    style: TextStyle(
                      color: AppColors.coral,
                      fontSize: 14,
                      fontFamily: 'Outfit',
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
              SizedBox(height: size.height * 0.05),
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        side: BorderSide(color: AppColors.mediumGreen),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.01,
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
                      onPressed: isLoading ? null : _submitPlantData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            isLoading
                                ? AppColors.primaryButton.withOpacity(0.6)
                                : AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.01,
                          ),
                        ),
                      ),
                      child:
                          isLoading
                              ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : const Text(
                                "SAVE CHANGES",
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
