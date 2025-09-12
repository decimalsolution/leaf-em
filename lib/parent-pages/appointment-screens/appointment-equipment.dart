import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/parent-pages/appointment-screens/appointment-date-time.dart';
import 'package:leaf_em/parent-pages/appointment-screens/summary.dart';
import 'package:leaf_em/widgets/appointment_header.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/progress-divider.dart';
import 'package:leaf_em/services/chemical_equipment_service.dart';
import 'package:leaf_em/utils/service-selection-state.dart';

class AppointmentEquipment extends StatefulWidget {
  const AppointmentEquipment({super.key});

  @override
  _AppointmentEquipmentState createState() => _AppointmentEquipmentState();
}

class _AppointmentEquipmentState extends State<AppointmentEquipment>
    with TickerProviderStateMixin {
  Map<String, dynamic> _equipmentSelections = {};
  List<String> _customEquipment = [];
  bool _isLoading = true;
  String? _errorMessage;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _fetchChemicalEquipments();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _fetchChemicalEquipments() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final service = ChemicalEquipmentService();
    final result = await service.fetchChemicalEquipments();

    if (result['success'] == true && result['data'] is List) {
      final List<dynamic> items = result['data'];
      // Filter out any "Other" option from database
      final filteredItems =
          items.where((item) {
            final name =
                (item is Map ? (item['name'] ?? '') : item.toString())
                    .toLowerCase();
            return name != 'other';
          }).toList();

      setState(() {
        _equipmentSelections = {
          for (var item in filteredItems)
            (item is String ? item : (item['_id'] ?? '').toString()): {
              ...item,
              'selected': ServiceSelectionState().chemicalEquipment.any((e) {
                if (e is Map<String, dynamic>) {
                  return (e['_id'] ?? '').toString() ==
                      (item is String ? item : (item['_id'] ?? '').toString());
                }
                return false;
              }),
            },
        };

        // Load any previously selected custom equipment from global state
        _customEquipment = List<String>.from(
          ServiceSelectionState().customChemicalEquipment,
        );

        // Add "Other" option at the end
        _equipmentSelections['other'] = {
          '_id': 'other',
          'name': 'Other',
          'selected': false,
        };

        _isLoading = false;
      });
      _animationController.forward();
    } else {
      setState(() {
        _errorMessage = result['message'] ?? 'Failed to load equipment.';
        _isLoading = false;
      });
    }
  }

  void _toggleEquipmentSelection(String equipmentId) {
    if (equipmentId == 'other') {
      _showCustomEquipmentDialog();
    } else {
      setState(() {
        _equipmentSelections[equipmentId] = {
          ..._equipmentSelections[equipmentId],
          'selected': !(_equipmentSelections[equipmentId]['selected'] ?? false),
        };
      });
    }
  }

  int get _selectedCount {
    return _equipmentSelections.entries
            .where((entry) => entry.value['selected'] == true)
            .length +
        _customEquipment.length;
  }

  void _showCustomEquipmentDialog() {
    final TextEditingController controller = TextEditingController();
    String? errorMessage;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              contentPadding: EdgeInsets.zero,
              content: Container(
                width: MediaQuery.of(context).size.width * 0.85,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.white,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: AppColors.mediumGreen.withOpacity(0.05),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(20),
                          topRight: Radius.circular(20),
                        ),
                      ),
                      child: Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  AppColors.mediumGreen,
                                  AppColors.lightGreen,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.mediumGreen.withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Add Custom Equipment',
                            style: TextStyle(
                              fontSize: 18,
                              fontFamily: 'Outfit-Bold',
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Add equipment you have that\'s not listed',
                            style: TextStyle(
                              fontSize: 13,
                              fontFamily: 'Outfit',
                              color: AppColors.gray,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),

                    // Content
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Equipment Name',
                            style: TextStyle(
                              fontSize: 14,
                              fontFamily: 'Outfit-SemiBold',
                              color: AppColors.darkGreen,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: TextField(
                              controller: controller,
                              autofocus: true,
                              maxLength: 40,
                              decoration: InputDecoration(
                                hintText:
                                    'e.g., Misting bottle, Plant stakes...',
                                hintStyle: TextStyle(
                                  color: AppColors.gray.withOpacity(0.6),
                                  fontFamily: 'Outfit',
                                  fontSize: 14,
                                ),
                                filled: true,
                                fillColor: AppColors.cream.withOpacity(0.3),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.gray.withOpacity(0.2),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.mediumGreen,
                                    width: 2,
                                  ),
                                ),
                                errorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.coral,
                                    width: 1.5,
                                  ),
                                ),
                                focusedErrorBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(
                                    color: AppColors.coral,
                                    width: 2,
                                  ),
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 12,
                                ),
                                counterText: '',
                                errorText: errorMessage,
                                errorStyle: TextStyle(
                                  fontFamily: 'Outfit',
                                  fontSize: 12,
                                ),
                                prefixIcon: Container(
                                  margin: EdgeInsets.all(8),
                                  padding: EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: AppColors.mediumGreen.withOpacity(
                                      0.1,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Icon(
                                    Icons.build_rounded,
                                    color: AppColors.mediumGreen,
                                    size: 16,
                                  ),
                                ),
                              ),
                              textCapitalization: TextCapitalization.words,
                              style: TextStyle(
                                fontFamily: 'Outfit-Medium',
                                fontSize: 14,
                                color: Colors.black87,
                              ),
                              onChanged: (value) {
                                if (errorMessage != null) {
                                  setDialogState(() {
                                    errorMessage = null;
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(height: 12),

                          // Suggestions
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.lightGreen.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.lightGreen.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.lightbulb_outline,
                                      color: AppColors.mediumGreen,
                                      size: 14,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Suggestions:',
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontFamily: 'Outfit-SemiBold',
                                        color: AppColors.mediumGreen,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(height: 3),
                                Text(
                                  'Humidity meter, Plant supports, Grow lights, Organic pest spray',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontFamily: 'Outfit',
                                    color: AppColors.gray,
                                    height: 1.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Actions
                    Container(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                      child: Row(
                        children: [
                          Expanded(
                            child: TextButton(
                              onPressed: () => Navigator.of(context).pop(),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                'Cancel',
                                style: TextStyle(
                                  color: AppColors.gray,
                                  fontFamily: 'Outfit-Medium',
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 8),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton(
                              onPressed: () {
                                final equipmentName = controller.text.trim();
                                if (equipmentName.isEmpty) {
                                  setDialogState(() {
                                    errorMessage =
                                        'Please enter equipment name';
                                  });
                                } else if (equipmentName.length < 2) {
                                  setDialogState(() {
                                    errorMessage =
                                        'Name must be at least 2 characters';
                                  });
                                } else if (_customEquipment.contains(
                                  equipmentName,
                                )) {
                                  setDialogState(() {
                                    errorMessage =
                                        'This equipment is already added';
                                  });
                                } else {
                                  setState(() {
                                    _customEquipment.add(equipmentName);
                                  });
                                  Navigator.of(context).pop();
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.mediumGreen,
                                foregroundColor: Colors.white,
                                elevation: 2,
                                shadowColor: AppColors.mediumGreen.withOpacity(
                                  0.2,
                                ),
                                padding: EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.add, size: 16),
                                  SizedBox(width: 4),
                                  Text(
                                    'Add Equipment',
                                    style: TextStyle(
                                      fontFamily: 'Outfit-SemiBold',
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showDeleteConfirmation(String equipmentName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: MediaQuery.of(context).size.width * 0.8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: Colors.white,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.coral.withOpacity(0.05),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppColors.coral.withOpacity(0.15),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          color: AppColors.coral,
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Remove Equipment',
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: 'Outfit-Bold',
                          color: AppColors.darkGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'This action cannot be undone',
                        style: TextStyle(
                          fontSize: 13,
                          fontFamily: 'Outfit',
                          color: AppColors.gray,
                        ),
                      ),
                    ],
                  ),
                ),

                // Content
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit',
                            color: Colors.black87,
                            height: 1.4,
                          ),
                          children: [
                            TextSpan(text: 'Are you sure you want to remove '),
                            TextSpan(
                              text: '"$equipmentName"',
                              style: TextStyle(
                                fontFamily: 'Outfit-SemiBold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            TextSpan(text: ' from your custom equipment list?'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Actions
                Container(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextButton(
                          onPressed: () => Navigator.of(context).pop(),
                          style: TextButton.styleFrom(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            'Cancel',
                            style: TextStyle(
                              color: AppColors.gray,
                              fontFamily: 'Outfit-Medium',
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            setState(() {
                              _customEquipment.removeWhere(
                                (item) => item == equipmentName,
                              );
                            });
                            Navigator.of(context).pop();
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.coral,
                            foregroundColor: Colors.white,
                            elevation: 1,
                            padding: EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_outline_rounded, size: 16),
                              SizedBox(width: 4),
                              Text(
                                'Remove',
                                style: TextStyle(
                                  fontFamily: 'Outfit-SemiBold',
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Map<String, dynamic>> _getAllEquipmentItems() {
    List<Map<String, dynamic>> allItems = [];

    // Add regular equipment (excluding "other")
    _equipmentSelections.entries.where((entry) => entry.key != 'other').forEach(
      (entry) {
        allItems.add({...entry.value, 'key': entry.key});
      },
    );

    // Add custom equipment
    for (String customItem in _customEquipment) {
      allItems.add({
        '_id': 'custom_${customItem.hashCode}',
        'name': customItem,
        'selected': true,
        'isCustom': true,
        'key': 'custom_${customItem.hashCode}',
      });
    }

    // Add "Other" option at the end
    if (_equipmentSelections.containsKey('other')) {
      allItems.add({
        ..._equipmentSelections['other']!,
        'isOther': true,
        'key': 'other',
      });
    }

    return allItems;
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Header Section
            Container(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: screenWidth * 0.04),
                child: AppointmentHeader(
                  title: 'EQUIPMENT/CHEMICALS',
                  currentStep: 5,
                  totalSteps: 6,
                  screenHeight: screenHeight,
                  icon: Icons.build_rounded,
                  onBackPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ),
            ),

            // Content Section
            Expanded(
              child:
                  _isLoading
                      ? _buildLoadingState()
                      : _errorMessage != null
                      ? _buildErrorState()
                      : _buildEquipmentList(screenWidth, screenHeight),
            ),

            // Bottom Section with Selected Count and Continue Button
            Container(
              color: Colors.white,
              child: SafeArea(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(
                    screenWidth * 0.03,
                    screenWidth * 0.015,
                    screenWidth * 0.03,
                    screenWidth * 0.03,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (_selectedCount > 0)
                        Container(
                          width: double.infinity,
                          padding: EdgeInsets.symmetric(
                            horizontal: screenWidth * 0.025,
                            vertical: screenHeight * 0.006,
                          ),
                          margin: EdgeInsets.only(bottom: screenHeight * 0.008),
                          decoration: BoxDecoration(
                            color: AppColors.lightGreen.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: AppColors.lightGreen,
                              width: 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.mediumGreen,
                                size: 16,
                              ),
                              SizedBox(width: screenWidth * 0.015),
                              Text(
                                '$_selectedCount equipment${_selectedCount != 1 ? ' items' : ''} selected',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontFamily: 'Outfit-Medium',
                                  color: AppColors.mediumGreen,
                                ),
                              ),
                            ],
                          ),
                        ),
                      CustomButton(
                        text: 'CONTINUE',
                        onPressed: () {
                          final predefinedEquipment = <Map<String, dynamic>>[];

                          // Gather selected predefined equipment (excluding "other")
                          _equipmentSelections.entries
                              .where((entry) {
                                return entry.key != 'other' &&
                                    entry.value['selected'] == true;
                              })
                              .forEach((entry) {
                                predefinedEquipment.add(
                                  Map<String, dynamic>.from(entry.value),
                                );
                              });

                          // Save to global state
                          final state = ServiceSelectionState();
                          state.chemicalEquipment = predefinedEquipment;
                          state.customChemicalEquipment = List<String>.from(
                            _customEquipment,
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => Summary()),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppColors.mediumGreen),
            strokeWidth: 3,
          ),
          SizedBox(height: 16),
          Text(
            'Loading equipment options...',
            style: TextStyle(
              fontSize: 16,
              fontFamily: 'Outfit-Medium',
              color: AppColors.gray,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.coral.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.error_outline_rounded,
                size: 48,
                color: AppColors.coral,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: TextStyle(
                fontSize: 20,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              _errorMessage ?? 'Unable to load equipment options',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit',
                color: AppColors.gray,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _fetchChemicalEquipments,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryButton,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEquipmentList(double screenWidth, double screenHeight) {
    return Column(
      children: [
        // Instructions Section
        Container(
          width: double.infinity,
          margin: EdgeInsets.fromLTRB(
            screenWidth * 0.03,
            screenWidth * 0.015,
            screenWidth * 0.03,
            screenWidth * 0.015,
          ),
          padding: EdgeInsets.all(screenWidth * 0.03),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.mediumGreen.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(
                      Icons.info_outline_rounded,
                      color: AppColors.mediumGreen,
                      size: 16,
                    ),
                  ),
                  SizedBox(width: screenWidth * 0.025),
                  Expanded(
                    child: Text(
                      'Available Equipment',
                      style: TextStyle(
                        fontSize: 15,
                        fontFamily: 'Outfit-SemiBold',
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.008),
              Text(
                'Select any equipment you have available that your plant sitter can use during the appointment. This helps ensure they have everything needed for proper plant care.',
                style: TextStyle(
                  fontSize: 13,
                  fontFamily: 'Outfit',
                  color: AppColors.gray,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),

        // Equipment List
        Expanded(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.03),
              child: ListView.builder(
                padding: EdgeInsets.only(
                  top: screenHeight * 0.008,
                  bottom: screenHeight * 0.008,
                ),
                itemCount: _getAllEquipmentItems().length,
                itemBuilder: (context, index) {
                  final equipmentItem = _getAllEquipmentItems()[index];
                  final bool isCustom = equipmentItem['isCustom'] ?? false;
                  final bool isOther = equipmentItem['isOther'] ?? false;
                  final bool isSelected =
                      isCustom ? true : (equipmentItem['selected'] ?? false);

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: EdgeInsets.only(bottom: screenHeight * 0.008),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color:
                            isSelected
                                ? AppColors.mediumGreen
                                : Colors.transparent,
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                              isSelected
                                  ? AppColors.mediumGreen.withOpacity(0.15)
                                  : Colors.black.withOpacity(0.06),
                          blurRadius: isSelected ? 8 : 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap:
                            isCustom
                                ? null
                                : () => _toggleEquipmentSelection(
                                  equipmentItem['key'],
                                ),
                        borderRadius: BorderRadius.circular(12),
                        child: Padding(
                          padding: EdgeInsets.all(screenWidth * 0.03),
                          child: Row(
                            children: [
                              // Equipment Icon
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color:
                                      isSelected
                                          ? AppColors.mediumGreen.withOpacity(
                                            0.15,
                                          )
                                          : AppColors.cream,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  _getEquipmentIcon(
                                    equipmentItem['name'] ?? '',
                                  ),
                                  color:
                                      isSelected
                                          ? AppColors.mediumGreen
                                          : AppColors.gray,
                                  size: 18,
                                ),
                              ),

                              SizedBox(width: screenWidth * 0.025),

                              // Equipment Name
                              Expanded(
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        equipmentItem['name'] ?? '',
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontFamily: 'Outfit-Medium',
                                          color:
                                              isSelected
                                                  ? AppColors.darkGreen
                                                  : Colors.black87,
                                          height: 1.2,
                                        ),
                                      ),
                                    ),
                                    if (isCustom)
                                      Container(
                                        margin: EdgeInsets.only(right: 8),
                                        child: Material(
                                          color: Colors.transparent,
                                          child: InkWell(
                                            onTap:
                                                () => _showDeleteConfirmation(
                                                  equipmentItem['name'],
                                                ),
                                            borderRadius: BorderRadius.circular(
                                              6,
                                            ),
                                            child: Container(
                                              padding: EdgeInsets.all(4),
                                              decoration: BoxDecoration(
                                                color: AppColors.coral
                                                    .withOpacity(0.1),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                                border: Border.all(
                                                  color: AppColors.coral
                                                      .withOpacity(0.3),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Icon(
                                                Icons.delete_outline_rounded,
                                                size: 20,
                                                color: AppColors.coral,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              // Selection Indicator
                              AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color:
                                      isSelected
                                          ? AppColors.mediumGreen
                                          : Colors.transparent,
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        isSelected
                                            ? AppColors.mediumGreen
                                            : Colors.grey.shade300,
                                    width: 2,
                                  ),
                                ),
                                child:
                                    isSelected
                                        ? Icon(
                                          Icons.check,
                                          size: 12,
                                          color: Colors.white,
                                        )
                                        : null,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }

  IconData _getEquipmentIcon(String equipmentName) {
    final name = equipmentName.toLowerCase();
    if (name == 'other') {
      return Icons.add_rounded;
    } else if (name.contains('watering') || name.contains('water')) {
      return Icons.water_drop_rounded;
    } else if (name.contains('fertilizer') || name.contains('nutrient')) {
      return Icons.eco_rounded;
    } else if (name.contains('scissors') ||
        name.contains('pruning') ||
        name.contains('shear')) {
      return Icons.content_cut_rounded;
    } else if (name.contains('pot') || name.contains('container')) {
      return Icons.local_florist_rounded;
    } else if (name.contains('soil') || name.contains('dirt')) {
      return Icons.landscape_rounded;
    } else if (name.contains('spray') || name.contains('mist')) {
      return Icons.water_drop_outlined;
    } else if (name.contains('light') || name.contains('lamp')) {
      return Icons.wb_sunny_rounded;
    } else if (name.contains('glove')) {
      return Icons.back_hand_rounded;
    } else if (name.contains('tool')) {
      return Icons.handyman_rounded;
    } else {
      return Icons.build_rounded;
    }
  }
}
