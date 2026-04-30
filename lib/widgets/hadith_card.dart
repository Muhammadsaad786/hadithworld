import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';

/// Reusable card for rendering a single hadith. Used in book views, search
/// results, bookmarks, and the hadith detail screen.
class HadithCard extends StatelessWidget {
  final Hadith hadith;
  final Collection? collection;
  final String? highlight;
  final VoidCallback? onTap;
  final AppState appState;
  final bool expanded;

  const HadithCard({
    super.key,
    required this.hadith,
    required this.appState,
    this.collection,
    this.highlight,
    this.onTap,
    this.expanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final subtitleColor = isDark ? AppColors.darkMuted : AppColors.textMuted;
    final refLabel = '${collection?.nameEn ?? hadith.collectionSlug} • #${hadith.hadithNumber}';

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      refLabel,
                      style: TextStyle(
                        color: subtitleColor,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                  if (hadith.grade != null && hadith.grade!.isNotEmpty)
                    _GradePill(grade: hadith.grade!),
                  IconButton(
                    visualDensity: VisualDensity.compact,
                    tooltip: appState.isBookmarked(hadith.id) ? 'Remove bookmark' : 'Bookmark',
                    iconSize: 20,
                    icon: Icon(
                      appState.isBookmarked(hadith.id)
                          ? Icons.bookmark
                          : Icons.bookmark_border,
                      color: appState.isBookmarked(hadith.id)
                          ? AppColors.accent
                          : subtitleColor,
                    ),
                    onPressed: () => appState.toggleBookmark(hadith.id),
                  ),
                ],
              ),
              if (appState.showArabic && hadith.textAr.isNotEmpty) ...[
                const SizedBox(height: 4),
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    hadith.textAr,
                    style: AppTheme.arabicStyle(
                      fontSize: appState.arabicFontSize,
                      color: theme.colorScheme.onSurface,
                    ),
                    maxLines: expanded ? null : 4,
                    overflow: expanded ? TextOverflow.visible : TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
              if (appState.showEnglish && hadith.textEn.isNotEmpty) ...[
                const SizedBox(height: 10),
                _HighlightedText(
                  text: hadith.textEn,
                  highlight: highlight,
                  style: TextStyle(
                    fontSize: appState.englishFontSize,
                    height: 1.55,
                    color: theme.colorScheme.onSurface,
                  ),
                  maxLines: expanded ? null : 5,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _GradePill extends StatelessWidget {
  final String grade;
  const _GradePill({required this.grade});

  @override
  Widget build(BuildContext context) {
    final low = grade.toLowerCase();
    Color color;
    if (low.contains('sahih') || low.contains('authentic')) {
      color = const Color(0xFF2E7D32);
    } else if (low.contains('hasan') || low.contains('good')) {
      color = const Color(0xFF0288D1);
    } else if (low.contains('daif') || low.contains('weak')) {
      color = const Color(0xFFB45309);
    } else {
      color = AppColors.primary;
    }
    return Container(
      margin: const EdgeInsets.only(right: 6),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        grade,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _HighlightedText extends StatelessWidget {
  final String text;
  final String? highlight;
  final TextStyle? style;
  final int? maxLines;
  const _HighlightedText({
    required this.text,
    required this.style,
    this.highlight,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    final terms = _extractTerms(highlight);
    if (terms.isEmpty) {
      return Text(
        text,
        style: style,
        maxLines: maxLines,
        overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
      );
    }

    final pattern =
        RegExp(terms.map(RegExp.escape).join('|'), caseSensitive: false, unicode: true);
    final spans = <TextSpan>[];
    int i = 0;
    for (final m in pattern.allMatches(text)) {
      if (m.start > i) spans.add(TextSpan(text: text.substring(i, m.start)));
      spans.add(TextSpan(
        text: text.substring(m.start, m.end),
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          color: AppColors.primary,
          backgroundColor: Color(0xFFFDF3C3),
        ),
      ));
      i = m.end;
    }
    if (i < text.length) spans.add(TextSpan(text: text.substring(i)));

    return RichText(
      text: TextSpan(style: style, children: spans),
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
    );
  }

  static final _tokens = RegExp(r'[A-Za-z0-9\u0600-\u06FF]+');
  static List<String> _extractTerms(String? q) {
    if (q == null || q.isEmpty) return const [];
    return _tokens.allMatches(q).map((m) => m.group(0)!).where((t) => t.length > 1).toList();
  }
}
