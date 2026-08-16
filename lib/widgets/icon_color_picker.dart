import 'package:flutter/material.dart';

const List<IconData> categoryIconChoices = [
  Icons.restaurant,
  Icons.local_gas_station,
  Icons.home_outlined,
  Icons.receipt_long_outlined,
  Icons.shopping_bag_outlined,
  Icons.movie_outlined,
  Icons.local_hospital_outlined,
  Icons.flight_takeoff,
  Icons.trending_up,
  Icons.school_outlined,
  Icons.subscriptions_outlined,
  Icons.account_balance_outlined,
  Icons.payments_outlined,
  Icons.category_outlined,
  Icons.pets,
  Icons.fitness_center,
  Icons.sports_esports,
  Icons.child_care,
  Icons.card_giftcard,
  Icons.build_outlined,
];

const List<int> categoryColorChoices = [
  0xFFFF7043,
  0xFF8D6E63,
  0xFF5C6BC0,
  0xFF26A69A,
  0xFFEC407A,
  0xFFAB47BC,
  0xFFEF5350,
  0xFF42A5F5,
  0xFF66BB6A,
  0xFF7E57C2,
  0xFF29B6F6,
  0xFFFFA726,
  0xFF9E9E9E,
  0xFF3D5AFE,
];

class IconColorPicker extends StatelessWidget {
  final int selectedIcon;
  final int selectedColor;
  final ValueChanged<int> onIconSelected;
  final ValueChanged<int> onColorSelected;

  const IconColorPicker({
    super.key,
    required this.selectedIcon,
    required this.selectedColor,
    required this.onIconSelected,
    required this.onColorSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Icon', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categoryIconChoices.map((icon) {
            final selected = icon.codePoint == selectedIcon;
            return InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onIconSelected(icon.codePoint),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: selected ? Color(selectedColor).withValues(alpha: 0.2) : Colors.grey.withValues(alpha: 0.1),
                child: Icon(icon, color: selected ? Color(selectedColor) : Colors.grey),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text('Color', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: categoryColorChoices.map((color) {
            final selected = color == selectedColor;
            return InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () => onColorSelected(color),
              child: CircleAvatar(
                radius: 18,
                backgroundColor: Color(color),
                child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }
}
