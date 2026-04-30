import 'package:flutter/material.dart';

import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/hadith_card.dart';
import 'hadith_detail_screen.dart';
import 'home_screen.dart';

class BookScreen extends StatefulWidget {
  final String collectionSlug;
  final int bookNumber;
  const BookScreen({super.key, required this.collectionSlug, required this.bookNumber});

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final collection = await HadithDb.instance.collection(widget.collectionSlug);
    final book = await HadithDb.instance.book(widget.collectionSlug, widget.bookNumber);
    final hadiths =
        await HadithDb.instance.hadithsInBook(widget.collectionSlug, widget.bookNumber);
    return _Data(collection!, book!, hadiths);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Book')),
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) return const Center(child: CircularProgressIndicator());
          final data = snap.data!;
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: data.hadiths.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              if (index == 0) {
                return _BookHeader(collection: data.collection, book: data.book);
              }
              final h = data.hadiths[index - 1];
              return HadithCard(
                hadith: h,
                collection: data.collection,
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
}

class _Data {
  final Collection collection;
  final Book book;
  final List<Hadith> hadiths;
  _Data(this.collection, this.book, this.hadiths);
}

class _BookHeader extends StatelessWidget {
  final Collection collection;
  final Book book;
  const _BookHeader({required this.collection, required this.book});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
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
          color: isDark ? AppColors.darkDivider : AppColors.divider,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.accent.withOpacity(0.18),
                  border: Border.all(color: AppColors.accent.withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  'Book ${book.bookNumber}',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                    letterSpacing: 0.4,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  collection.nameEn,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: isDark ? AppColors.darkMuted : AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            book.nameEn,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
