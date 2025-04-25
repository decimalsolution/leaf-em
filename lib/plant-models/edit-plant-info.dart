import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/plant.dart';

class EditPlantInfo extends StatefulWidget {
  const EditPlantInfo({super.key});

  @override
  State<EditPlantInfo> createState() => _EditPlantInfoState();
}

class _EditPlantInfoState extends State<EditPlantInfo> {
  final TextEditingController plantNameController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController careInstructionsController =
      TextEditingController();

  String? selectedAddress;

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
                        final newPlant = Plant(
                          name:
                              plantNameController.text.isNotEmpty
                                  ? plantNameController.text
                                  : "Unnamed Plant",
                          description: descriptionController.text,
                          location: locationController.text,
                          address: selectedAddress ?? "Home",
                          careInstructions: careInstructionsController.text,
                        );
                        Navigator.pop(context, newPlant);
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
              setState(() {
                selectedAddress = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
