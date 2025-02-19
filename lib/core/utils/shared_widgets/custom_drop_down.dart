import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';

class CustomDropdown extends StatefulWidget {
  final List<String> items;
  final String? initialValue;
  final ValueChanged<String?> onChanged;
  final String hint;

  const CustomDropdown({
    super.key,
    required this.items,
    this.initialValue,
    required this.onChanged,
    required this.hint,
  });

  @override
  _CustomDropdownState createState() => _CustomDropdownState();
}

class _CustomDropdownState extends State<CustomDropdown> {
  String? selectedValue;

  @override
  void initState() {
    super.initState();
    selectedValue = widget.initialValue;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border.all(width: 0.5, color: Colors.black54),
        borderRadius: BorderRadius.circular(5),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton2<String>(
          isExpanded: true,
          style: const TextStyle(fontSize: 13.5, color: Colors.black),
          hint: Text(
            widget.hint,
            style: TextStyle(
                fontSize: 13.5,
                color: Colors.black54,
                fontFamily: "alex",
                fontWeight: FontWeight.w500),
          ),
          items: widget.items.map((String item) {
            return DropdownMenuItem<String>(
              value: item,
              child: Text(
                item,
                style: TextStyle(
                    fontSize: 13.5,
                    color: Colors.black54,
                    fontFamily: "alex",
                    fontWeight: FontWeight.w500),
              ),
            );
          }).toList(),
          value: selectedValue,
          onChanged: (String? value) {
            setState(() {
              selectedValue = value;
            });
            widget.onChanged(value);
          },
          buttonStyleData: const ButtonStyleData(
            padding: EdgeInsets.symmetric(horizontal: 5),
            height: 46,
            width: 140,
          ),
          menuItemStyleData: const MenuItemStyleData(
            height: 40,
          ),
        ),
      ),
    );
  }
}
