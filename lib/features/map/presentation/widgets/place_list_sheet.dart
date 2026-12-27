import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../models/map_place.dart';

class PlaceListSheet extends StatelessWidget {
  const PlaceListSheet({
    required this.places,
    required this.onPlaceSelected,
    super.key,
  });

  final List<MapPlace> places;
  final ValueChanged<MapPlace> onPlaceSelected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.xs,
          AppSpacing.lg,
          AppSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Explore places', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${places.length} places around Jakarta',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.sm),
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: places.length,
                separatorBuilder: (_, __) => const Divider(
                  height: 1,
                  color: AppColors.outline,
                ),
                itemBuilder: (context, index) {
                  final place = places[index];
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.surfaceMuted,
                      child: Icon(Icons.place_outlined, color: AppColors.primary),
                    ),
                    title: Text(place.name),
                    subtitle: Text(place.description),
                    onTap: () => onPlaceSelected(place),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}