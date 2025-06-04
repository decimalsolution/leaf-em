import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';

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
  OverlayEntry? _overlayEntry;
  final LayerLink _addressLayerLink = LayerLink();
  final LayerLink _categoryLayerLink = LayerLink();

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

    // Add listeners to clear errors when text changes
    plantNameController.addListener(() {
      if (plantNameController.text.isNotEmpty) {
        setState(() => plantNameError = null);
      }
    });
    descriptionController.addListener(() {
      if (descriptionController.text.isNotEmpty) {
        setState(() => descriptionError = null);
      }
    });
    locationController.addListener(() {
      if (locationController.text.isNotEmpty) {
        setState(() => locationError = null);
      }
    });
    careInstructionsController.addListener(() {
      if (careInstructionsController.text.isNotEmpty) {
        setState(() => careInstructionsError = null);
      }
    });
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

  bool _validateForm() {
    bool isValid = true;
    setState(() {
      plantNameError = null;
      categoryError = null;
      descriptionError = null;
      addressError = null;
      locationError = null;
      careInstructionsError = null;

      if (plantNameController.text.trim().isEmpty) {
        plantNameError = 'Please enter a plant name';
        isValid = false;
      }

      if (selectedCategory == null) {
        categoryError = 'Please select a plant category';
        isValid = false;
      }

      if (descriptionController.text.trim().isEmpty) {
        descriptionError = 'Please enter a plant description';
        isValid = false;
      }

      if (selectedAddress == null) {
        addressError = 'Please select a plant address';
        isValid = false;
      }

      if (locationController.text.trim().isEmpty) {
        locationError = 'Please enter the plant location';
        isValid = false;
      }

      if (careInstructionsController.text.trim().isEmpty) {
        careInstructionsError = 'Please enter care instructions';
        isValid = false;
      }
    });

    return isValid;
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
                    border: Border.all(color: AppColors.darkGreen),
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
                    border: Border.all(color: AppColors.darkGreen),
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
                      onPressed: () {
                        if (_validateForm()) {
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
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryButton,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            size.width * 0.01,
                          ),
                        ),
                      ),
                      child: const Text(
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
          ),
        ],
      ),
    );
  }
}
