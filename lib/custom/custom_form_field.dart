import 'package:flutter/cupertino.dart';
import 'custom_text.dart';
import 'custom_textfield.dart';

Widget customFormfield(
  String label,
  String value,
  BuildContext context, {
  bool enableField = false,
  bool isNumber = false,
  TextEditingController? controller,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      CustomText(text: label),
      customTextEditing(
        enable: enableField,
        hint: value,
        context: context,
        controller: controller,
        keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      ),
    ],
  );
}
