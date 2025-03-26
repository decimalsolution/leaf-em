import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/bed-garden.dart';
import 'package:leaf_em/parent-pages/appointment-screens/potted-plants.dart';

class RequestServices extends StatefulWidget {
  const RequestServices({super.key});

  @override
  State<RequestServices> createState() => _RequestServicesState();
}

class _RequestServicesState extends State<RequestServices> {
  bool isPotted = true;
  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: AppColors.mediumGreen),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Request Services",
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: screenHeight * 0.02),
            Center(
              child: Container(
                width: screenWidth * 0.7,
                height: screenHeight * 0.075,
                margin: EdgeInsets.symmetric(horizontal: screenWidth * 0.07),
                decoration: BoxDecoration(
                  color: AppColors.darkGreen,
                  borderRadius: BorderRadius.circular(screenWidth * 0.04),
                ),
                child: Row(
                  children: [
                    _buildTabButton('Potted', isPotted),
                    _buildTabButton('Bed & Garden', !isPotted),
                  ],
                ),
              ),
            ),
            SizedBox(height: screenHeight * 0.02),
            Expanded(
              child:
                  isPotted ? _buildPottedSection() : _buildBedGardenSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTabButton(String text, bool isSelected) {
    final size = MediaQuery.of(context).size;
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isPotted = (text == 'Potted');
          });
        },
        child: Container(
          margin: EdgeInsets.all(size.width * 0.02),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isSelected ? Colors.black : Colors.white,
              fontFamily: 'Outfit-Thin',
              fontWeight: FontWeight.w900,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

Widget _buildPottedSection() {
  return PottedPlants();
}

Widget _buildBedGardenSection() {
  return BedGarden();
}
