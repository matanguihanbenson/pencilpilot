import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/models/drawing.dart';
import '../../core/models/guide_source.dart';
import '../../core/state/catalog_state.dart';
import '../../core/state/guide_provider.dart';
import '../../shared/account/cloud_backup.dart';
import '../../shared/format/date_label.dart';
import '../../shared/toast/toast_queue.dart';
import '../../shared/widgets/drawing_grid.dart';
import '../../shared/widgets/drawing_tile.dart';
import '../../shared/widgets/empty_state.dart';

const librarySearchKey = ValueKey('library-search');
const libraryBackupKey = ValueKey('library-backup');

/// The user's own drawings, with search and a delete that can be undone. This is
/// the management view: find a drawing, reopen it in trace, or remove it.
class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final drawings = ref.watch(drawingsProvider).where((drawing) => !drawing.isDeleted).toList();
    final visible = _query.isEmpty
        ? drawings
        : drawings
            .where((drawing) => drawing.title.toLowerCase().contains(_query.toLowerCase()))
            .toList(growable: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Library', maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: libraryBackupKey,
            tooltip: 'Back up to cloud',
            onPressed: () => requestCloudBackup(context, ref),
            icon: const Icon(Icons.cloud_upload_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 0),
            child: TextField(
              key: librarySearchKey,
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search drawings',
              ),
              textInputAction: TextInputAction.search,
            ),
          ),
          Expanded(
            child: drawings.isEmpty
                ? const EmptyState(
                    icon: Icons.grid_view_outlined,
                    title: 'Library is empty',
                    message: 'Every drawing you save is kept here, on this device.',
                    mascot: true,
                  )
                : visible.isEmpty
                    ? const EmptyState(
                        icon: Icons.search_off,
                        title: 'No matches',
                        message: 'Try a different word, or clear the search.',
                      )
                    : DrawingGrid(
                        itemCount: visible.length,
                        itemBuilder: (context, index) {
                          final drawing = visible[index];
                          return DrawingTile(
                            title: drawing.title,
                            motif: drawing.motif,
                            subtitle: shortDateLabel(drawing.createdAt),
                            onTap: () => _open(drawing),
                            onDelete: () => _delete(drawing),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  void _open(Drawing drawing) {
    ref.read(traceGuideProvider.notifier).show(
          GuideSource.motif(
            title: drawing.title,
            motif: drawing.motif ?? GuideMotif.rings,
          ),
        );
    Navigator.of(context).pushNamed(AppRoutes.traceSession);
  }

  void _delete(Drawing drawing) {
    final controller = ref.read(drawingsProvider.notifier);
    controller.softDelete(drawing.id);
    ref.read(toastQueueProvider.notifier).success(
          'Drawing deleted',
          actionLabel: 'Undo',
          onAction: () => controller.restore(drawing.id),
        );
  }
}
