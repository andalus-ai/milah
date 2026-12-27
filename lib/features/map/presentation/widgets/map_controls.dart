import 'package:flutter/material.dart';

import '../../../../shared/widgets/app_icon_button.dart';

class MapControls extends StatelessWidget {
  const MapControls({
    required this.onMyLocation,
    required this.onZoomIn,
    required this.onZoomOut,
    super.key,
  });

  final VoidCallback onMyLocation;
  final VoidCallback onZoomIn;
  final VoidCallback onZoomOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIconButton(
          tooltip: 'My location',
          icon: Icons.my_location,
          onPressed: onMyLocation,
        ),
        const SizedBox(height: 12),
        AppIconButton(
          tooltip: 'Zoom in',
          icon: Icons.add,
          onPressed: onZoomIn,
        ),
        const SizedBox(height: 12),
        AppIconButton(
          tooltip: 'Zoom out',
          icon: Icons.remove,
          onPressed: onZoomOut,
        ),
      ],
    );
  }
}