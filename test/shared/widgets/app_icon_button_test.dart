import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milah/shared/widgets/app_icon_button.dart';

void main() {
  testWidgets('invokes the injected callback', (tester) async {
    var tapped = false;
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: AppIconButton(
          tooltip: 'Test action',
          icon: Icons.add,
          onPressed: () => tapped = true,
        ),
      ),
    ));

    await tester.tap(find.byTooltip('Test action'));
    expect(tapped, isTrue);
  });
}