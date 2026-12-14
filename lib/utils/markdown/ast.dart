import '../anilist_url_parser.dart';

/// Text alignment options for aligned Markdown and HTML blocks.
enum MdTextAlign {
  /// Left-aligned block content.
  left,

  /// Center-aligned block content.
  center,

  /// Right-aligned block content.
  right,

  /// Justified block content.
  justify,
}

/// Inline text formatting styles.
enum MdFormatStyle {
  /// Bold text (`**...**`, `__...__`, `<b>`, `<strong>`).
  bold,

  /// Italic text (`*...*`, `_..._`, `<i>`, `<em>`).
  italic,

  /// Underlined text (`<u>`).
  underline,

  /// Strikethrough text (`~~...~~`, `<del>`, `<s>`, `<strike>`).
  strikethrough,

  /// Inline code span (`` `...` ``, `` ``...`` ``, `<code>`).
  code,

  /// Colored non-link anchor text (`<a>...</a>` without `href`).
  colored,
}

bool _listEquals<T>(List<T> a, List<T> b) {
  if (identical(a, b)) return true;
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

/// Root AST node representing a parsed Markdown or HTML document.
final class MdDocument {
  /// Top-level blocks in document order.
  final List<MdBlock> blocks;

  /// Creates an [MdDocument].
  const MdDocument(this.blocks);

  /// Whether this document contains no blocks.
  bool get isEmpty => blocks.isEmpty;

  /// Whether this document contains at least one block.
  bool get isNotEmpty => blocks.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdDocument &&
          runtimeType == other.runtimeType &&
          _listEquals(blocks, other.blocks);

  @override
  int get hashCode => Object.hashAll(blocks);

  @override
  String toString() => 'MdDocument($blocks)';
}

/// Base class for block-level AST nodes.
sealed class MdBlock {
  /// Creates an [MdBlock].
  const MdBlock();
}

/// A paragraph block containing inline nodes.
final class MdParagraphBlock extends MdBlock {
  /// Inline nodes within the paragraph.
  final List<MdInline> inlines;

  /// Creates an [MdParagraphBlock].
  const MdParagraphBlock(this.inlines);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdParagraphBlock &&
          runtimeType == other.runtimeType &&
          _listEquals(inlines, other.inlines);

  @override
  int get hashCode => Object.hashAll(inlines);

  @override
  String toString() => 'MdParagraphBlock($inlines)';
}

/// A heading block with level 1 through 6.
final class MdHeadingBlock extends MdBlock {
  /// Heading level from 1 to 6.
  final int level;

  /// Inline nodes within the heading.
  final List<MdInline> inlines;

  /// Creates an [MdHeadingBlock].
  const MdHeadingBlock(this.level, this.inlines);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdHeadingBlock &&
          runtimeType == other.runtimeType &&
          level == other.level &&
          _listEquals(inlines, other.inlines);

  @override
  int get hashCode => Object.hash(level, Object.hashAll(inlines));

  @override
  String toString() => 'MdHeadingBlock($level, $inlines)';
}

/// A blockquote container block.
final class MdBlockquoteBlock extends MdBlock {
  /// Nested blocks inside the blockquote.
  final List<MdBlock> children;

  /// Creates an [MdBlockquoteBlock].
  const MdBlockquoteBlock(this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdBlockquoteBlock &&
          runtimeType == other.runtimeType &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hashAll(children);

  @override
  String toString() => 'MdBlockquoteBlock($children)';
}

/// An alignment container block.
final class MdAlignBlock extends MdBlock {
  /// Target text alignment for child blocks.
  final MdTextAlign align;

  /// Nested blocks inside the alignment container.
  final List<MdBlock> children;

  /// Creates an [MdAlignBlock].
  const MdAlignBlock(this.align, this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdAlignBlock &&
          runtimeType == other.runtimeType &&
          align == other.align &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hash(align, Object.hashAll(children));

  @override
  String toString() => 'MdAlignBlock($align, $children)';
}

/// A collapsible block-level spoiler container.
final class MdSpoilerBlock extends MdBlock {
  /// Nested blocks revealed when the spoiler is opened.
  final List<MdBlock> children;

  /// Creates an [MdSpoilerBlock].
  const MdSpoilerBlock(this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdSpoilerBlock &&
          runtimeType == other.runtimeType &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hashAll(children);

  @override
  String toString() => 'MdSpoilerBlock($children)';
}

/// An ordered or unordered list block.
final class MdListBlock extends MdBlock {
  /// Whether the list is ordered (`true`) or unordered (`false`).
  final bool ordered;

  /// Starting item number for ordered lists.
  final int start;

  /// Items contained in this list.
  final List<MdListItem> items;

  /// Creates an [MdListBlock].
  const MdListBlock(this.ordered, this.items, {this.start = 1});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdListBlock &&
          runtimeType == other.runtimeType &&
          ordered == other.ordered &&
          start == other.start &&
          _listEquals(items, other.items);

  @override
  int get hashCode => Object.hash(ordered, start, Object.hashAll(items));

  @override
  String toString() => 'MdListBlock(ordered: $ordered, start: $start, $items)';
}

/// A single item inside an [MdListBlock].
final class MdListItem {
  /// Blocks contained inside this list item.
  final List<MdBlock> children;

  /// Creates an [MdListItem].
  const MdListItem(this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdListItem &&
          runtimeType == other.runtimeType &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hashAll(children);

  @override
  String toString() => 'MdListItem($children)';
}

/// A preformatted code block.
final class MdCodeBlock extends MdBlock {
  /// Raw code text inside the block.
  final String code;

  /// Optional language identifier from a fenced or class-tagged block.
  final String? language;

  /// Creates an [MdCodeBlock].
  const MdCodeBlock(this.code, {this.language});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdCodeBlock &&
          runtimeType == other.runtimeType &&
          code == other.code &&
          language == other.language;

  @override
  int get hashCode => Object.hash(code, language);

  @override
  String toString() => 'MdCodeBlock(language: $language, code: $code)';
}

/// A horizontal thematic break (`---`, `<hr>`).
final class MdThematicBreakBlock extends MdBlock {
  /// Creates an [MdThematicBreakBlock].
  const MdThematicBreakBlock();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdThematicBreakBlock && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'MdThematicBreakBlock()';
}

/// A standalone block-level image embed.
final class MdImageBlock extends MdBlock {
  /// Upgraded image source URL.
  final String src;

  /// Optional width attribute (pixels or percentage).
  final String? widthAttr;

  /// Optional image alt text.
  final String? alt;

  /// Optional destination URL when the image is wrapped in a link.
  final String? linkUrl;

  /// Creates an [MdImageBlock].
  const MdImageBlock(this.src, {this.widthAttr, this.alt, this.linkUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdImageBlock &&
          runtimeType == other.runtimeType &&
          src == other.src &&
          widthAttr == other.widthAttr &&
          alt == other.alt &&
          linkUrl == other.linkUrl;

  @override
  int get hashCode => Object.hash(src, widthAttr, alt, linkUrl);

  @override
  String toString() =>
      'MdImageBlock($src, widthAttr: $widthAttr, alt: $alt, linkUrl: $linkUrl)';
}

/// A horizontal group of two or more adjacent standalone images.
final class MdImageGroupBlock extends MdBlock {
  /// Images in the group.
  final List<MdImageBlock> images;

  /// Creates an [MdImageGroupBlock].
  const MdImageGroupBlock(this.images);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdImageGroupBlock &&
          runtimeType == other.runtimeType &&
          _listEquals(images, other.images);

  @override
  int get hashCode => Object.hashAll(images);

  @override
  String toString() => 'MdImageGroupBlock($images)';
}

/// A YouTube video embed block.
final class MdYoutubeBlock extends MdBlock {
  /// Raw YouTube video ID or URL.
  final String rawId;

  /// Creates an [MdYoutubeBlock].
  const MdYoutubeBlock(this.rawId);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdYoutubeBlock &&
          runtimeType == other.runtimeType &&
          rawId == other.rawId;

  @override
  int get hashCode => rawId.hashCode;

  @override
  String toString() => 'MdYoutubeBlock($rawId)';
}

/// A webm or HTML video embed block.
final class MdVideoBlock extends MdBlock {
  /// Source URL for the video.
  final String src;

  /// Creates an [MdVideoBlock].
  const MdVideoBlock(this.src);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdVideoBlock &&
          runtimeType == other.runtimeType &&
          src == other.src;

  @override
  int get hashCode => src.hashCode;

  @override
  String toString() => 'MdVideoBlock($src)';
}

/// A promoted AniList entity preview card block.
final class MdAnilistCardBlock extends MdBlock {
  /// Parsed AniList navigation target.
  final AnilistRouteTarget target;

  /// Original URL string.
  final String rawUrl;

  /// Optional custom label used as fallback when preview resolution fails.
  final String? fallbackLabel;

  /// Creates an [MdAnilistCardBlock].
  const MdAnilistCardBlock(this.target, this.rawUrl, {this.fallbackLabel});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdAnilistCardBlock &&
          runtimeType == other.runtimeType &&
          target == other.target &&
          rawUrl == other.rawUrl &&
          fallbackLabel == other.fallbackLabel;

  @override
  int get hashCode => Object.hash(target, rawUrl, fallbackLabel);

  @override
  String toString() =>
      'MdAnilistCardBlock($target, $rawUrl, fallbackLabel: $fallbackLabel)';
}

/// Base class for inline-level AST nodes.
sealed class MdInline {
  /// Creates an [MdInline].
  const MdInline();
}

/// A plain text inline node.
final class MdTextInline extends MdInline {
  /// Literal text content.
  final String text;

  /// Creates an [MdTextInline].
  const MdTextInline(this.text);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdTextInline &&
          runtimeType == other.runtimeType &&
          text == other.text;

  @override
  int get hashCode => text.hashCode;

  @override
  String toString() => 'MdTextInline($text)';
}

/// An explicit line break inside a paragraph or heading.
final class MdLineBreakInline extends MdInline {
  /// Creates an [MdLineBreakInline].
  const MdLineBreakInline();

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdLineBreakInline && runtimeType == other.runtimeType;

  @override
  int get hashCode => runtimeType.hashCode;

  @override
  String toString() => 'MdLineBreakInline()';
}

/// A styled inline span wrapping child inline nodes.
final class MdFormattedInline extends MdInline {
  /// Formatting style applied to [children].
  final MdFormatStyle style;

  /// Nested inline nodes.
  final List<MdInline> children;

  /// Creates an [MdFormattedInline].
  const MdFormattedInline(this.style, this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdFormattedInline &&
          runtimeType == other.runtimeType &&
          style == other.style &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hash(style, Object.hashAll(children));

  @override
  String toString() => 'MdFormattedInline($style, $children)';
}

/// An inline hyperlink node.
final class MdLinkInline extends MdInline {
  /// Link destination URL.
  final String url;

  /// Visible inline content inside the link.
  final List<MdInline> children;

  /// Creates an [MdLinkInline].
  const MdLinkInline(this.url, this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdLinkInline &&
          runtimeType == other.runtimeType &&
          url == other.url &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hash(url, Object.hashAll(children));

  @override
  String toString() => 'MdLinkInline($url, $children)';
}

/// A pure single-line inline spoiler containing only inline nodes.
final class MdInlineSpoiler extends MdInline {
  /// Inline nodes revealed when the inline spoiler is tapped.
  final List<MdInline> children;

  /// Creates an [MdInlineSpoiler].
  const MdInlineSpoiler(this.children);

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdInlineSpoiler &&
          runtimeType == other.runtimeType &&
          _listEquals(children, other.children);

  @override
  int get hashCode => Object.hashAll(children);

  @override
  String toString() => 'MdInlineSpoiler($children)';
}

/// An inline image embedded within surrounding text.
final class MdInlineImage extends MdInline {
  /// Upgraded image source URL.
  final String src;

  /// Optional width attribute (pixels or percentage).
  final String? widthAttr;

  /// Optional image alt text.
  final String? alt;

  /// Optional destination URL when wrapped in a link.
  final String? linkUrl;

  /// Creates an [MdInlineImage].
  const MdInlineImage(this.src, {this.widthAttr, this.alt, this.linkUrl});

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is MdInlineImage &&
          runtimeType == other.runtimeType &&
          src == other.src &&
          widthAttr == other.widthAttr &&
          alt == other.alt &&
          linkUrl == other.linkUrl;

  @override
  int get hashCode => Object.hash(src, widthAttr, alt, linkUrl);

  @override
  String toString() =>
      'MdInlineImage($src, widthAttr: $widthAttr, alt: $alt, linkUrl: $linkUrl)';
}
