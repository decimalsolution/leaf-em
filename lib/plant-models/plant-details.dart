import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/edit-plant-info.dart';
import 'package:leaf_em/plant-models/plant.dart';

class PlantDetailScreen extends StatelessWidget {
  final Plant plant;
  final Function(Plant) onDelete;

  const PlantDetailScreen({
    Key? key,
    required this.plant,
    required this.onDelete,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: Colors.grey[200],
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        titleSpacing: -15,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          'My Plants',
          style: TextStyle(
            color: AppColors.mediumGreen,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (context) => EditPlantInfo()));
            },
            child: Text(
              'Edit',
              style: TextStyle(
                color: AppColors.darkGreen,
                fontSize: 18,
                fontFamily: 'Outfit',
              ),
            ),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            alignment: Alignment.topRight,
            children: [
              Container(
                width: double.infinity,
                height: size.height * 0.25,
                color: AppColors.cream,
                child: _buildImageWidget(context),
              ),
              Padding(
                padding: EdgeInsets.all(size.width * 0.05),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.darkGreen,
                    borderRadius: BorderRadius.circular(size.width * 0.05),
                  ),
                  child: IconButton(
                    icon: Icon(
                      Icons.camera_alt_outlined,
                      color: AppColors.cream,
                    ),
                    onPressed: () {},
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              height: double.infinity,
              padding: EdgeInsets.all(size.width * 0.05),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(size.width * 0.09),
                  topRight: Radius.circular(size.width * 0.09),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    plant.name.toUpperCase(),
                    style: TextStyle(
                      fontSize: 20,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.darkGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    'Description:',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.lightGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    plant.description.isNotEmpty
                        ? plant.description
                        : 'Not provided',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    'Plant Address:',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.lightGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    (plant.address ?? '').isNotEmpty
                        ? plant.address!
                        : 'Not provided',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    'Plant Location:',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.lightGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    (plant.location ?? '').isNotEmpty
                        ? plant.location!
                        : 'Not provided',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Care Instructions:',
                    style: TextStyle(
                      fontSize: 18,
                      fontFamily: 'Unbounded-Bold',
                      color: AppColors.lightGreen,
                    ),
                  ),
                  SizedBox(height: size.height * 0.01),
                  Text(
                    (plant.careInstructions ?? '').isNotEmpty
                        ? plant.careInstructions!
                        : 'Not provided',
                    style: const TextStyle(
                      fontSize: 18,
                      fontFamily: 'Outfit',
                      color: Colors.black,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.all(size.width * 0.05),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => EditPlantInfo(),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      side: BorderSide(color: AppColors.mediumGreen),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.01),
                      ),
                    ),
                    child: Text(
                      "Edit",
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
                      showDialog(
                        context: context,
                        builder:
                            (context) => AlertDialog(
                              title: const Text('Delete Plant'),
                              content: Text(
                                'Are you sure you want to delete ${plant.name}?',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.of(context).pop(),
                                  child: Text(
                                    'Cancel',
                                    style: TextStyle(
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {
                                    onDelete(plant);
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pop();
                                  },
                                  child: Text(
                                    'Delete',
                                    style: TextStyle(
                                      color: AppColors.darkGreen,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryButton,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(size.width * 0.01),
                      ),
                    ),
                    child: const Text(
                      "Delete",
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
          ),
          // Container(
          //   width: double.infinity,
          //   padding: EdgeInsets.symmetric(horizontal: size.width * 0.05),
          //   color: Color(0xFFF6F2EB),
          //   child: TextButton(
          //     onPressed: () {
          //       showDialog(
          //         context: context,
          //         builder:
          //             (context) => AlertDialog(
          //               title: const Text('Delete Plant'),
          //               content: Text(
          //                 'Are you sure you want to delete ${plant.name}?',
          //               ),
          //               actions: [
          //                 TextButton(
          //                   onPressed: () => Navigator.of(context).pop(),
          //                   child: Text(
          //                     'Cancel',
          //                     style: TextStyle(color: AppColors.darkGreen),
          //                   ),
          //                 ),
          //                 TextButton(
          //                   onPressed: () {
          //                     onDelete(plant);
          //                     Navigator.of(context).pop();
          //                     Navigator.of(context).pop();
          //                   },
          //                   child: Text(
          //                     'Delete',
          //                     style: TextStyle(color: AppColors.darkGreen),
          //                   ),
          //                 ),
          //               ],
          //             ),
          //       );
          //     },
          //     style: TextButton.styleFrom(
          //       backgroundColor: Colors.transparent,
          //       padding: const EdgeInsets.symmetric(vertical: 16.0),
          //     ),
          //     child: Align(
          //       alignment: Alignment.centerLeft,
          //       child: Text(
          //         'Delete Plant',
          //         style: TextStyle(
          //           color: AppColors.coral,
          //           fontSize: 16,
          //           fontFamily: 'Outfit-Bold',
          //         ),
          //       ),
          //     ),
          //   ),
          // ),
          SizedBox(height: size.height * 0.05),
        ],
      ),
    );
  }

  Widget _buildImageWidget(BuildContext context) {
    if (plant.imagePath == null || plant.imagePath!.isEmpty) {
      return Center(
        child: Icon(
          Icons.spa,
          size: MediaQuery.of(context).size.width * 0.2,
          color: AppColors.mediumGreen,
        ),
      );
    }

    try {
      final file = File(plant.imagePath!);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Center(
              child: Icon(
                Icons.spa,
                size: MediaQuery.of(context).size.width * 0.2,
                color: AppColors.mediumGreen,
              ),
            );
          },
        );
      } else {
        return Center(
          child: Icon(
            Icons.spa,
            size: MediaQuery.of(context).size.width * 0.2,
            color: AppColors.mediumGreen,
          ),
        );
      }
    } catch (e) {
      return Center(
        child: Icon(
          Icons.spa,
          size: MediaQuery.of(context).size.width * 0.2,
          color: AppColors.mediumGreen,
        ),
      );
    }
  }
}
