import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/theme.dart';
import '../common/common.dart';
import '../html/html.dart';

/// Shared profile layout for character and staff info tabs.
class PersonProfileInfo extends StatefulWidget {
  /// Primary display name.
  final String name;

  /// Native name shown beneath [name] when distinct.
  final String nativeName;

  /// Portrait image URL.
  final String imageUrl;

  /// Non-spoiler alternative names.
  final List<String> alternativeNames;

  /// Spoiler alternative names revealed on tap.
  final List<String> alternativeSpoilerNames;

  /// Label-value pairs shown inside the information card.
  final List<MapEntry<String, String>> infoRows;

  /// Raw biography HTML or markdown content.
  final String descriptionHtml;

  /// Creates a person profile info layout.
  const PersonProfileInfo({
    super.key,
    required this.name,
    this.nativeName = '',
    this.imageUrl = '',
    this.alternativeNames = const [],
    this.alternativeSpoilerNames = const [],
    this.infoRows = const [],
    this.descriptionHtml = '',
  });

  @override
  State<PersonProfileInfo> createState() => _PersonProfileInfoState();
}

class _PersonProfileInfoState extends State<PersonProfileInfo> {
  bool _isSpoilerVisible = false;

  Widget _buildStatRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(color: textMuted, fontSize: fontBody(context)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                color: textPrimary,
                fontSize: fontBody(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar() {
    if (widget.imageUrl.isNotEmpty) {
      return AppNetworkImage(
        imageUrl: widget.imageUrl,
        width: 100,
        height: 140,
        borderRadius: BorderRadius.circular(12),
      );
    }

    return Container(
      width: 100,
      height: 140,
      decoration: BoxDecoration(
        color: hoverBgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: cardBorderColor),
      ),
      child: const Icon(LucideIcons.user, color: textMuted, size: 36),
    );
  }

  Widget _buildAlternativeNames(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          'Also Known As',
          style: TextStyle(
            fontSize: fontSmall(context),
            fontWeight: FontWeight.w600,
            color: textMuted,
          ),
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: widget.alternativeNames.map((n) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: textPrimary.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: textPrimary.withValues(alpha: 0.05)),
              ),
              child: Text(
                n,
                style: TextStyle(
                  color: textSecondary,
                  fontSize: fontMini(context),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildSpoilerAliases() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        if (!_isSpoilerVisible)
          HtmlSpoilerButton(
            isRevealed: false,
            onTap: () => setState(() => _isSpoilerVisible = true),
            style: TextStyle(fontSize: fontSmall(context)),
            isInline: true,
            label: 'Tap to reveal spoilers',
            icon: LucideIcons.triangleAlert,
          )
        else
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: widget.alternativeSpoilerNames.map((alias) {
              return GestureDetector(
                onTap: () => setState(() => _isSpoilerVisible = false),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: spoilerColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: spoilerColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    alias,
                    style: TextStyle(
                      color: spoilerColor,
                      fontSize: fontSmall(context),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildAvatar(),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.name,
                      style: TextStyle(
                        fontSize: fontTitle(context),
                        fontWeight: FontWeight.bold,
                        color: textPrimary,
                      ),
                    ),
                    if (widget.nativeName.isNotEmpty &&
                        widget.nativeName != widget.name) ...[
                      const SizedBox(height: 4),
                      Text(
                        widget.nativeName,
                        style: TextStyle(
                          fontSize: fontBody(context),
                          color: textMuted,
                        ),
                      ),
                    ],
                    if (widget.alternativeNames.isNotEmpty)
                      _buildAlternativeNames(context),
                    if (widget.alternativeSpoilerNames.isNotEmpty)
                      _buildSpoilerAliases(),
                  ],
                ),
              ),
            ],
          ),
          if (widget.infoRows.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              'Information',
              style: TextStyle(
                fontSize: fontTitle(context),
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: hoverBgColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cardBorderColor),
              ),
              child: Column(
                children: List.generate(widget.infoRows.length, (index) {
                  final row = widget.infoRows[index];
                  final isLast = index == widget.infoRows.length - 1;
                  return Column(
                    children: [
                      _buildStatRow(context, row.key, row.value),
                      if (!isLast)
                        const Divider(color: cardBorderColor, height: 16),
                    ],
                  );
                }),
              ),
            ),
          ],
          if (widget.descriptionHtml.isNotEmpty) ...[
            const SizedBox(height: 28),
            Text(
              'Biography',
              style: TextStyle(
                fontSize: fontTitle(context),
                fontWeight: FontWeight.bold,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            HtmlDescription(markdown: widget.descriptionHtml),
          ],
        ],
      ),
    );
  }
}
