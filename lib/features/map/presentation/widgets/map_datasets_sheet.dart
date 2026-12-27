import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers/map_backend_providers.dart';
import '../../domain/models/map_dataset.dart';

class MapDatasetsSheet extends ConsumerWidget {
  const MapDatasetsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final datasets = ref.watch(mapDatasetsProvider);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Map datasets', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Provided by Idrisi', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 12),
            Flexible(
              child: datasets.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _CatalogError(
                  message: error.toString(),
                  onRetry: () => ref.invalidate(mapDatasetsProvider),
                ),
                data: (items) {
                  if (items.isEmpty) {
                    return const Center(child: Text('No datasets are available from Idrisi yet.'));
                  }
                  return ListView.separated(
                    shrinkWrap: true,
                    itemCount: items.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final dataset = items[index];
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const CircleAvatar(child: Icon(Icons.map_outlined)),
                        title: Text(dataset.name),
                        subtitle: Text('${dataset.domain} · ${dataset.status}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.of(context).pop(dataset),
                      );
                    },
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

class _CatalogError extends StatelessWidget {
  const _CatalogError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Icon(Icons.cloud_off_outlined, size: 32),
      const SizedBox(height: 8),
      const Text('Could not load Idrisi datasets'),
      const SizedBox(height: 4),
      Text(message, maxLines: 3, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center),
      TextButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
    ]),
  );
}
