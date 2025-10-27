import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:pneumonia_project/custom/custom_text.dart';
import 'package:pneumonia_project/custom/custom_textfield.dart';

class DateFormField extends StatefulWidget {
  final String label;
  final TextEditingController controller;

  const DateFormField({
    super.key,
    required this.label,
    required this.controller,
  });

  @override
  State<DateFormField> createState() => _DateFormFieldState();
}

class _DateFormFieldState extends State<DateFormField> {
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        widget.controller.text = "${picked.day}-${picked.month}-${picked.year}";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CustomText(text: widget.label),
        GestureDetector(
          onTap: () => _selectDate(context),
          child: AbsorbPointer(
            child: customTextEditing(
              controller: widget.controller,
              context: context,
              hint: 'Pilih Tanggal',
            ),
          ),
        ),
      ],
    );
  }
}
