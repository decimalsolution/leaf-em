import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:leaf_em/app-colors.dart';
import 'package:leaf_em/models/address_form_data.dart';
import 'package:leaf_em/widgets/address/radius_slider_widget.dart';
import 'package:leaf_em/widgets/custom-button.dart';
import 'package:leaf_em/widgets/custom-dropdown.dart';
import 'package:leaf_em/widgets/custom-textinput.dart';
import 'package:leaf_em/utils/validators.dart';

class AddressFormWidget extends StatefulWidget {
  final AddressFormConfig config;
  final AddressFormData? initialData;
  final Function(AddressFormData) onFormSubmit;
  final bool isLoading;
  final String submitButtonText;

  const AddressFormWidget({
    super.key,
    required this.config,
    required this.onFormSubmit,
    this.initialData,
    this.isLoading = false,
    this.submitButtonText = 'SUBMIT',
  });

  @override
  State<AddressFormWidget> createState() => _AddressFormWidgetState();
}

class _AddressFormWidgetState extends State<AddressFormWidget> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  late TextEditingController _addressNameController;
  late TextEditingController _fullAddressController;
  late TextEditingController _street1Controller;
  late TextEditingController _street2Controller;
  late TextEditingController _cityController;
  late TextEditingController _zipCodeController;
  late TextEditingController _apartmentController;
  late TextEditingController _entryInstructionsController;

  // Focus nodes
  late FocusNode _addressNameFocus;
  late FocusNode _fullAddressFocus;
  late FocusNode _street1Focus;
  late FocusNode _street2Focus;
  late FocusNode _cityFocus;
  late FocusNode _zipCodeFocus;
  late FocusNode _apartmentFocus;
  late FocusNode _entryInstructionsFocus;

  // State variables
  String? selectedState;
  double _radius = 5.0;

  // Validation errors
  Map<String, String?> _errors = {};

  // Valid states list
  final List<String> validStates = [
    'Alabama',
    'Alaska',
    'Arizona',
    'Arkansas',
    'California',
    'Colorado',
    'Connecticut',
    'Delaware',
    'Florida',
    'Georgia',
    'Hawaii',
    'Idaho',
    'Illinois',
    'Indiana',
    'Iowa',
    'Kansas',
    'Kentucky',
    'Louisiana',
    'Maine',
    'Maryland',
    'Massachusetts',
    'Michigan',
    'Minnesota',
    'Mississippi',
    'Missouri',
    'Montana',
    'Nebraska',
    'Nevada',
    'New Hampshire',
    'New Jersey',
    'New Mexico',
    'New York',
    'North Carolina',
    'North Dakota',
    'Ohio',
    'Oklahoma',
    'Oregon',
    'Pennsylvania',
    'Rhode Island',
    'South Carolina',
    'South Dakota',
    'Tennessee',
    'Texas',
    'Utah',
    'Vermont',
    'Virginia',
    'Washington',
    'West Virginia',
    'Wisconsin',
    'Wyoming',
  ];

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _initializeFocusNodes();
    _prefillData();
  }

  void _initializeControllers() {
    _addressNameController = TextEditingController();
    _fullAddressController = TextEditingController();
    _street1Controller = TextEditingController();
    _street2Controller = TextEditingController();
    _cityController = TextEditingController();
    _zipCodeController = TextEditingController();
    _apartmentController = TextEditingController();
    _entryInstructionsController = TextEditingController();
  }

  void _initializeFocusNodes() {
    _addressNameFocus = FocusNode();
    _fullAddressFocus = FocusNode();
    _street1Focus = FocusNode();
    _street2Focus = FocusNode();
    _cityFocus = FocusNode();
    _zipCodeFocus = FocusNode();
    _apartmentFocus = FocusNode();
    _entryInstructionsFocus = FocusNode();
  }

  void _prefillData() {
    if (widget.initialData != null) {
      final data = widget.initialData!;
      _addressNameController.text = data.addressName ?? '';
      _fullAddressController.text = data.fullAddress ?? '';
      _street1Controller.text = data.street1 ?? '';
      _street2Controller.text = data.street2 ?? '';
      _cityController.text = data.city ?? '';
      _zipCodeController.text = data.zipCode ?? '';
      _apartmentController.text = data.apartmentNumber ?? '';
      _entryInstructionsController.text = data.entryInstructions ?? '';
      selectedState = data.state;
      _radius = data.radius ?? 5.0;
    }
  }

  @override
  void dispose() {
    _addressNameController.dispose();
    _fullAddressController.dispose();
    _street1Controller.dispose();
    _street2Controller.dispose();
    _cityController.dispose();
    _zipCodeController.dispose();
    _apartmentController.dispose();
    _entryInstructionsController.dispose();

    _addressNameFocus.dispose();
    _fullAddressFocus.dispose();
    _street1Focus.dispose();
    _street2Focus.dispose();
    _cityFocus.dispose();
    _zipCodeFocus.dispose();
    _apartmentFocus.dispose();
    _entryInstructionsFocus.dispose();

    super.dispose();
  }

  void updateFormData(AddressFormData data) {
    setState(() {
      if (data.fullAddress != null)
        _fullAddressController.text = data.fullAddress!;
      if (data.street1 != null) _street1Controller.text = data.street1!;
      if (data.street2 != null) _street2Controller.text = data.street2!;
      if (data.city != null) _cityController.text = data.city!;
      if (data.state != null) selectedState = data.state;
      if (data.zipCode != null) _zipCodeController.text = data.zipCode!;
    });
    _clearValidationErrors();
  }

  void _clearValidationErrors() {
    setState(() {
      _errors.clear();
    });
  }

  void _validateField(String fieldName, String value) {
    setState(() {
      switch (fieldName) {
        case 'addressName':
          _errors[fieldName] = Validators.validateLocationEnhanced(value);
          break;
        case 'street1':
          _errors[fieldName] = Validators.validateStreetAddress(value);
          break;
        case 'city':
          _errors[fieldName] = Validators.validateCity(value);
          break;
        case 'state':
          _errors[fieldName] = Validators.validateState(value);
          break;
        case 'zipCode':
          _errors[fieldName] = Validators.validateZipCodeEnhanced(value);
          break;
        case 'apartmentNumber':
          _errors[fieldName] = Validators.validateApartmentNumber(value);
          break;
        case 'entryInstructions':
          _errors[fieldName] = Validators.validateEntryInstructions(value);
          break;
      }
    });
  }

  bool _validateAllFields() {
    bool isValid = true;
    _errors.clear();

    for (String field in widget.config.requiredFields) {
      switch (field) {
        case 'addressName':
          _validateField(field, _addressNameController.text);
          break;
        case 'street1':
          _validateField(field, _street1Controller.text);
          break;
        case 'city':
          _validateField(field, _cityController.text);
          break;
        case 'state':
          _validateField(field, selectedState ?? '');
          break;
        case 'zipCode':
          _validateField(field, _zipCodeController.text);
          break;
        case 'apartmentNumber':
          _validateField(field, _apartmentController.text);
          break;
        case 'entryInstructions':
          _validateField(field, _entryInstructionsController.text);
          break;
      }

      if (_errors[field] != null) {
        isValid = false;
      }
    }

    setState(() {});
    return isValid;
  }

  void _handleSubmit() {
    if (_validateAllFields()) {
      final formData = AddressFormData(
        addressName: _addressNameController.text,
        fullAddress: _fullAddressController.text,
        street1: _street1Controller.text,
        street2: _street2Controller.text,
        city: _cityController.text,
        state: selectedState,
        zipCode: _zipCodeController.text,
        apartmentNumber: _apartmentController.text,
        entryInstructions: _entryInstructionsController.text,
        radius: widget.config.showRadiusSlider ? _radius : null,
      );

      widget.onFormSubmit(formData);
    }
  }

  Widget _buildFieldLabel(String label, bool isRequired) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: label,
            style: TextStyle(
              fontSize: 14,
              fontFamily: 'Outfit-SemiBold',
              color: AppColors.darkGreen,
            ),
          ),
          if (isRequired)
            TextSpan(
              text: ' *',
              style: TextStyle(
                fontSize: 14,
                fontFamily: 'Outfit-SemiBold',
                color: AppColors.coral,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Form(
      key: _formKey,
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: screenWidth * 0.06),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Address Name Field
            _buildFieldLabel(
              widget.config.addressNameLabel,
              widget.config.requiredFields.contains('addressName'),
            ),
            SizedBox(height: 8),
            CustomTextInput(
              controller: _addressNameController,
              focusNode: _addressNameFocus,
              placeholder: widget.config.addressNamePlaceholder,
              maxLines: 1,
              keyboardType: TextInputType.text,
              hasError: _errors['addressName'] != null,
              errorText: _errors['addressName'],
              onChanged: (value) => _validateField('addressName', value),
            ),
            SizedBox(height: screenHeight * 0.02),

            // State Field
            _buildFieldLabel(
              'State',
              widget.config.requiredFields.contains('state'),
            ),
            SizedBox(height: 8),
            CustomSearchableDropdown(
              hintText: 'Select State',
              items: validStates,
              initialValue: selectedState,
              hasError: _errors['state'] != null,
              errorText: _errors['state'],
              onChanged: (value) {
                setState(() {
                  selectedState = value;
                });
                _validateField('state', value!);
              },
            ),
            SizedBox(height: screenHeight * 0.02),

            // City Field
            _buildFieldLabel(
              'City',
              widget.config.requiredFields.contains('city'),
            ),
            SizedBox(height: 8),
            CustomTextInput(
              controller: _cityController,
              focusNode: _cityFocus,
              placeholder: 'Enter City',
              maxLines: 1,
              keyboardType: TextInputType.text,
              hasError: _errors['city'] != null,
              errorText: _errors['city'],
              onChanged: (value) => _validateField('city', value),
            ),
            SizedBox(height: screenHeight * 0.02),

            // Zip Code Field
            _buildFieldLabel(
              'Zip Code',
              widget.config.requiredFields.contains('zipCode'),
            ),
            SizedBox(height: 8),
            CustomTextInput(
              controller: _zipCodeController,
              focusNode: _zipCodeFocus,
              placeholder: 'Enter Zip Code',
              maxLines: 1,
              keyboardType: TextInputType.number,
              inputFormatters: [LengthLimitingTextInputFormatter(5)],
              hasError: _errors['zipCode'] != null,
              errorText: _errors['zipCode'],
              onChanged: (value) => _validateField('zipCode', value),
            ),
            SizedBox(height: screenHeight * 0.02),

            // Street Address 1 Field
            _buildFieldLabel(
              'Street Address 1',
              widget.config.requiredFields.contains('street1'),
            ),
            SizedBox(height: 8),
            CustomTextInput(
              controller: _street1Controller,
              focusNode: _street1Focus,
              placeholder: 'Enter Street Address',
              maxLines: 1,
              keyboardType: TextInputType.text,
              hasError: _errors['street1'] != null,
              errorText: _errors['street1'],
              onChanged: (value) => _validateField('street1', value),
            ),
            SizedBox(height: screenHeight * 0.02),

            // Street Address 2 Field
            _buildFieldLabel('Street Address 2', false),
            SizedBox(height: 8),
            CustomTextInput(
              controller: _street2Controller,
              focusNode: _street2Focus,
              placeholder: 'Enter Additional Address Info (Optional)',
              maxLines: 1,
              keyboardType: TextInputType.text,
            ),

            // Apartment Number Field (conditional)
            if (widget.config.showApartmentField) ...[
              SizedBox(height: screenHeight * 0.02),
              _buildFieldLabel(
                'Apartment Number',
                widget.config.requiredFields.contains('apartmentNumber'),
              ),
              SizedBox(height: 8),
              CustomTextInput(
                controller: _apartmentController,
                focusNode: _apartmentFocus,
                placeholder: 'Enter Apartment Number',
                maxLines: 1,
                keyboardType: TextInputType.text,
                hasError: _errors['apartmentNumber'] != null,
                errorText: _errors['apartmentNumber'],
                onChanged: (value) => _validateField('apartmentNumber', value),
              ),
            ],

            // Entry Instructions Field (conditional)
            if (widget.config.showEntryInstructions) ...[
              SizedBox(height: screenHeight * 0.02),
              _buildFieldLabel(
                'Entry Instructions',
                widget.config.requiredFields.contains('entryInstructions'),
              ),
              SizedBox(height: 8),
              CustomTextInput(
                controller: _entryInstructionsController,
                focusNode: _entryInstructionsFocus,
                maxLines: 3,
                keyboardType: TextInputType.multiline,
                placeholder:
                    'Let your sitter know how to get into your home/office...',
                hasError: _errors['entryInstructions'] != null,
                errorText: _errors['entryInstructions'],
                onChanged:
                    (value) => _validateField('entryInstructions', value),
              ),
            ],

            // Radius Slider (conditional)
            if (widget.config.showRadiusSlider) ...[
              SizedBox(height: screenHeight * 0.02),
              RadiusSliderWidget(
                radius: _radius,
                onRadiusChanged: (value) {
                  setState(() {
                    _radius = value;
                  });
                },
              ),
            ],

            // Full Address Search (conditional)
            if (widget.config.showFullAddressSearch) ...[
              SizedBox(height: screenHeight * 0.02),
              _buildFieldLabel('Search Address', false),
              SizedBox(height: 8),
              CustomTextInput(
                controller: _fullAddressController,
                focusNode: _fullAddressFocus,
                placeholder: 'Search address',
                maxLines: 1,
                keyboardType: TextInputType.text,
              ),
            ],

            SizedBox(height: screenHeight * 0.03),

            // Submit Button
            CustomButton(
              text: widget.submitButtonText,
              onPressed: widget.isLoading ? null : _handleSubmit,
              isLoading: widget.isLoading,
            ),

            SizedBox(height: screenHeight * 0.03),
          ],
        ),
      ),
    );
  }
}
