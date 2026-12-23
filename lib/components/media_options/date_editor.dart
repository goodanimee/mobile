import 'package:material_ui/material_ui.dart';
import '../../theme/theme.dart';
import 'option_section_card.dart';

/// Editor component for editing start and finish dates of a list entry
class DateEditor extends StatelessWidget {
  /// The optional start date of the entry
  final DateTime? startDate;

  /// The optional finish date of the entry
  final DateTime? finishDate;

  /// Callback when start date changes
  final ValueChanged<DateTime?> onStartDateChanged;

  /// Callback when finish date changes
  final ValueChanged<DateTime?> onFinishDateChanged;

  /// Creates a date editor widget
  const DateEditor({
    super.key,
    this.startDate,
    this.finishDate,
    required this.onStartDateChanged,
    required this.onFinishDateChanged,
  });

  @override
  /// Builds the date editor widget
  Widget build(BuildContext context) {
    return OptionSectionCard(
      title: 'DATES',
      child: Row(
        children: [
          Expanded(
            child: _buildDateBox(
              context,
              'Start Date',
              startDate,
              onStartDateChanged,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildDateBox(
              context,
              'Finish Date',
              finishDate,
              onFinishDateChanged,
            ),
          ),
        ],
      ),
    );
  }

  /// Formats a DateTime into a string
  String _formatDate(DateTime? date) {
    if (date == null) return '--/--/----';
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  /// Builds a clickable date box
  Widget _buildDateBox(
    BuildContext context,
    String label,
    DateTime? date,
    ValueChanged<DateTime?> onChanged,
  ) {
    return InkWell(
      onTap: () async {
        final selected = await showDatePicker(
          context: context,
          initialDate: date ?? DateTime.now(),
          firstDate: DateTime(1970),
          lastDate: DateTime(2100),
          builder: (context, child) {
            return Theme(
              data: ThemeData.dark().copyWith(
                colorScheme: const ColorScheme.dark(
                  primary: borderColor,
                  surface: bgColor,
                ),
              ),
              child: child!,
            );
          },
        );
        if (selected != null) onChanged(selected);
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(
          color: textPrimary.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: textPrimary.withValues(alpha: 0.05)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: textPrimary.withValues(alpha: 0.5),
                fontSize: fontMini(context),
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _formatDate(date),
              style: TextStyle(
                color: textPrimary,
                fontSize: fontParagraph(context),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
