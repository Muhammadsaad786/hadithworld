import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/collection_avatar.dart';
import '../widgets/hadith_card.dart';
import 'bookmarks_screen.dart';
import 'collection_screen.dart';
import 'hadith_detail_screen.dart';
import 'search_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<_HomeBundle> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<_HomeBundle> _load() async {
    final collections = await HadithDb.instance.collections();
    final hotd = await HadithDb.instance.hadithOfTheDay();
    return _HomeBundle(collections, hotd);
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    return Scaffold(
      body: FutureBuilder<_HomeBundle>(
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
                expandedHeight: 190,
                backgroundColor: AppColors.primary,
                iconTheme: const IconThemeData(color: Colors.white),
                actions: [
                  IconButton(
                    tooltip: 'Bookmarks',
                    icon: const Icon(Icons.bookmark_outline, color: Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const BookmarksScreen()),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Settings',
                    icon: const Icon(Icons.settings_outlined, color: Colors.white),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                  const SizedBox(width: 4),
                ],
                flexibleSpace: const _HeroBanner(),
              ),
              SliverToBoxAdapter(child: _SearchBar()),
              if (data.hadithOfTheDay != null)
                SliverToBoxAdapter(
                  child: _HadithOfTheDay(
                    hadith: data.hadithOfTheDay!,
                    collection: data.collections.firstWhere(
                      (c) => c.slug == data.hadithOfTheDay!.collectionSlug,
                      orElse: () => data.collections.first,
                    ),
                    appState: appState,
                  ),
                ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        'Hadith Collections',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      const Spacer(),
                      Text(
                        '${data.collections.length} collections',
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
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList.separated(
                  itemCount: data.collections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) => _CollectionTile(collection: data.collections[i]),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _HomeBundle {
  final List<Collection> collections;
  final Hadith? hadithOfTheDay;
  _HomeBundle(this.collections, this.hadithOfTheDay);
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner();

  @override
  Widget build(BuildContext context) {
    return FlexibleSpaceBar(
      titlePadding: const EdgeInsets.only(left: 20, bottom: 14),
      title: const Text(
        'Hadiths World',
        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
      ),
      background: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primaryDark, AppColors.primary, AppColors.primaryLight],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -30,
              top: -10,
              child: Text(
                'ﷺ',
                style: TextStyle(
                  fontSize: 220,
                  color: Colors.white.withOpacity(0.05),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 64, 20, 56),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.accent.withOpacity(0.18),
                      border: Border.all(color: AppColors.accent.withOpacity(0.6)),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Encyclopedia of Hadiths',
                      style: TextStyle(
                        color: AppColors.accentSoft,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'The Prophetic Tradition',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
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
}

class _SearchBar extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 2),
      child: GestureDetector(
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => const SearchScreen()),
        ),
        child: AbsorbPointer(
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Search across 34,000+ hadiths…',
              prefixIcon: const Icon(Icons.search, color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}

class _HadithOfTheDay extends StatelessWidget {
  final Hadith hadith;
  final Collection collection;
  final AppState appState;
  const _HadithOfTheDay({
    required this.hadith,
    required this.collection,
    required this.appState,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Row(
              children: [
                const Icon(Icons.wb_sunny_outlined,
                    size: 16, color: AppColors.accent),
                const SizedBox(width: 6),
                Text(
                  'Hadith of the Day',
                  style: TextStyle(
                    color: Theme.of(context).brightness == Brightness.dark
                        ? AppColors.accentSoft
                        : AppColors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
          HadithCard(
            hadith: hadith,
            collection: collection,
            appState: appState,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => HadithDetailScreen(
                  collectionSlug: hadith.collectionSlug,
                  hadithNumber: hadith.hadithNumber,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  final Collection collection;
  const _CollectionTile({required this.collection});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mutedColor = isDark ? AppColors.darkMuted : AppColors.textMuted;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => CollectionScreen(slug: collection.slug),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              CollectionAvatar(shortCode: collection.shortCode, seed: collection.slug),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      collection.nameEn,
                      style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Directionality(
                      textDirection: TextDirection.rtl,
                      child: Text(
                        collection.nameAr,
                        style: AppTheme.arabicStyle(fontSize: 16, color: mutedColor)
                            .copyWith(height: 1.4),
                        textAlign: TextAlign.right,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          '${_fmt(collection.hadithCount)} hadith',
                          style: TextStyle(color: mutedColor, fontSize: 12),
                        ),
                        const SizedBox(width: 12),
                        Text('•', style: TextStyle(color: mutedColor)),
                        const SizedBox(width: 12),
                        Text(
                          '${collection.bookCount} books',
                          style: TextStyle(color: mutedColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textMuted),
            ],
          ),
        ),
      ),
    );
  }

  String _fmt(int n) {
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }
}

/// Inherited widget exposing [AppState] to the widget tree.
class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({super.key, required AppState super.notifier, required super.child});

  static AppState of(BuildContext context) {
    final widget = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(widget != null, 'AppStateProvider not found in widget tree');
    return widget!.notifier!;
  }
}
