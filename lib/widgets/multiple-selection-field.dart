import 'package:flutter/material.dart';
import 'package:leaf_em/app-colors.dart';

class MultipleSelectionField extends StatefulWidget {
  final String hintText;
  final List<String> items;
  final List<String> selectedItems;
  final Function(List<String>)? onChanged;

  const MultipleSelectionField({
    Key? key,
    required this.hintText,
    required this.items,
    required this.selectedItems,
    this.onChanged,
  }) : super(key: key);

  @override
  State<MultipleSelectionField> createState() => _MultipleSelectionFieldState();
}

class _MultipleSelectionFieldState extends State<MultipleSelectionField>
    with SingleTickerProviderStateMixin {
  List<String> _selectedItems = [];
  bool _isDropdownOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedItems = List.from(widget.selectedItems);
  }

  void _toggleDropdown() {
    setState(() {
      _isDropdownOpen = !_isDropdownOpen;
    });
  }

  void _toggleItem(String item) {
    setState(() {
      if (_selectedItems.contains(item)) {
        _selectedItems.remove(item);
      } else {
        _selectedItems.add(item);
      }

      if (widget.onChanged != null) {
        widget.onChanged!(_selectedItems);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: AppColors.darkGreen,
              width: size.width * 0.003,
            ),
            borderRadius: BorderRadius.circular(size.width * 0.035),
            color: Colors.white,
          ),
          child: InkWell(
            onTap: _toggleDropdown,
            child: Container(
              padding: EdgeInsets.symmetric(
                vertical: size.height * 0.02,
                horizontal: size.width * 0.04,
              ),
              child: Row(
                children: [
                  Expanded(
                    child:
                        _selectedItems.isEmpty
                            ? Text(
                              widget.hintText,
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.gray,
                                fontWeight: FontWeight.w900,
                                fontFamily: 'Outfit-Thin',
                              ),
                            )
                            : SizedBox(
                              height: size.height * 0.035,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _selectedItems.length,
                                separatorBuilder:
                                    (context, index) =>
                                        SizedBox(width: size.width * 0.015),
                                itemBuilder: (context, index) {
                                  final item = _selectedItems[index];
                                  return Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: size.width * 0.02,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.primaryButton,
                                      borderRadius: BorderRadius.circular(
                                        size.width * 0.06,
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Container(
                                          width: size.width * 0.03,
                                          height: size.height * 0.01,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        SizedBox(width: size.width * 0.01),
                                        Text(
                                          item,
                                          style: TextStyle(
                                            fontSize: 18,
                                            color: Colors.white,
                                            fontFamily: 'Outfit-Medium',
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ),
                  ),
                  Icon(
                    _isDropdownOpen
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.black,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_isDropdownOpen)
          Container(
            margin: EdgeInsets.only(top: size.height * 0),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(size.width * 0.035),
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              itemCount: widget.items.length,
              itemBuilder: (context, index) {
                final item = widget.items[index];
                final isSelected = _selectedItems.contains(item);

                return ListTile(
                  dense: true,
                  title: Text(item),
                  titleTextStyle: TextStyle(
                    color: isSelected ? Color(0xFFEF6A59) : Colors.black87,
                    fontSize: 18,
                    fontFamily: 'Outfit-Medium',
                    // fontWeight: FontWeight.w900,
                  ),
                  leading: Container(
                    width: size.width * 0.05,
                    height: size.height * 0.05,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color:
                            isSelected ? AppColors.primaryButton : Colors.grey,
                        width: size.width * 0.006,
                      ),
                      color:
                          isSelected ? AppColors.primaryButton : Colors.white,
                    ),
                    child:
                        isSelected
                            ? Center(
                              child: Container(
                                width: size.width * 0.02,
                                height: size.height * 0.01,
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            )
                            : null,
                  ),
                  onTap: () => _toggleItem(item),
                );
              },
            ),
          ),
      ],
    );
  }
}
