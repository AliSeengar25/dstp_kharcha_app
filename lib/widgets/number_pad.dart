import 'package:flutter/material.dart';

import '../core/app_colors.dart';

class NumberPad extends StatelessWidget {
  final ValueChanged<String> onKey;

  const NumberPad({super.key, required this.onKey});

  static const List<List<String>> rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['.', '0', 'back'],
  ];

  Widget buildKey(String value) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(5),
        child: Material(
          color: AppColors.white,
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(color: AppColors.border),
          ),
          child: InkWell(
            onTap: () => onKey(value),
            child: SizedBox(
              height: 50,
              child: Center(
                child: value == 'back'
                    ? const Icon(
                        Icons.backspace_outlined,
                        size: 22,
                        color: AppColors.dark,
                      )
                    : Text(
                        value,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.dark,
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final row in rows)
          Row(children: [for (final value in row) buildKey(value)]),
      ],
    );
  }
}
