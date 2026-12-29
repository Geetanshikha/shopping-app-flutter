import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:flutter_application_1/features/products/presentation/widgets/category_filter.dart';

void main() {
  const categories = ['All', 'Home', 'Fashion'];

  Future<void> pumpFilter(
    WidgetTester tester, {
    List<String> items = categories,
    String selected = 'All',
    ValueChanged<String>? onSelected,
    String? storageKey,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CategoryFilter(
            categories: items,
            selectedCategory: selected,
            onCategorySelected: onSelected ?? (_) {},
            storageKey: storageKey,
          ),
        ),
      ),
    );
  }

  ChoiceChip chip(WidgetTester tester, String label) =>
      tester.widget<ChoiceChip>(find.widgetWithText(ChoiceChip, label));

  testWidgets('shows a chip for every category', (tester) async {
    await pumpFilter(tester);

    expect(find.byType(ChoiceChip), findsNWidgets(3));
    for (final category in categories) {
      expect(find.text(category), findsOneWidget);
    }
  });

  testWidgets('highlights only the selected category', (tester) async {
    await pumpFilter(tester, selected: 'Home');

    expect(chip(tester, 'Home').selected, isTrue);
    expect(chip(tester, 'Home').labelStyle?.color, Colors.white);
    expect(chip(tester, 'All').selected, isFalse);
    expect(chip(tester, 'All').labelStyle?.color, Colors.grey);
  });

  testWidgets('reports the tapped category', (tester) async {
    String? tapped;
    await pumpFilter(tester, onSelected: (value) => tapped = value);

    await tester.tap(find.text('Fashion'));
    await tester.pump();

    expect(tapped, 'Fashion');
  });

  testWidgets('uses the storage key when given', (tester) async {
    await pumpFilter(tester, storageKey: 'home-filter');

    expect(
      find.byKey(const PageStorageKey<String>('home-filter')),
      findsOneWidget,
    );
  });

  testWidgets('shows only the All chip for an empty list', (tester) async {
    await pumpFilter(tester, items: []);

    expect(find.byType(ChoiceChip), findsOneWidget);

    expect(
      find.widgetWithText(ChoiceChip, 'All'),
      findsOneWidget,
    );
  });
}
