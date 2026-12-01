import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:novacart/widgets/quantity_selector.dart';

void main() {
  testWidgets('quantity selector responds to taps', (tester) async {
    var quantity = 1;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => QuantitySelector(
              quantity: quantity,
              onDecrease:
                  quantity > 1 ? () => setState(() => quantity--) : null,
              onIncrease: () => setState(() => quantity++),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.byTooltip('Increase quantity'));
    await tester.pump();
    expect(find.text('2'), findsOneWidget);

    await tester.tap(find.byTooltip('Decrease quantity'));
    await tester.pump();
    expect(find.text('1'), findsOneWidget);
  });
}
