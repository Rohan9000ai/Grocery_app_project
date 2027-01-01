import 'package:material_ui/material_ui.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_dimensions.dart';
import '../../../../../data/models/banner_model.dart';
import 'banner_tile.dart';

// The banner list where each row can be dragged up or down by its handle.
// It only reports what happened. The page decides what to save.
class BannerOrderReorder extends StatelessWidget {
  final List<BannerModel> banners;
  final Widget header; // shown above the list, and scrolls with it
  final Map<String, String> categoryNames; // category id -> name
  final void Function(BannerModel banner) onEdit;
  final void Function(BannerModel banner, bool isActive) onActiveChanged;
  final void Function(int oldIndex, int newIndex) onReorder;

  const BannerOrderReorder({
    super.key,
    required this.banners,
    required this.header,
    required this.categoryNames,
    required this.onEdit,
    required this.onActiveChanged,
    required this.onReorder,
  });

  String _linkText(BannerModel banner) {
    if (banner.linkType != 'category') return 'No link';
    final name = categoryNames[banner.linkId];
    return name == null ? 'Opens a deleted category' : 'Opens: $name';
  }

  @override
  Widget build(BuildContext context) {
    return ReorderableListView.builder(
      padding: const EdgeInsets.all(AppDimensions.padding),
      header: header,
      itemCount: banners.length,
      // We draw our own handle (below), so turn off the default ones.
      buildDefaultDragHandles: false,
      onReorder: onReorder,
      itemBuilder: (context, index) {
        final banner = banners[index];

        // Every item needs a unique key, so Flutter can track it while dragging.
        return Padding(
          key: ValueKey(banner.id),
          padding: const EdgeInsets.only(bottom: 12),
          child: BannerTile(
            banner: banner,
            linkText: _linkText(banner),
            onTap: () => onEdit(banner),
            onActiveChanged: (value) => onActiveChanged(banner, value),
            dragHandle: ReorderableDragStartListener(
              index: index,
              child: const Icon(Icons.drag_indicator, color: AppColors.textMuted),
            ),
          ),
        );
      },
    );
  }
}