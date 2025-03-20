import 'dart:io';

import 'package:flutter/material.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:image_picker/image_picker.dart';
import 'package:leaf_em/app-colors.dart';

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

  String? selectedAddress;
  // ignore: unused_field
  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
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
                child: DottedBorder(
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
                                    decoration: TextDecoration.underline,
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
                ),
              ),
              SizedBox(height: size.height * 0.02),
              buildTextField(
                "Enter your Plant Name",
                "e.g. Snake Plant",
                plantNameController,
              ),
              buildTextArea(
                "Description",
                "Type your text here...",
                descriptionController,
              ),
              buildDropdownField(),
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
                        Navigator.pop(context);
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
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: AppColors.darkGreen),
              ),
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit-Light',
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.01),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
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
            maxLines: 4,
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontFamily: 'Outfit',
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit-Light',
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.01),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.green[900]!),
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

  Widget buildDropdownField() {
    final size = MediaQuery.of(context).size;
    return Padding(
      padding: EdgeInsets.only(bottom: size.height * 0.015),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Add Plant Address",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              fontFamily: 'Outfit',
            ),
          ),
          SizedBox(height: size.height * 0.01),
          DropdownButtonFormField<String>(
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(size.width * 0.01),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: Colors.green[900]!),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
              ),
            ),
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontFamily: 'Outfit',
            ),
            hint: Text(
              "e.g. Home",
              style: TextStyle(
                color: AppColors.gray,
                fontSize: 18,
                fontFamily: 'Outfit',
              ),
            ),
            items:
                ["Home", "Office", "Garden", "Other"]
                    .map(
                      (address) => DropdownMenuItem(
                        value: address,
                        child: Text(
                          address,
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 18,
                            fontFamily: 'Outfit',
                          ),
                        ),
                      ),
                    )
                    .toList(),
            onChanged: (value) {
              selectedAddress = value;
            },
          ),
        ],
      ),
    );
  }
}
