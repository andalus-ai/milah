import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:milah/core/theme/app_colors.dart';
import 'package:milah/core/theme/app_theme.dart';

void main() {
  group('AppTheme', () {
    test('uses Material 3 and the Milah primary color', () {
      final theme = AppTheme.light;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppColors.primary);
    });

    testWidgets('provides themed card and button components', (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(
          body: Column(
            children: [
              const Card(child: Text('Design system card')),
              FilledButton(onPressed: () {}, child: const Text('Action')),
            ],
          ),
        ),
      ));

      expect(find.text('Design system card'), findsOneWidget);
      expect(find.text('Action'), findsOneWidget);
    });
  });
}