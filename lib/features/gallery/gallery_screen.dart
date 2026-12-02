import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/catalog_state.dart';
import '../../shared/account/cloud_backup.dart';
import '../../shared/widgets/drawing_grid.dart';
import '../../shared/widgets/drawing_tile.dart';
import '../../shared/widgets/empty_state.dart';
import 'gallery_viewer_screen.dart';

const galleryBackupKey = ValueKey('gallery-backup');

/// The finished drawings, shown as objects rather than a management list: this
/// view opens one full screen and pages through the rest.
class GalleryScreen extends ConsumerWidget {
  const GalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final drawings = ref.watch(drawingsProvider).where((drawing) => !drawing.isDeleted).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Gallery', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: galleryBackupKey,
            tooltip: 'Back up to cloud',
            onPressed: () => requestCloudBackup(context, ref),
            icon: const Icon(Icons.cloud_upload_outlined),
          ),
        ],
      ),
      body: drawings.isEmpty
          ? const EmptyState(
              icon: Icons.collections_outlined,
              title: 'Gallery is empty',
              message: 'Drawings you save from a trace session hang here.',
              mascot: true,
            )
          : DrawingGrid(
              itemCount: drawings.length,
              itemBuilder: (context, index) => DrawingTile(
                title: drawings[index].title,
                motif: drawings[index].motif,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => GalleryViewerScreen(
                      drawings: drawings,
                      initialIndex: index,
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
