import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/map_backend_providers.dart';
import '../../domain/models/map_dataset.dart';

class MapTileCatalogSheet extends ConsumerWidget {
  const MapTileCatalogSheet({required this.dataset, super.key});
  final MapDataset dataset;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(mapTileCatalogProvider(dataset.slug));
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        child: catalog.when(
          loading: () => const SizedBox(height: 180, child: Center(child: CircularProgressIndicator())),
          error: (error, _) => SizedBox(
            height: 180,
            child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.layers_clear_outlined, size: 32),
              const SizedBox(height: 8),
              const Text('No published tile catalog is available'),
              const SizedBox(height: 4),
              Text(error.toString(), maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
              TextButton(onPressed: () => ref.invalidate(mapTileCatalogProvider(dataset.slug)), child: const Text('Retry')),
            ])),
          ),
          data: (value) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value.datasetName, style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 4),
              Text('Published version: ${value.version}', style: Theme.of(context).textTheme.bodyMedium),
              const SizedBox(height: 12),
              if (value.sources.isEmpty)
                const Text('This dataset has no enabled tile layers.')
              else
                ...value.sources.map((source) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.layers_outlined),
                  title: Text(source.name),
                  subtitle: Text('${source.chartDomain} · zoom ${source.minZoom}–${source.maxZoom}'),
                )),
              const SizedBox(height: 8),
              Text(value.attribution, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 8),
              const Text('Tile metadata is ready. A compatible renderer adapter is required to draw these layers.'),
            ],
          ),
        ),
      ),
    );
  }
}
