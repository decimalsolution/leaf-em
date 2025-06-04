import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/sitter-pages/sitter-profile-pages/add-service-area.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/services/service_area_service.dart';

class ServiceArea extends StatefulWidget {
  const ServiceArea({super.key});

  @override
  State<ServiceArea> createState() => _ServiceAreaState();
}

class _ServiceAreaState extends State<ServiceArea> {
  List<Map<String, dynamic>> _serviceAreas = [];
  bool _isLoading = true;
  String? _error;
  final ServiceAreaService _serviceAreaService = ServiceAreaService();

  @override
  void initState() {
    super.initState();
    _loadServiceAreas();
  }

  Future<void> _loadServiceAreas() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final areas = await _serviceAreaService.getAllServiceAreas();
      setState(() {
        _serviceAreas = areas;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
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
          _isLoading
              ? Center(child: CircularProgressIndicator())
              : _error != null
              ? Center(
                child: Padding(
                  padding: EdgeInsets.all(screenWidth * 0.08),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error, color: Colors.red, size: 48),
                      SizedBox(height: 16),
                      Text(
                        'Failed to load service areas.',
                        style: TextStyle(fontSize: 18, color: Colors.red),
                      ),
                      SizedBox(height: 8),
                      Text(
                        _error!,
                        style: TextStyle(fontSize: 14, color: Colors.grey),
                        textAlign: TextAlign.center,
                      ),
                      SizedBox(height: 24),
                      CustomButton(text: 'Retry', onPressed: _loadServiceAreas),
                    ],
                  ),
                ),
              )
              : _serviceAreas.isEmpty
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
                        print(area);
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    area['label'] ?? 'Unnamed',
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
                                            serviceAreaId: area['_id'],
                                          ),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadServiceAreas();
                                  }
                                } else if (value == 'delete') {
                                  if (_serviceAreas.length == 1) {
                                    final screenWidth =
                                        MediaQuery.of(context).size.width;
                                    final screenHeight =
                                        MediaQuery.of(context).size.height;
                                    await showDialog(
                                      context: context,
                                      builder:
                                          (context) => AlertDialog(
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(16),
                                            ),
                                            content: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Image.asset(
                                                  'assets/images/plants.png',
                                                  height: screenHeight * 0.18,
                                                ),
                                                SizedBox(
                                                  height: screenHeight * 0.02,
                                                ),
                                                Text(
                                                  'Cannot Delete',
                                                  style: TextStyle(
                                                    fontSize: 20,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.lightGreen,
                                                    fontFamily:
                                                        'Unbounded-Bold',
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: screenHeight * 0.02,
                                                ),
                                                Text(
                                                  'You must have at least one service area. Add another before deleting this one.',
                                                  textAlign: TextAlign.center,
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    color: AppColors.darkGray,
                                                    fontFamily: 'Outfit',
                                                  ),
                                                ),
                                                SizedBox(
                                                  height: screenHeight * 0.03,
                                                ),
                                                ElevatedButton(
                                                  onPressed:
                                                      () => Navigator.pop(
                                                        context,
                                                      ),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.primaryButton,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                            screenWidth * 0.01,
                                                          ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'OK',
                                                    style: TextStyle(
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                    );
                                    return;
                                  }
                                  final screenWidth =
                                      MediaQuery.of(context).size.width;
                                  final screenHeight =
                                      MediaQuery.of(context).size.height;
                                  final confirm = await showDialog<bool>(
                                    context: context,
                                    builder:
                                        (context) => AlertDialog(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          content: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Image.asset(
                                                'assets/images/plants.png',
                                                height: screenHeight * 0.18,
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.02,
                                              ),
                                              Text(
                                                'Delete Service Area',
                                                style: TextStyle(
                                                  fontSize: 20,
                                                  fontWeight: FontWeight.bold,
                                                  color: AppColors.lightGreen,
                                                  fontFamily: 'Unbounded-Bold',
                                                ),
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.02,
                                              ),
                                              Text(
                                                'Are you sure you want to delete this service area?',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  color: AppColors.darkGray,
                                                  fontFamily: 'Outfit',
                                                ),
                                              ),
                                              SizedBox(
                                                height: screenHeight * 0.03,
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceEvenly,
                                                children: [
                                                  ElevatedButton(
                                                    onPressed:
                                                        () => Navigator.pop(
                                                          context,
                                                          false,
                                                        ),
                                                    style: ElevatedButton.styleFrom(
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              screenWidth *
                                                                  0.01,
                                                            ),
                                                      ),
                                                      backgroundColor:
                                                          Colors.white,
                                                      side: BorderSide(
                                                        color:
                                                            AppColors.darkGreen,
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'No',
                                                      style: TextStyle(
                                                        color:
                                                            AppColors.darkGreen,
                                                      ),
                                                    ),
                                                  ),
                                                  ElevatedButton(
                                                    onPressed:
                                                        () => Navigator.pop(
                                                          context,
                                                          true,
                                                        ),
                                                    style: ElevatedButton.styleFrom(
                                                      backgroundColor:
                                                          AppColors
                                                              .primaryButton,
                                                      shape: RoundedRectangleBorder(
                                                        borderRadius:
                                                            BorderRadius.circular(
                                                              screenWidth *
                                                                  0.01,
                                                            ),
                                                      ),
                                                    ),
                                                    child: Text(
                                                      'Yes',
                                                      style: TextStyle(
                                                        color: Colors.white,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                  );
                                  if (confirm == true) {
                                    setState(() {
                                      _isLoading = true;
                                    });
                                    try {
                                      await _serviceAreaService
                                          .deleteServiceArea(area['_id']);
                                      await _loadServiceAreas();
                                    } catch (e) {
                                      setState(() {
                                        _error = e.toString();
                                        _isLoading = false;
                                      });
                                    }
                                  }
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
