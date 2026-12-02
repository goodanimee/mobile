import 'package:material_ui/material_ui.dart';

import '../../../theme/theme.dart';
import '../../search/page.dart';

/// Displays a modal search sheet to pick an AniList entity URL to attach.
Future<String?> showAttachMediaSheet(BuildContext context) {
  final height = MediaQuery.of(context).size.height * 0.9;
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return ClipRRect(
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            border: Border.all(color: cardBorderColor),
          ),
          child: Column(
            children: [
              Center(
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
              Expanded(
                child: SearchPage(
                  onSelectEntityUrl: (url) =>
                      Navigator.of(sheetContext).pop(url),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}
