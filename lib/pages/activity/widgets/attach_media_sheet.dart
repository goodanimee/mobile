import 'package:goodanime/components/common/common.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../search/page.dart';

/// Displays a modal search sheet to pick an AniList entity URL to attach.
Future<String?> showAttachMediaSheet(BuildContext context) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) => const _AttachMediaSheet(),
  );
}

class _AttachMediaSheet extends StatefulWidget {
  const _AttachMediaSheet();

  @override
  State<_AttachMediaSheet> createState() => _AttachMediaSheetState();
}

class _AttachMediaSheetState extends State<_AttachMediaSheet> {
  static const double _minChildSize = 0.4;
  static const double _maxChildSize = 0.95;
  late final DraggableScrollableController _sheetController;

  @override
  void initState() {
    super.initState();
    _sheetController = DraggableScrollableController();
  }

  @override
  void dispose() {
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      controller: _sheetController,
      initialChildSize: 0.9,
      minChildSize: _minChildSize,
      maxChildSize: _maxChildSize,
      expand: false,
      builder: (context, _) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: Container(
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              border: Border.all(color: cardBorderColor),
            ),
            child: Column(
              children: [
                BottomSheetDragHeader(
                  controller: _sheetController,
                  minChildSize: _minChildSize,
                  maxChildSize: _maxChildSize,
                  child: Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.28),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: SearchPage(
                    onSelectEntityUrl: (url) => Navigator.of(context).pop(url),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
