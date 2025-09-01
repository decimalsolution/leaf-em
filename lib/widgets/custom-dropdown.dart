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
  final TextEditingController _searchController = TextEditingController();
  final LayerLink _layerLink = LayerLink();
  OverlayEntry? _overlayEntry;
  bool _isExpanded = false;
  final ScrollController _scrollController = ScrollController();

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

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    _removeOverlay();
    super.dispose();
  }

  List<String> get _filteredItems {
    if (!widget.enableSearch || _searchController.text.isEmpty) {
      return widget.items.isNotEmpty ? widget.items : ['No results found'];
    }
    final searchText = _searchController.text.toLowerCase();
    final filtered =
        widget.items
            .where((item) => item.toLowerCase().contains(searchText))
            .toList();
    return filtered.isEmpty ? ['No results found'] : filtered;
  }

  void _toggleDropdown() {
    if (_isExpanded) {
      _removeOverlay();
    } else {
      _showOverlay();
    }
    setState(() {
      _isExpanded = !_isExpanded;
      if (!_isExpanded) {
        _searchController.clear();
      }
    });
  }

  void _closeDropdown() {
    _removeOverlay();
    setState(() {
      _isExpanded = false;
      _searchController.clear();
    });
    FocusScope.of(context).unfocus();
  }

  void _selectItem(String value) {
    if (value == 'No results found') return;
    setState(() {
      _selectedValue = value;
    });
    widget.onChanged?.call(value);
    _closeDropdown();
  }

  void _showOverlay() {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final size = renderBox.size;
    final screenSize = MediaQuery.of(context).size;

    _overlayEntry = OverlayEntry(
      builder:
          (context) => Positioned(
            width: size.width,
            child: CompositedTransformFollower(
              link: _layerLink,
              showWhenUnlinked: false,
              offset: Offset(0.0, size.height + 5),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      screenSize.width * 0.03,
                    ),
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
                    children: [
                      if (widget.enableSearch)
                        Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: screenSize.width * 0.03,
                            vertical: screenSize.height * 0.01,
                          ),
                          child: Container(
                            height: screenSize.height * 0.03,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              borderRadius: BorderRadius.circular(
                                screenSize.width * 0.035,
                              ),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: screenSize.width * 0.01,
                            ),
                            alignment: Alignment.centerLeft,
                            child: TextFormField(
                              controller: _searchController,
                              onChanged: (_) => setState(() {}),
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                                fontFamily: 'Outfit-Medium',
                                fontWeight: FontWeight.w500,
                              ),
                              decoration: InputDecoration(
                                hintText: 'Search',
                                hintStyle: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 16,
                                  fontFamily: 'Outfit-Regular',
                                ),
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                isDense: true,
                              ),
                            ),
                          ),
                        ),
                      if (widget.enableSearch)
                        Divider(height: screenSize.height * 0.01),
                      ValueListenableBuilder<TextEditingValue>(
                        valueListenable: _searchController,
                        builder: (context, value, child) {
                          return ConstrainedBox(
                            constraints: BoxConstraints(
                              maxHeight: screenSize.height * 0.15,
                            ),
                            child: Scrollbar(
                              thumbVisibility: true,
                              controller: _scrollController,
                              child: ListView.builder(
                                padding: EdgeInsets.zero,
                                shrinkWrap: true,
                                controller: _scrollController,
                                itemCount: _filteredItems.length,
                                itemBuilder: (context, index) {
                                  final item = _filteredItems[index];
                                  if (item == 'No results found') {
                                    return ListTile(
                                      title: Text(
                                        'No results found',
                                        style: TextStyle(
                                          fontSize: 18,
                                          color: Colors.grey,
                                          fontFamily: 'Outfit-Thin',
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      dense: true,
                                      enabled: false,
                                      visualDensity: VisualDensity.compact,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: screenSize.width * 0.04,
                                      ),
                                    );
                                  }
                                  final stars = _getStarCountFromText(item);
                                  final bool isSelected =
                                      _selectedValue == item;
                                  return ListTile(
                                    leading:
                                        isSelected
                                            ? Icon(
                                              Icons.check_circle,
                                              color: AppColors.darkGreen,
                                              size: 18,
                                            )
                                            : null,
                                    minLeadingWidth: 0,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: screenSize.width * 0.04,
                                    ),
                                    title:
                                        widget.isRatingFilter
                                            ? Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item,
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      color:
                                                          isSelected
                                                              ? AppColors
                                                                  .darkGreen
                                                              : Colors.black,
                                                      fontFamily:
                                                          isSelected
                                                              ? 'Outfit-Medium'
                                                              : 'Outfit-Thin',
                                                      fontWeight:
                                                          isSelected
                                                              ? FontWeight.w700
                                                              : FontWeight.w900,
                                                    ),
                                                    overflow:
                                                        TextOverflow.ellipsis,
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
                                              style: TextStyle(
                                                fontSize: 18,
                                                color:
                                                    isSelected
                                                        ? AppColors.darkGreen
                                                        : Colors.black,
                                                fontFamily:
                                                    isSelected
                                                        ? 'Outfit-Medium'
                                                        : 'Outfit-Thin',
                                                fontWeight:
                                                    isSelected
                                                        ? FontWeight.w700
                                                        : FontWeight.w900,
                                              ),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                    dense: true,
                                    onTap: () => _selectItem(item),
                                    selected: isSelected,
                                    selectedTileColor: AppColors.darkGreen
                                        .withOpacity(0.08),
                                    visualDensity: VisualDensity.compact,
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
    );

    Overlay.of(context).insert(_overlayEntry!);
  }

  void _removeOverlay() {
    if (_overlayEntry?.mounted ?? false) {
      _overlayEntry?.remove();
      _overlayEntry = null;
    }
  }

  int _getStarCountFromText(String text) {
    if (!widget.isRatingFilter) return 0;

    final match = RegExp(r'\b([1-5])\b').firstMatch(text);
    if (match != null) {
      final number = int.tryParse(match.group(1)!);
      if (number != null && number >= 1 && number <= 5) {
        return number;
      }
    }
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.of(context).size;
    final effectiveErrorText =
        widget.errorText ??
        (widget.validator != null ? widget.validator!(_selectedValue) : null);

    return CompositedTransformTarget(
      link: _layerLink,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: _toggleDropdown,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeInOut,
              height: size.height * 0.06,
              width: size.width * 0.88,
              padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.03,
                vertical: size.height * 0.01,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(size.width * 0.035),
                border: Border.all(
                  color:
                      widget.hasError
                          ? AppColors.coral
                          : _isExpanded
                          ? AppColors.darkGreen
                          : AppColors.darkGreen,
                  width: _isExpanded ? size.width * 0.004 : size.width * 0.003,
                ),
                boxShadow:
                    _isExpanded
                        ? [
                          BoxShadow(
                            color: AppColors.darkGreen.withOpacity(0.1),
                            blurRadius: 6,
                            offset: const Offset(0, 2),
                          ),
                        ]
                        : [],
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
                                      ? Colors.grey[500]
                                      : Colors.black,
                              fontSize: 16,
                              fontFamily:
                                  _selectedValue == null
                                      ? 'Outfit-Regular'
                                      : 'Outfit-Medium',
                              fontWeight:
                                  _selectedValue == null
                                      ? FontWeight.w400
                                      : FontWeight.w500,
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
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 150),
                    curve: Curves.easeInOut,
                    child: Icon(
                      Icons.keyboard_arrow_down,
                      color: AppColors.darkGreen,
                      size: size.width * 0.06,
                    ),
                  ),
                ],
              ),
            ),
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
