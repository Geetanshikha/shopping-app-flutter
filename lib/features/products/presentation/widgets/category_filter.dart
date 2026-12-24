import 'package:material_ui/material_ui.dart';

class CategoryFilter extends StatelessWidget {
  const CategoryFilter({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
    this.storageKey,
  });

  static const _all = 'All';

  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;
  final String? storageKey;

  @override
  Widget build(BuildContext context) {
    // "All" is shown separately, so remove it from the scrolling list
    final others = categories.where((c) => c != _all).toList();

    return SizedBox(
      height: 40,
      child: Row(
        children: [
          _buildChip(_all), // fixed
          const SizedBox(width: 8),
          Expanded(
            child: ListView.separated(
              key: storageKey == null
                  ? null
                  : PageStorageKey<String>(storageKey!),
              scrollDirection: Axis.horizontal,
              itemCount: others.length,
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) => _buildChip(others[index]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChip(String category) {
    final selected = category == selectedCategory;

    return ChoiceChip(
      label: Text(category),
      selected: selected,
      onSelected: (_) => onCategorySelected(category),
      selectedColor: const Color(0xFF8065E8),
      backgroundColor: const Color(0xFF252525),
      labelStyle: TextStyle(
        color: selected ? Colors.white : Colors.grey,
        fontWeight: selected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }
}