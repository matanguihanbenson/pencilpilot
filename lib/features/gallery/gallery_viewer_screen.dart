import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../core/models/drawing.dart';
import '../../core/models/guide_source.dart';
import '../../shared/format/date_label.dart';
import '../../shared/widgets/guide_art.dart';

/// One drawing at a time, swiped from side to side. The drawing sits on a paper
/// surface at the sheet ratio, so it reads as the page it was traced onto
/// instead of stretching to the screen.
class GalleryViewerScreen extends StatefulWidget {
  const GalleryViewerScreen({
    super.key,
    required this.drawings,
    required this.initialIndex,
  });

  final List<Drawing> drawings;
  final int initialIndex;

  @override
  State<GalleryViewerScreen> createState() => _GalleryViewerScreenState();
}

class _GalleryViewerScreenState extends State<GalleryViewerScreen> {
  late final PageController _controller = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final drawings = widget.drawings;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          drawings[_index].title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: drawings.length,
              onPageChanged: (index) => setState(() => _index = index),
              itemBuilder: (context, index) {
                final drawing = drawings[index];
                return Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Center(
                    child: AspectRatio(
                      aspectRatio: AppRatios.standInTemplate,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: AppColors.paper,
                          borderRadius: BorderRadius.circular(AppRadii.card),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.lg),
                          child: GuideArt(
                            guide: GuideSource.motif(
                              title: drawing.title,
                              motif: drawing.motif ?? GuideMotif.rings,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Text(
              shortDateLabel(drawings[_index].createdAt),
              style: theme.textTheme.labelMedium?.copyWith(color: AppColors.paperDim),
            ),
          ),
        ],
      ),
    );
  }
}
