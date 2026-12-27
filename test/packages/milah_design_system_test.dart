import 'package:flutter_test/flutter_test.dart';
import 'package:milah_design_system/milah_design_system.dart';
void main(){test('design tokens expose consistent spacing scale',(){expect(AppSpacing.xs,8);expect(AppSpacing.md,16);expect(AppRadii.md,16);});test('light theme uses Material 3 and Milah primary color',(){final theme=AppTheme.light;expect(theme.useMaterial3,isTrue);expect(theme.colorScheme.primary,AppColors.primary);});}
