import 'package:flutter/material.dart';

import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/hadith_card.dart';
import 'hadith_detail_screen.dart';
import 'home_screen.dart';

class BookmarksScreen extends StatefulWidget {
  const BookmarksScreen({super.key});

  @override
  State<BookmarksScreen> createState() => _BookmarksScreenState();
}

class _BookmarksScreenState extends State<BookmarksScreen> {
  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.textMuted;

    return Scaffold(
      appBar: AppBar(title: const Text('Bookmarks')),
      body: FutureBuilder<_Data>(
        future: _load(appState.bookmarks),
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!;
          if (data.hadiths.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border, size: 64, color: muted),
                    const SizedBox(height: 12),
                    Text(
                      'No bookmarks yet',
                      style: TextStyle(color: muted, fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Tap the bookmark icon on any hadith to save it for later.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: data.hadiths.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, i) {
              final h = data.hadiths[i];
              final coll = data.collections.firstWhere(
                (c) => c.slug == h.collectionSlug,
                orElse: () => Collection(
                  slug: h.collectionSlug,
                  nameEn: h.collectionSlug,
                  nameAr: '',
                  shortCode: '',
                  orderIdx: 0,
                  hadithCount: 0,
                  bookCount: 0,
                ),
              );
              return HadithCard(
                hadith: h,
                collection: coll,
                appState: appState,
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => HadithDetailScreen(
                      collectionSlug: h.collectionSlug,
                      hadithNumber: h.hadithNumber,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<_Data> _load(List<int> ids) async {
    final hs = await HadithDb.instance.hadithsByIds(ids);
    final colls = await HadithDb.instance.collections();
    return _Data(hs, colls);
  }
}

class _Data {
  final List<Hadith> hadiths;
  final List<Collection> collections;
  _Data(this.hadiths, this.collections);
}
