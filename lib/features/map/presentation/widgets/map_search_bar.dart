import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';

class MapSearchBar extends StatelessWidget {
  const MapSearchBar({
    required this.onTap,
    required this.onLayersTap,
    super.key,
  });

  final VoidCallback onTap;
  final VoidCallback onLayersTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      elevation: 4,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(AppRadii.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadii.md),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.only(
            left: AppSpacing.md,
            right: AppSpacing.xs,
            top: AppSpacing.xs,
            bottom: AppSpacing.xs,
          ),
          child: Row(
            children: [
              const Icon(Icons.search, color: AppColors.textSecondary),
              const SizedBox(width: AppSpacing.sm),
              const Expanded(
                child: Text(
                  'Search places in Milah',
                  style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                ),
              ),
              IconButton(
                tooltip: 'Map layers',
                onPressed: onLayersTap,
                icon: const Icon(Icons.layers_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }
}