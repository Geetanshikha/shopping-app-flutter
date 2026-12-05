import 'package:flutter_application_1/features/products/presentation/screen/home_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('home screen filters products by search query', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: HomeScreen()),
      ),
    );

    expect(find.text('Linen Overshirt999'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'wireless headphones');
    await tester.pump();

    expect(find.text('Wireless Headphones'), findsOneWidget);
    expect(find.text('Linen Overshirt999'), findsNothing);
  });
}
