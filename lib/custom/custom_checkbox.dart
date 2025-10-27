import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class CustomCheckbox extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String label;

  const CustomCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = "",
  });

  @override
  State<CustomCheckbox> createState() => _CustomCheckboxState();
}

class _CustomCheckboxState extends State<CustomCheckbox> {
  late bool _isChecked;

  @override
  void initState() {
    super.initState();
    _isChecked = widget.value;
  }

  void _toggleCheckbox() {
    setState(() {
      _isChecked = !_isChecked;
    });
    widget.onChanged(_isChecked);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _toggleCheckbox,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 64.sp,
            height: 64.sp,
            decoration: BoxDecoration(
              color: _isChecked ? Colors.blue : Colors.transparent,
              border: Border.all(color: Colors.blue, width: 2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: _isChecked
                ? Icon(Icons.check, color: Colors.white, size: 56.sp)
                : null,
          ),
          if (widget.label.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(widget.label, style: TextStyle(fontSize: 40.sp)),
          ],
        ],
      ),
    );
  }
}
