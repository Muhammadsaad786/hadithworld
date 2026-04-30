import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';

class HadithDetailScreen extends StatefulWidget {
  final String collectionSlug;
  final int hadithNumber;
  const HadithDetailScreen({
    super.key,
    required this.collectionSlug,
    required this.hadithNumber,
  });

  @override
  State<HadithDetailScreen> createState() => _HadithDetailScreenState();
}

class _HadithDetailScreenState extends State<HadithDetailScreen> {
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final collection = await HadithDb.instance.collection(widget.collectionSlug);
    final hadith =
        await HadithDb.instance.hadith(widget.collectionSlug, widget.hadithNumber);
    final book = hadith != null
        ? await HadithDb.instance.book(widget.collectionSlug, hadith.bookNumber)
        : null;
    return _Data(collection!, book, hadith!);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Hadith')),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!;
          final hadith = data.hadith;
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final muted = isDark ? AppColors.darkMuted : AppColors.textMuted;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Reference card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? const [AppColors.darkSurface, AppColors.darkCard]
                          : [AppColors.primary.withOpacity(0.06), Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                        color: isDark ? AppColors.darkDivider : AppColors.divider),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        data.collection.nameEn,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Reference: ${data.collection.nameEn} ${hadith.hadithNumber}'
                        '${data.book != null ? '  •  Book ${hadith.bookNumber}: ${data.book!.nameEn}' : ''}',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                      if (hadith.grade != null && hadith.grade!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFF2E7D32).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(
                                color: const Color(0xFF2E7D32).withOpacity(0.4)),
                          ),
                          child: Text(
                            hadith.grade!,
                            style: const TextStyle(
                              color: Color(0xFF2E7D32),
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                if (appState.showArabic && hadith.textAr.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: isDark ? AppColors.darkDivider : AppColors.divider),
                    ),
                    child: Directionality(
                      textDirection: TextDirection.rtl,
                      child: SelectableText(
                        hadith.textAr,
                        style: AppTheme.arabicStyle(
                          fontSize: appState.arabicFontSize,
                          color: Theme.of(context).colorScheme.onSurface,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ),
                if (appState.showEnglish && hadith.textEn.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardTheme.color,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                          color: isDark ? AppColors.darkDivider : AppColors.divider),
                    ),
                    child: SelectableText(
                      hadith.textEn,
                      style: TextStyle(
                        fontSize: appState.englishFontSize,
                        height: 1.6,
                        color: Theme.of(context).colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: Icon(
                          appState.isBookmarked(hadith.id)
                              ? Icons.bookmark
                              : Icons.bookmark_border,
                        ),
                        label: Text(
                          appState.isBookmarked(hadith.id) ? 'Bookmarked' : 'Bookmark',
                        ),
                        onPressed: () => appState.toggleBookmark(hadith.id),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        icon: const Icon(Icons.copy_outlined),
                        label: const Text('Copy'),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _shareText(hadith, data)));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Hadith copied to clipboard'),
                              duration: Duration(seconds: 2),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.share_outlined),
                        label: const Text('Share'),
                        onPressed: () => Share.share(_shareText(hadith, data)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  String _shareText(Hadith h, _Data d) {
    final buf = StringBuffer();
    if (h.textAr.isNotEmpty) {
      buf.writeln(h.textAr);
      buf.writeln();
    }
    if (h.textEn.isNotEmpty) {
      buf.writeln(h.textEn);
      buf.writeln();
    }
    buf.writeln('— ${d.collection.nameEn} ${h.hadithNumber}');
    if (h.grade != null && h.grade!.isNotEmpty) buf.writeln('Grade: ${h.grade}');
    buf.writeln('\nShared from Hadiths World');
    return buf.toString();
  }
}

class _Data {
  final Collection collection;
  final Book? book;
  final Hadith hadith;
  _Data(this.collection, this.book, this.hadith);
}
