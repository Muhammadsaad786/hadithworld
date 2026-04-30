import 'package:flutter/material.dart';

import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/collection_avatar.dart';
import 'book_screen.dart';

class CollectionScreen extends StatefulWidget {
  final String slug;
  const CollectionScreen({super.key, required this.slug});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  late Future<_Data> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_Data> _load() async {
    final coll = await HadithDb.instance.collection(widget.slug);
    final books = await HadithDb.instance.books(widget.slug);
    return _Data(coll!, books);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<_Data>(
        future: _future,
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snap.data!;
          return CustomScrollView(
            slivers: [
              SliverAppBar(
                pinned: true,
                expandedHeight: 170,
                backgroundColor: AppColors.primary,
                iconTheme: const IconThemeData(color: Colors.white),
                flexibleSpace: FlexibleSpaceBar(
                  titlePadding: const EdgeInsets.only(left: 56, bottom: 12, right: 16),
                  title: Text(
                    data.collection.nameEn,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  background: _CollectionHeader(collection: data.collection),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 6),
                  child: Row(
                    children: [
                      const Text('Books',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      const Spacer(),
                      Text(
                        '${data.books.length} books',
                        style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkMuted
                              : AppColors.textMuted,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                sliver: SliverList.separated(
                  itemCount: data.books.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 8),
                  itemBuilder: (context, i) {
                    final book = data.books[i];
                    return _BookTile(book: book, collection: data.collection);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Data {
  final Collection collection;
  final List<Book> books;
  _Data(this.collection, this.books);
}

class _CollectionHeader extends StatelessWidget {
  final Collection collection;
  const _CollectionHeader({required this.collection});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 72, 20, 56),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CollectionAvatar(shortCode: collection.shortCode, seed: collection.slug, size: 62),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Directionality(
                  textDirection: TextDirection.rtl,
                  child: Text(
                    collection.nameAr,
                    style: AppTheme.arabicStyle(fontSize: 22, color: AppColors.accentSoft)
                        .copyWith(height: 1.3),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${collection.hadithCount} hadiths • ${collection.bookCount} books',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BookTile extends StatelessWidget {
  final Book book;
  final Collection collection;
  const _BookTile({required this.book, required this.collection});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.textMuted;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) =>
                BookScreen(collectionSlug: book.collectionSlug, bookNumber: book.bookNumber),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 10, 12),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(isDark ? 0.22 : 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${book.bookNumber}',
                  style: TextStyle(
                    color: isDark ? AppColors.accentSoft : AppColors.primary,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      book.nameEn,
                      style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w600),
                    ),
                    if (book.hadithFirst != null && book.hadithLast != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${book.hadithFirst}–${book.hadithLast}  •  ${book.hadithCount} hadiths',
                        style: TextStyle(color: muted, fontSize: 11.5),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: muted),
            ],
          ),
        ),
      ),
    );
  }
}
