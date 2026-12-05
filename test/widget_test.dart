import 'package:flutter_application_1/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('app displays the product catalogue', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MyApp()),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Kart'), findsOneWidget);
    expect(find.text('Featured Products'), findsOneWidget);
    expect(find.text('Find your favourite products'), findsOneWidget);
  });
}
