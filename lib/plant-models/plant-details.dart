import 'dart:io';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/plant-models/edit-plant-info.dart';
import 'package:leaf_em/plant-models/plant.dart';
import 'package:image_picker/image_picker.dart';

class PlantDetailScreen extends StatefulWidget {
  final Plant plant;
  final Function(Plant) onDelete;
  final Function(Plant)? onUpdate;

  const PlantDetailScreen({
    super.key,
    required this.plant,
    required this.onDelete,
    this.onUpdate,
  });

  @override
  _PlantDetailScreenState createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  File? _image;
  final ImagePicker _picker = ImagePicker();
  late Plant _currentPlant;

  @override
  void initState() {
    super.initState();
    _currentPlant = widget.plant;
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
        _currentPlant.imagePath = pickedFile.path;
      });
      if (widget.onUpdate != null) {
        widget.onUpdate!(_currentPlant);
      }
      Navigator.of(context).pop();
    }
  }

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
            onPressed: () async {
              final updatedPlant = await Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => EditPlantInfo(plant: _currentPlant),
                ),
              );
              if (updatedPlant != null) {
                setState(() {
                  _currentPlant = updatedPlant;
                });
                if (widget.onUpdate != null) {
                  widget.onUpdate!(updatedPlant);
                }
              }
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
                    onPressed: () {
                      showModalBottomSheet<void>(
                        context: context,
                        builder: (BuildContext context) {
                          return SizedBox(
                            height: size.height * 0.2,
                            child: Center(
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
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
                                              () => _pickImage(
                                                ImageSource.camera,
                                              ),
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
                                              () => _pickImage(
                                                ImageSource.gallery,
                                              ),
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
                    _currentPlant.name.toUpperCase(),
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
                    _currentPlant.description.isNotEmpty
                        ? _currentPlant.description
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
                    (_currentPlant.address ?? '').isNotEmpty
                        ? _currentPlant.address!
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
                    (_currentPlant.location ?? '').isNotEmpty
                        ? _currentPlant.location!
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
                    (_currentPlant.careInstructions ?? '').isNotEmpty
                        ? _currentPlant.careInstructions!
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
                    onPressed: () async {
                      final updatedPlant = await Navigator.of(context).push(
                        MaterialPageRoute(
                          builder:
                              (context) => EditPlantInfo(plant: _currentPlant),
                        ),
                      );
                      if (updatedPlant != null) {
                        setState(() {
                          _currentPlant = updatedPlant;
                        });
                        if (widget.onUpdate != null) {
                          widget.onUpdate!(updatedPlant);
                        }
                      }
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
                              contentPadding: EdgeInsets.zero,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                              content: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      vertical: size.height * 0.02,
                                    ),
                                    child: Image.asset(
                                      'assets/images/remove-plant-illustration.png',
                                      fit: BoxFit.cover,
                                      // width: size.width * 0.09,
                                      height: size.width * 0.3,
                                    ),
                                  ),
                                  Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: size.width * 0.05,
                                    ),
                                    child: Text(
                                      'Are you sure you want to remove this plant?',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontFamily: 'Unbounded-Bold',
                                        color: AppColors.mediumGreen,
                                      ),
                                    ),
                                  ),
                                  SizedBox(height: size.height * 0.02),
                                  Divider(
                                    height: size.height * 0.01,
                                    color: AppColors.gray,
                                    indent: size.width * 0.05,
                                    endIndent: size.width * 0.05,
                                  ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextButton(
                                          onPressed:
                                              () => Navigator.of(context).pop(),
                                          style: TextButton.styleFrom(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.only(
                                                bottomLeft: Radius.circular(16),
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            'CANCEL',
                                            style: TextStyle(
                                              color: Colors.green.shade700,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Container(
                                        width: 1,
                                        height: size.height * 0.05,
                                        color: AppColors.gray,
                                      ),
                                      Expanded(
                                        child: TextButton(
                                          onPressed: () {
                                            widget.onDelete(_currentPlant);
                                            Navigator.of(context).pop();
                                            Navigator.of(context).pop();
                                          },
                                          style: TextButton.styleFrom(
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.only(
                                                bottomRight: Radius.circular(
                                                  16,
                                                ),
                                              ),
                                            ),
                                          ),
                                          child: Text(
                                            'YES, REMOVE',
                                            style: TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 16),
                                ],
                              ),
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
          SizedBox(height: size.height * 0.05),
        ],
      ),
    );
  }

  Widget _buildImageWidget(BuildContext context) {
    if (_image != null) {
      return Image.file(
        _image!,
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
    }
    if (_currentPlant.imagePath != null &&
        _currentPlant.imagePath!.isNotEmpty) {
      try {
        final file = File(_currentPlant.imagePath!);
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
        }
      } catch (e) {
        print(e);
      }
    }
    return Center(
      child: Icon(
        Icons.spa,
        size: MediaQuery.of(context).size.width * 0.2,
        color: AppColors.mediumGreen,
      ),
    );
  }
}
