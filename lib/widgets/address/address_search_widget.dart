import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/utils/geocoding_service.dart';

class AddressSearchWidget extends StatefulWidget {
  final String hintText;
  final Function(LatLng, AddressFormData) onLocationSelected;
  final TextEditingController? controller;
  final bool showTitle;
  final String title;
  final String subtitle;

  const AddressSearchWidget({
    super.key,
    required this.onLocationSelected,
    this.hintText = 'Search for an address...',
    this.controller,
    this.showTitle = true,
    this.title = 'Find Your Location',
    this.subtitle = 'Search or tap on the map to select',
  });

  @override
  State<AddressSearchWidget> createState() => _AddressSearchWidgetState();
}

class _AddressSearchWidgetState extends State<AddressSearchWidget> {
  late TextEditingController _searchController;
  final FocusNode _searchFocusNode = FocusNode();
  final GeocodingService _geocodingService = GeocodingService();

  List<AddressSuggestion> _suggestions = [];
  bool _showSuggestions = false;
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _searchController = widget.controller ?? TextEditingController();

    _searchFocusNode.addListener(() {
      if (_searchFocusNode.hasFocus) {
        setState(() {
          _showSuggestions = _suggestions.isNotEmpty;
        });
      }
    });
  }

  @override
  void dispose() {
    if (widget.controller == null) {
      _searchController.dispose();
    }
    _searchFocusNode.dispose();
    _geocodingService.dispose();
    super.dispose();
  }

  Future<void> _searchAddresses(String query) async {
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
        _showSuggestions = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final suggestions = await _geocodingService.searchAddressSuggestions(
        query,
      );
      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _showSuggestions =
              suggestions.isNotEmpty && _searchFocusNode.hasFocus;
          _isSearching = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isSearching = false;
          _showSuggestions = false;
        });
      }
    }
  }

  void _selectSuggestion(AddressSuggestion suggestion) async {
    setState(() {
      _searchController.text = suggestion.displayName;
      _showSuggestions = false;
    });

    try {
      final addressData = await _geocodingService.reverseGeocode(
        suggestion.coordinates,
      );
      widget.onLocationSelected(suggestion.coordinates, addressData);
    } catch (e) {
      // Handle error
      print('Error getting address data: $e');
    }

    _searchFocusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;
    final screenHeight = MediaQuery.of(context).size.height;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight:
              keyboardHeight > 0
                  ? screenHeight - keyboardHeight - 100
                  : screenHeight * 0.6,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 12),
                child: Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.gray.withOpacity(0.5),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),

              // Header
              if (widget.showTitle)
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.lightGreen.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(
                          Icons.search,
                          color: AppColors.darkGreen,
                          size: 20,
                        ),
                      ),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.title,
                              style: TextStyle(
                                fontSize: 18,
                                fontFamily: 'Unbounded-Bold',
                                color: AppColors.darkGreen,
                              ),
                            ),
                            Text(
                              widget.subtitle,
                              style: TextStyle(
                                fontSize: 13,
                                fontFamily: 'Outfit-Regular',
                                color: AppColors.gray,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Search input
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.cream.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color:
                          _searchFocusNode.hasFocus
                              ? AppColors.lightGreen
                              : AppColors.gray.withOpacity(0.3),
                      width: 1.5,
                    ),
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    decoration: InputDecoration(
                      hintText: widget.hintText,
                      hintStyle: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 16,
                        fontFamily: 'Outfit-Regular',
                      ),
                      prefixIcon:
                          _isSearching
                              ? Padding(
                                padding: EdgeInsets.all(12),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      AppColors.lightGreen,
                                    ),
                                  ),
                                ),
                              )
                              : Icon(
                                Icons.search,
                                color: AppColors.gray,
                                size: 20,
                              ),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                icon: Icon(Icons.clear, color: AppColors.gray),
                                onPressed: () {
                                  _searchController.clear();
                                  setState(() {
                                    _suggestions = [];
                                    _showSuggestions = false;
                                  });
                                },
                              )
                              : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    style: TextStyle(
                      fontSize: 16,
                      fontFamily: 'Outfit-Regular',
                      color: AppColors.darkGreen,
                    ),
                    onChanged: _searchAddresses,
                  ),
                ),
              ),

              // Suggestions dropdown
              if (_showSuggestions && _suggestions.isNotEmpty)
                Container(
                  margin: EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.gray.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  constraints: BoxConstraints(
                    maxHeight: keyboardHeight > 0 ? 150 : 200,
                  ),
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(vertical: 8),
                    itemCount: _suggestions.length,
                    separatorBuilder:
                        (context, index) => Divider(
                          height: 1,
                          color: AppColors.gray.withOpacity(0.2),
                        ),
                    itemBuilder: (context, index) {
                      final suggestion = _suggestions[index];
                      return ListTile(
                        dense: true,
                        leading: Icon(
                          Icons.location_on,
                          color: AppColors.lightGreen,
                          size: 20,
                        ),
                        title: Text(
                          suggestion.displayName,
                          style: TextStyle(
                            fontSize: 14,
                            fontFamily: 'Outfit-Regular',
                            color: AppColors.darkGreen,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onTap: () => _selectSuggestion(suggestion),
                      );
                    },
                  ),
                ),

              SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
