import 'package:goodanime/components/common/common.dart';
import 'package:goodanime/models/media/media.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../theme/theme.dart';
import '../../utils/search_filter_helpers.dart';

/// A custom vertical bar thumb shape for a modern, sleek slider.
class CustomSliderThumbShape extends SliderComponentShape {
  /// Width of the vertical bar thumb.
  final double thumbWidth;

  /// Height of the vertical bar thumb.
  final double thumbHeight;

  /// Corner radius of the vertical bar thumb.
  final double borderRadius;

  /// Creates a custom slider thumb shape.
  const CustomSliderThumbShape({
    this.thumbWidth = 6.0,
    this.thumbHeight = 16.0,
    this.borderRadius = 3.0,
  });

  @override
  Size getPreferredSize(bool isEnabled, bool isDiscrete) {
    return Size(thumbWidth, thumbHeight);
  }

  @override
  void paint(
    PaintingContext context,
    Offset center, {
    required Animation<double> activationAnimation,
    required Animation<double> enableAnimation,
    required bool isDiscrete,
    required TextPainter labelPainter,
    required RenderBox parentBox,
    required SliderThemeData sliderTheme,
    required TextDirection textDirection,
    required double value,
    required double textScaleFactor,
    required Size sizeWithOverflow,
  }) {
    final Canvas canvas = context.canvas;

    final RRect rect = RRect.fromRectAndRadius(
      Rect.fromCenter(center: center, width: thumbWidth, height: thumbHeight),
      Radius.circular(borderRadius),
    );

    final Paint fillPaint = Paint()
      ..color = surfaceElevated
      ..style = PaintingStyle.fill;
    canvas.drawRRect(rect, fillPaint);

    final Paint strokePaint = Paint()
      ..color = sliderTheme.thumbColor ?? borderColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(rect, strokePaint);
  }
}

/// Modal bottom sheet for searchable tri-state (include / exclude / none) selection.
class TriStateFilterSheet<K, T> extends StatefulWidget {
  /// Sheet title text.
  final String title;

  /// Placeholder hint text for the search field.
  final String searchHint;

  /// Initial selection states keyed by [K].
  final Map<K, bool?> initialSelections;

  /// Complete list of selectable items.
  final List<T> allItems;

  /// Extracts the selection map key from an item.
  final K Function(T item) keyOf;

  /// Extracts the display label from an item.
  final String Function(T item) labelOf;

  /// Optional scroll controller wired to the scrollable list.
  final ScrollController? scrollController;

  /// Optional sheet controller enabling drag-handle resizing.
  final DraggableScrollableController? sheetController;

  /// Optional builder for extra controls rendered above the list.
  final Widget Function(
    BuildContext context,
    double paddingVal,
    void Function(VoidCallback) setModalState,
  )?
  extraHeaderBuilder;

  /// Optional callback invoked when `Clear All` is pressed.
  final VoidCallback? onClearExtra;

  /// Optional transform for the value popped when `Apply` is pressed.
  final Object? Function(Map<K, bool?> selections)? resultBuilder;

  /// Creates a tri-state filter sheet.
  const TriStateFilterSheet({
    super.key,
    required this.title,
    required this.searchHint,
    required this.initialSelections,
    required this.allItems,
    required this.keyOf,
    required this.labelOf,
    this.scrollController,
    this.sheetController,
    this.extraHeaderBuilder,
    this.onClearExtra,
    this.resultBuilder,
  });

  /// Opens the modal sheet for selecting genres.
  static Future<Map<String, bool?>?> showGenres(
    BuildContext context, {
    required Map<String, bool?> initialGenres,
    required List<String> allGenres,
  }) {
    return _showSheet<Map<String, bool?>>(
      context,
      builder: (scrollController) => TriStateFilterSheet<String, String>(
        title: 'Filter by Genres',
        searchHint: 'Search genres...',
        initialSelections: initialGenres,
        allItems: allGenres,
        keyOf: (genre) => genre,
        labelOf: (genre) => genre,
        scrollController: scrollController,
      ),
    );
  }

  /// Opens the modal sheet for selecting tags and minimum tag percentage.
  static Future<({Map<int, bool?> tags, int minPercentage})?> showTags(
    BuildContext context, {
    required Map<int, bool?> initialTags,
    required int initialMinPercentage,
    required List<MediaTag> allTags,
  }) {
    int localMinPercentage = initialMinPercentage;

    return _showSheet<({Map<int, bool?> tags, int minPercentage})>(
      context,
      builder: (scrollController) => TriStateFilterSheet<int, MediaTag>(
        title: 'Filter by Tags',
        searchHint: 'Search tags...',
        initialSelections: initialTags,
        allItems: allTags,
        keyOf: (tag) => tag.id,
        labelOf: (tag) => tag.name,
        scrollController: scrollController,
        onClearExtra: () => localMinPercentage = 18,
        resultBuilder: (tags) =>
            (tags: tags, minPercentage: localMinPercentage),
        extraHeaderBuilder: (context, paddingVal, setModalState) {
          return Padding(
            padding: EdgeInsets.fromLTRB(paddingVal, 4.0, paddingVal, 0.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Minimum Tag Percentage',
                      style: TextStyle(
                        color: textMuted,
                        fontSize: fontSmall(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      '$localMinPercentage%',
                      style: TextStyle(
                        color: borderColor,
                        fontSize: fontSmall(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: borderColor,
                    inactiveTrackColor: cardBorderColor,
                    trackHeight: 2.0,
                    thumbColor: borderColor,
                    overlayColor: Colors.transparent,
                    overlayShape: SliderComponentShape.noOverlay,
                    thumbShape: const CustomSliderThumbShape(),
                  ),
                  child: Slider(
                    value: localMinPercentage.toDouble(),
                    max: 100.0,
                    divisions: 100,
                    onChanged: (value) {
                      setModalState(() {
                        localMinPercentage = value.round();
                      });
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  static Future<R?> _showSheet<R>(
    BuildContext context, {
    required Widget Function(ScrollController scrollController) builder,
  }) {
    return showModalBottomSheet<R>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _TriStateFilterSheetModal(builder: builder),
    );
  }

  @override
  State<TriStateFilterSheet<K, T>> createState() =>
      _TriStateFilterSheetState<K, T>();
}

class _TriStateFilterSheetState<K, T> extends State<TriStateFilterSheet<K, T>> {
  late final Map<K, bool?> _localSelections;
  String _searchQuery = '';
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _localSelections = Map<K, bool?>.from(widget.initialSelections);
    _searchController = TextEditingController();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double paddingVal = getResponsiveSize(context, 16.0);
    final queryLower = _searchQuery.toLowerCase();
    final List<T> filteredItems = widget.allItems
        .where(
          (item) => widget.labelOf(item).toLowerCase().contains(queryLower),
        )
        .toList();

    final scope = BottomSheetControllerScope.maybeOf(context);
    final effectiveController = widget.sheetController ?? scope?.controller;
    final minChildSize = scope?.minChildSize ?? 0.3;
    final maxChildSize = scope?.maxChildSize ?? 0.85;
    final header = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: 12.0),
        Container(
          width: 40.0,
          height: 4.0,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(2.0),
          ),
        ),
        const SizedBox(height: 16.0),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: paddingVal),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.title,
                style: TextStyle(
                  color: textPrimary,
                  fontSize: fontMedium(context),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16.0),
      ],
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        width: double.infinity,
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: surfaceElevated,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24.0)),
          border: Border.all(color: cardBorderColor),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (effectiveController != null)
              BottomSheetDragHeader(
                controller: effectiveController,
                minChildSize: minChildSize,
                maxChildSize: maxChildSize,
                child: header,
              )
            else
              header,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: paddingVal),
              child: Container(
                height: getResponsiveSize(context, 40.0),
                decoration: BoxDecoration(
                  color: surfaceBackground,
                  borderRadius: BorderRadius.circular(8.0),
                  border: Border.all(color: cardBorderColor),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12.0),
                alignment: Alignment.center,
                child: Row(
                  children: [
                    Icon(
                      LucideIcons.search,
                      color: textMuted,
                      size: getResponsiveSize(context, 18.0),
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        style: TextStyle(
                          color: textPrimary,
                          fontSize: fontBody(context),
                        ),
                        decoration: InputDecoration(
                          hintText: widget.searchHint,
                          hintStyle: const TextStyle(color: textMuted),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: _searchController.clear,
                        child: Icon(
                          LucideIcons.x,
                          color: textMuted,
                          size: getResponsiveSize(context, 18.0),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (widget.extraHeaderBuilder != null) ...[
              const SizedBox(height: 16.0),
              widget.extraHeaderBuilder!(context, paddingVal, setState),
            ],
            const SizedBox(height: 16.0),
            Flexible(
              child: ListView.separated(
                controller: widget.scrollController,
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: paddingVal),
                itemCount: filteredItems.length,
                separatorBuilder: (_, _) => const Divider(
                  color: cardBorderColor,
                  height: 1.0,
                  thickness: 1.0,
                ),
                itemBuilder: (context, index) =>
                    _buildOption(context, filteredItems[index]),
              ),
            ),
            const Divider(color: cardBorderColor, height: 1.0, thickness: 1.0),
            Padding(
              padding: EdgeInsets.all(paddingVal),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () {
                      setState(() {
                        for (final item in widget.allItems) {
                          _localSelections[widget.keyOf(item)] = null;
                        }
                        widget.onClearExtra?.call();
                      });
                    },
                    child: Text(
                      'Clear All',
                      style: TextStyle(
                        color: paletteRed,
                        fontWeight: FontWeight.w600,
                        fontSize: fontBody(context),
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(
                      'Cancel',
                      style: TextStyle(
                        color: textMuted,
                        fontWeight: FontWeight.w600,
                        fontSize: fontBody(context),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12.0),
                  GestureDetector(
                    onTap: () {
                      final result = widget.resultBuilder != null
                          ? widget.resultBuilder!(_localSelections)
                          : _localSelections;
                      Navigator.of(context).pop(result);
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        color: borderColor,
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 10.0,
                      ),
                      child: Text(
                        'Apply',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: fontBody(context),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(BuildContext context, T item) {
    final key = widget.keyOf(item);
    final label = widget.labelOf(item);
    final state = _localSelections[key];
    final double paddingVal = getResponsiveSize(context, 12.0);

    final Color bg;
    final Color border;
    final Color textColor;
    final FontWeight fontWeight;
    final IconData? rightIcon;
    final Color rightIconColor;

    if (state == null) {
      bg = Colors.transparent;
      border = Colors.transparent;
      textColor = textMuted;
      fontWeight = FontWeight.normal;
      rightIcon = null;
      rightIconColor = Colors.transparent;
    } else if (state) {
      bg = paletteGreen.withValues(alpha: 0.1);
      border = paletteGreen.withValues(alpha: 0.3);
      textColor = textPrimary;
      fontWeight = FontWeight.bold;
      rightIcon = LucideIcons.circleCheck;
      rightIconColor = paletteGreen;
    } else {
      bg = paletteRed.withValues(alpha: 0.1);
      border = paletteRed.withValues(alpha: 0.3);
      textColor = textPrimary;
      fontWeight = FontWeight.bold;
      rightIcon = LucideIcons.circleX;
      rightIconColor = paletteRed;
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: InkWell(
        onTap: () {
          setState(() {
            _localSelections[key] = nextTriState(state);
          });
        },
        borderRadius: BorderRadius.circular(6.0),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: paddingVal,
            vertical: getResponsiveSize(context, 10.0),
          ),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(6.0),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: textColor,
                    fontSize: fontBody(context),
                    fontWeight: fontWeight,
                  ),
                ),
              ),
              if (rightIcon != null)
                Icon(
                  rightIcon,
                  color: rightIconColor,
                  size: getResponsiveSize(context, 18.0),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TriStateFilterSheetModal extends StatefulWidget {
  final Widget Function(ScrollController scrollController) builder;

  const _TriStateFilterSheetModal({required this.builder});

  @override
  State<_TriStateFilterSheetModal> createState() =>
      _TriStateFilterSheetModalState();
}

class _TriStateFilterSheetModalState extends State<_TriStateFilterSheetModal> {
  static const double _minChildSize = 0.3;
  static const double _maxChildSize = 0.85;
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
    return BottomSheetControllerScope(
      controller: _sheetController,
      minChildSize: _minChildSize,
      maxChildSize: _maxChildSize,
      child: DraggableScrollableSheet(
        controller: _sheetController,
        initialChildSize: 0.65,
        minChildSize: _minChildSize,
        maxChildSize: _maxChildSize,
        expand: false,
        builder: (context, scrollController) =>
            widget.builder(scrollController),
      ),
    );
  }
}
