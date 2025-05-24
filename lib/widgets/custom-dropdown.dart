import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class CustomSearchableDropdown extends StatefulWidget {
  final String hintText;
  final List<String> items;
  final Function(String?)? onChanged;
  final String? initialValue;
  final bool enableSearch;
  final String? Function(String?)? validator;
  final bool hasError;
  final String? errorText;

  const CustomSearchableDropdown({
    super.key,
    required this.hintText,
    required this.items,
    this.onChanged,
    this.initialValue,
    required List<String> selectedItems,
    this.enableSearch = true,
    this.validator,
    required this.hasError,
    this.errorText,
  });

  @override
  State<CustomSearchableDropdown> createState() =>
      _CustomSearchableDropdownState();
}

class _CustomSearchableDropdownState extends State<CustomSearchableDropdown> {
  String? _selectedValue;
  bool _isExpanded = false;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedValue = widget.initialValue;
  }

  List<String> get _filteredItems {
    if (!widget.enableSearch || _searchController.text.isEmpty) {
      return widget.items;
    }
    return widget.items
        .where(
          (item) =>
              item.toLowerCase().contains(_searchController.text.toLowerCase()),
        )
        .toList();
  }

  void _toggleDropdown() {
    setState(() {
      _isExpanded = !_isExpanded;
      if (!_isExpanded) {
        _searchController.clear();
      }
    });
  }

  void _selectItem(String value) {
    setState(() {
      _selectedValue = value;
      _isExpanded = false;
      _searchController.clear();
    });
    FocusScope.of(context).unfocus();
    if (widget.onChanged != null) {
      widget.onChanged!(value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;

    final String? effectiveErrorText =
        widget.errorText ??
        (widget.validator != null ? widget.validator!(_selectedValue) : null);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (_isExpanded) {
          _toggleDropdown();
        }
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _toggleDropdown,
            child: Container(
              height: size.height * 0.06,
              width: size.width * 0.88,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size.width * 0.035),
                border: Border.all(
                  color:
                      widget.hasError
                          ? AppColors.coral
                          : const Color(0xFF304D0A),
                  width: size.width * 0.003,
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.015,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text:
                              _selectedValue ??
                              widget.hintText.replaceAll('*', ''),
                          style: TextStyle(
                            color:
                                _selectedValue == null
                                    ? const Color(0xff6C6963)
                                    : Colors.black87,
                            fontSize: 18,
                            fontFamily: 'Outfit-Thin',
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        if (widget.hintText.contains('*') &&
                            _selectedValue == null)
                          TextSpan(
                            text: '*',
                            style: TextStyle(
                              color: AppColors.coral,
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: const Color(0xFF304D0A),
                    size: size.width * 0.06,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            child:
                _isExpanded
                    ? Container(
                      width: size.width * 0.88,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(size.width * 0.03),
                        border: Border.all(color: AppColors.darkGreen),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (widget.enableSearch)
                            Padding(
                              padding: EdgeInsets.symmetric(
                                horizontal: size.width * 0.03,
                                vertical: size.height * 0.01,
                              ),
                              child: Container(
                                height: size.height * 0.03,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(
                                    size.width * 0.035,
                                  ),
                                ),
                                padding: EdgeInsets.symmetric(
                                  horizontal: size.width * 0.01,
                                ),
                                alignment: Alignment.centerLeft,
                                child: TextFormField(
                                  controller: _searchController,
                                  onChanged: (value) => setState(() {}),
                                  style: const TextStyle(
                                    color: Colors.black,
                                    fontSize: 16,
                                    fontFamily: 'Outfit-Thin',
                                    fontWeight: FontWeight.w900,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText: 'Search',
                                    hintStyle: TextStyle(
                                      color: Color(0xff6C6963),
                                      fontSize: 18,
                                      fontFamily: 'Outfit-Thin',
                                    ),
                                    border: InputBorder.none,
                                    contentPadding: EdgeInsets.zero,
                                    isDense: true,
                                  ),
                                ),
                              ),
                            ),
                          if (widget.enableSearch)
                            Divider(height: size.height * 0.01),
                          ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: size.height * 0.15,
                            ),
                            child:
                                _filteredItems.isEmpty
                                    ? const ListTile(
                                      title: Text(
                                        'No results found',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.black,
                                          fontFamily: 'Outfit-Thin',
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      dense: true,
                                    )
                                    : ListView.builder(
                                      padding: EdgeInsets.zero,
                                      shrinkWrap: true,
                                      itemCount: _filteredItems.length,
                                      itemBuilder: (context, index) {
                                        return ListTile(
                                          title: Text(
                                            _filteredItems[index],
                                            style: const TextStyle(
                                              fontSize: 18,
                                              color: Colors.black,
                                              fontFamily: 'Outfit-Thin',
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          dense: true,
                                          onTap:
                                              () => _selectItem(
                                                _filteredItems[index],
                                              ),
                                          selected:
                                              _selectedValue ==
                                              _filteredItems[index],
                                          selectedTileColor: Colors.blue
                                              .withOpacity(0.1),
                                        );
                                      },
                                    ),
                          ),
                        ],
                      ),
                    )
                    : const SizedBox(),
          ),
          if (effectiveErrorText != null)
            Padding(
              padding: EdgeInsets.only(left: size.width * 0.03, top: 4),
              child: Text(
                effectiveErrorText,
                style: TextStyle(
                  color: AppColors.coral,
                  fontSize: 14,
                  fontFamily: 'Outfit-Regular',
                ),
              ),
            ),
        ],
      ),
    );
  }
}
