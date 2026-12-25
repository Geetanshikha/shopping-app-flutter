import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_application_1/features/products/presentation/widgets/end_of_list_listener.dart';

void main() {
  Widget buildTestWidget({
    required int itemCount,
    VoidCallback? onEndReached,
    Widget? child,
  }) {
    return MaterialApp(
      home: Scaffold(
        body: EndOfListListener(
          itemCount: itemCount,
          onEndReached: onEndReached,
          child: child ??
              ListView.builder(
                itemCount: itemCount,
                itemBuilder: (context, index) {
                  return SizedBox(
                    height: 100,
                    child: Text('Item $index'),
                  );
                },
              ),
        ),
      ),
    );
  }

  testWidgets('renders the child widget', (tester) async {
    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 5,
        child: const Text('Test Child'),
      ),
    );

    expect(find.text('Test Child'), findsOneWidget);
  });

  testWidgets('calls onEndReached when entering the tail zone', (tester) async {
    var callCount = 0;

    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 20,
        onEndReached: () => callCount++,
      ),
    );

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -1200),
    );

    await tester.pump();
    await tester.pump();

    expect(callCount, 1);
  });

  testWidgets('calls onEndReached only once for repeated notifications',
      (tester) async {
    var callCount = 0;

    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 20,
        onEndReached: () => callCount++,
      ),
    );

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -1200),
    );

    await tester.pump();
    await tester.pump();

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -50),
    );

    await tester.pump();
    await tester.pump();

    expect(callCount, 1);
  });

  testWidgets('rearms callback when itemCount changes', (tester) async {
    var callCount = 0;

    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildTestWidget(itemCount: 20, onEndReached: () => callCount++),
    );

    // Go to the very end.
    await tester.drag(find.byType(ListView), const Offset(0, -2000));
    await tester.pump();
    await tester.pump();
    expect(callCount, 1);

    // Add one item, so we never leave the tail zone.
    await tester.pumpWidget(
      buildTestWidget(itemCount: 21, onEndReached: () => callCount++),
    );
    await tester.pump();

    await tester.drag(find.byType(ListView), const Offset(0, -50));
    await tester.pump();
    await tester.pump();

    expect(callCount, 2);
  });

   testWidgets('does not call callback for nested scroll notifications',
      (tester) async {
    var callCount = 0;

    tester.view.physicalSize = const Size(400, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 20,
        onEndReached: () => callCount++,
        child: ListView(
          children: [
            SizedBox(
              height: 400,
              child: ListView.builder(
                primary: false,
                itemCount: 20,
                itemBuilder: (context, index) => SizedBox(
                  height: 100,
                  child: Text('Nested Item $index'),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    await tester.drag(find.byType(ListView).last, const Offset(0, -2000));
    await tester.pump();
    await tester.pump();

    expect(callCount, 0);
  });

  testWidgets('does not call callback when list is not scrollable',
      (tester) async {
    var callCount = 0;

    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 2,
        onEndReached: () => callCount++,
      ),
    );

    await tester.drag(
      find.byType(ListView),
      const Offset(0, -500),
    );

    await tester.pump();
    await tester.pump();

    expect(callCount, 0);
  });

  testWidgets('does not call callback for horizontal scrolling',
      (tester) async {
    var callCount = 0;

    await tester.pumpWidget(
      buildTestWidget(
        itemCount: 20,
        onEndReached: () => callCount++,
        child: SizedBox(
          height: 100,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: 20,
            itemBuilder: (context, index) {
              return SizedBox(
                width: 150,
                child: Text('Item $index'),
              );
            },
          ),
        ),
      ),
    );

    await tester.drag(
      find.byType(ListView),
      const Offset(-1200, 0),
    );

    await tester.pump();
    await tester.pump();

    expect(callCount, 0);
  });
}
