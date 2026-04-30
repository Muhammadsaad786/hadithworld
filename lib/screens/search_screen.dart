import 'dart:async';

import 'package:flutter/material.dart';

import '../data/hadith_db.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/hadith_card.dart';
import 'hadith_detail_screen.dart';
import 'home_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  String _query = '';
  String? _collectionFilter;
  List<Collection> _collections = const [];
  List<SearchHit> _results = const [];
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    HadithDb.instance.collections().then((c) {
      if (mounted) setState(() => _collections = c);
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () => _run(q));
  }

  Future<void> _run(String q) async {
    setState(() {
      _query = q;
      _loading = q.trim().isNotEmpty;
    });
    if (q.trim().isEmpty) {
      setState(() => _results = const []);
      return;
    }
    final hits = await HadithDb.instance.search(q, collectionSlug: _collectionFilter);
    if (!mounted) return;
    setState(() {
      _results = hits;
      _loading = false;
    });
    if (hits.isNotEmpty) {
      AppStateProvider.of(context).pushSearchQuery(q);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: Padding(
          padding: const EdgeInsets.only(right: 12),
          child: TextField(
            controller: _controller,
            autofocus: true,
            style: const TextStyle(color: Colors.white, fontSize: 15),
            cursorColor: Colors.white,
            decoration: InputDecoration(
              hintText: 'Search hadiths (English or Arabic)…',
              hintStyle: TextStyle(color: Colors.white.withOpacity(0.6)),
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              fillColor: Colors.transparent,
              filled: false,
              contentPadding: EdgeInsets.zero,
              suffixIcon: _controller.text.isEmpty
                  ? null
                  : IconButton(
                      icon: const Icon(Icons.close, color: Colors.white70),
                      onPressed: () {
                        _controller.clear();
                        _onChanged('');
                      },
                    ),
            ),
            onChanged: _onChanged,
            onSubmitted: _run,
          ),
        ),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              children: [
                _FilterChip(
                  label: 'All',
                  selected: _collectionFilter == null,
                  onTap: () {
                    setState(() => _collectionFilter = null);
                    _run(_query);
                  },
                ),
                for (final c in _collections)
                  _FilterChip(
                    label: c.shortCode,
                    tooltip: c.nameEn,
                    selected: _collectionFilter == c.slug,
                    onTap: () {
                      setState(() => _collectionFilter = c.slug);
                      _run(_query);
                    },
                  ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _query.trim().isEmpty
                    ? _EmptyHelp(
                        history: appState.searchHistory,
                        onTap: (q) {
                          _controller.text = q;
                          _run(q);
                        },
                        onClear: appState.clearSearchHistory,
                      )
                    : _results.isEmpty
                        ? Center(
                            child: Text(
                              'No hadiths match "$_query"',
                              style: TextStyle(
                                color: isDark ? AppColors.darkMuted : AppColors.textMuted,
                              ),
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                            itemCount: _results.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 10),
                            itemBuilder: (context, i) {
                              final hit = _results[i];
                              final coll = _collections.firstWhere(
                                (c) => c.slug == hit.hadith.collectionSlug,
                                orElse: () => Collection(
                                  slug: hit.hadith.collectionSlug,
                                  nameEn: hit.hadith.collectionSlug,
                                  nameAr: '',
                                  shortCode: '',
                                  orderIdx: 0,
                                  hadithCount: 0,
                                  bookCount: 0,
                                ),
                              );
                              return HadithCard(
                                hadith: hit.hadith,
                                collection: coll,
                                highlight: _query,
                                appState: appState,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => HadithDetailScreen(
                                      collectionSlug: hit.hadith.collectionSlug,
                                      hadithNumber: hit.hadith.hadithNumber,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final String? tooltip;
  final bool selected;
  final VoidCallback onTap;
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final chip = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: AppColors.primary,
        labelStyle: TextStyle(
          color: selected ? Colors.white : null,
          fontWeight: FontWeight.w600,
          fontSize: 12.5,
        ),
      ),
    );
    return tooltip != null ? Tooltip(message: tooltip!, child: chip) : chip;
  }
}

class _EmptyHelp extends StatelessWidget {
  final List<String> history;
  final void Function(String) onTap;
  final VoidCallback onClear;
  const _EmptyHelp({required this.history, required this.onTap, required this.onClear});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final muted = isDark ? AppColors.darkMuted : AppColors.textMuted;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
      children: [
        Text(
          'Search tips',
          style: TextStyle(
            color: muted,
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        _Tip(icon: Icons.abc, text: 'Type English words — e.g. "mercy", "prayer", "patience"'),
        _Tip(icon: Icons.translate, text: 'Or Arabic words — e.g. "رحمة"، "الصلاة"'),
        _Tip(
          icon: Icons.filter_alt_outlined,
          text: 'Tap a collection chip to narrow your search',
        ),
        if (history.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Text(
                'Recent searches',
                style: TextStyle(
                  color: muted,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const Spacer(),
              TextButton(onPressed: onClear, child: const Text('Clear')),
            ],
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final q in history)
                ActionChip(label: Text(q), onPressed: () => onTap(q)),
            ],
          ),
        ],
      ],
    );
  }
}

class _Tip extends StatelessWidget {
  final IconData icon;
  final String text;
  const _Tip({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13.5))),
        ],
      ),
    );
  }
}
