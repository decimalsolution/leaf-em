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
  final bool isRatingFilter;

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
    this.isRatingFilter = false,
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

  @override
  void didUpdateWidget(covariant CustomSearchableDropdown oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialValue != oldWidget.initialValue) {
      setState(() {
        _selectedValue = widget.initialValue;
      });
    }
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

  int _getStarCountFromText(String text) {
    if (text.contains('5')) return 5;
    if (text.contains('4')) return 4;
    if (text.contains('3')) return 3;
    if (text.contains('2')) return 2;
    if (text.contains('1')) return 1;
    return 0;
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
        if (_isExpanded) _toggleDropdown();
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _toggleDropdown,
            child: Container(
              height: size.height * 0.05,
              width: size.width * 0.88,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size.width * 0.035),
                border: Border.all(
                  color:
                      widget.hasError ? AppColors.coral : AppColors.darkGreen,
                  width: size.width * 0.003,
                ),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.01,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(overflow: TextOverflow.ellipsis),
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
                              fontSize: 14,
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
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: AppColors.darkGreen,
                    size: size.width * 0.06,
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 400),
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
                                        final item = _filteredItems[index];
                                        final stars = _getStarCountFromText(
                                          item,
                                        );

                                        return ListTile(
                                          title:
                                              widget.isRatingFilter
                                                  ? Row(
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          item,
                                                          style: const TextStyle(
                                                            fontSize: 18,
                                                            color: Colors.black,
                                                            fontFamily:
                                                                'Outfit-Thin',
                                                            fontWeight:
                                                                FontWeight.w900,
                                                          ),
                                                          overflow:
                                                              TextOverflow
                                                                  .ellipsis,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Row(
                                                        mainAxisSize:
                                                            MainAxisSize.min,
                                                        children: List.generate(
                                                          stars,
                                                          (i) => const Icon(
                                                            Icons.star,
                                                            color: Colors.amber,
                                                            size: 18,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                  : Text(
                                                    item,
                                                    style: const TextStyle(
                                                      fontSize: 18,
                                                      color: Colors.black,
                                                      fontFamily: 'Outfit-Thin',
                                                      fontWeight:
                                                          FontWeight.w900,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                          dense: true,
                                          onTap: () => _selectItem(item),
                                          selected: _selectedValue == item,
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
