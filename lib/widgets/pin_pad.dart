import 'package:flutter/material.dart';

class PinDots extends StatelessWidget {
  final int length;
  final int filled;
  final Color color;

  const PinDots({super.key, required this.length, required this.filled, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final active = i < filled;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 8),
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? color : color.withValues(alpha: 0.15),
          ),
        );
      }),
    );
  }
}

class PinPad extends StatelessWidget {
  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  const PinPad({super.key, required this.onDigit, required this.onBackspace});

  @override
  Widget build(BuildContext context) {
    const keys = ['1', '2', '3', '4', '5', '6', '7', '8', '9', '', '0', '⌫'];
    return GridView.count(
      crossAxisCount: 3,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      childAspectRatio: 1.6,
      children: keys.map((key) {
        if (key.isEmpty) return const SizedBox.shrink();
        return InkWell(
          borderRadius: BorderRadius.circular(50),
          onTap: () => key == '⌫' ? onBackspace() : onDigit(key),
          child: Center(
            child: key == '⌫'
                ? const Icon(Icons.backspace_outlined)
                : Text(key, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w600)),
          ),
        );
      }).toList(),
    );
  }
}
