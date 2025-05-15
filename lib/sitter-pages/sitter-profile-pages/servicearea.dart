import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/add-service-area.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ServiceArea extends StatefulWidget {
  const ServiceArea({super.key});

  @override
  State<ServiceArea> createState() => _ServiceAreaState();
}

class _ServiceAreaState extends State<ServiceArea> {
  List<Map<String, dynamic>> _serviceAreas = [];

  @override
  void initState() {
    super.initState();
    _loadServiceAreas();
  }

  Future<void> _loadServiceAreas() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> serviceAreas = prefs.getStringList('service_areas') ?? [];
    setState(() {
      _serviceAreas =
          serviceAreas
              .map((area) => jsonDecode(area) as Map<String, dynamic>)
              .toList();
    });
  }

  Future<void> _deleteServiceArea(int index) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> serviceAreas = prefs.getStringList('service_areas') ?? [];
    serviceAreas.removeAt(index);
    await prefs.setStringList('service_areas', serviceAreas);
    _loadServiceAreas();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    return Scaffold(
      extendBodyBehindAppBar: false,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        titleSpacing: screenWidth * -0.03,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios,
            size: screenWidth * 0.05,
            color: Colors.white,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        backgroundColor: Colors.green[900],
        title: Text(
          'Service Area',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontFamily: 'Unbounded-Bold',
          ),
        ),
      ),
      body:
          _serviceAreas.isEmpty
              ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/plants.png',
                      height: screenHeight * 0.3,
                      width: screenWidth * 0.8,
                    ),
                    SizedBox(height: screenHeight * 0.01),
                    Text(
                      "You haven't added a Service \n Area yet!",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 20,
                        fontFamily: 'Unbounded-Bold',
                        color: AppColors.mediumGreen,
                      ),
                    ),
                    SizedBox(height: screenHeight * 0.05),
                    Padding(
                      padding: EdgeInsets.all(screenWidth * 0.05),
                      child: CustomButton(
                        text: '+  ADD NEW SERVICE AREA',
                        onPressed: () async {
                          final result = await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => AddServiceArea(),
                            ),
                          );
                          if (result == true) {
                            _loadServiceAreas();
                          }
                        },
                      ),
                    ),
                  ],
                ),
              )
              : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      padding: EdgeInsets.all(screenWidth * 0.03),
                      itemCount: _serviceAreas.length,
                      itemBuilder: (context, index) {
                        final area = _serviceAreas[index];
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    area['name'] ?? 'Unnamed',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w900,
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Medium',
                                    ),
                                  ),
                                  SizedBox(height: screenHeight * 0.005),
                                  Text(
                                    area['address'] ?? 'No address',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Outfit',
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              onSelected: (value) async {
                                if (value == 'edit') {
                                  final result = await Navigator.of(
                                    context,
                                  ).push(
                                    MaterialPageRoute(
                                      builder:
                                          (context) => AddServiceArea(
                                            serviceArea: area,
                                            index: index,
                                          ),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadServiceAreas();
                                  }
                                } else if (value == 'delete') {
                                  _deleteServiceArea(index);
                                }
                              },
                              itemBuilder:
                                  (context) => [
                                    PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.edit,
                                            color: AppColors.coral,
                                            size: screenWidth * 0.04,
                                          ),
                                          SizedBox(width: screenWidth * 0.03),
                                          Text(
                                            'Edit',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.delete,
                                            color: AppColors.coral,
                                            size: screenWidth * 0.04,
                                          ),
                                          SizedBox(width: screenWidth * 0.03),
                                          Text(
                                            'Delete',
                                            style: TextStyle(
                                              fontSize: 16,
                                              fontFamily: 'Outfit',
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                              icon: Icon(Icons.more_vert),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(screenWidth * 0.05),
                    child: CustomButton(
                      text: '+  ADD NEW SERVICE AREA',
                      onPressed: () async {
                        final result = await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => AddServiceArea(),
                          ),
                        );
                        if (result == true) {
                          _loadServiceAreas();
                        }
                      },
                    ),
                  ),
                ],
              ),
    );
  }
}
