/// Data models representing collections, books, and hadiths.
///
/// These are plain value types hydrated directly from SQLite rows.

class Collection {
  final String slug;
  final String nameEn;
  final String nameAr;
  final String shortCode;
  final int orderIdx;
  final int hadithCount;
  final int bookCount;

  const Collection({
    required this.slug,
    required this.nameEn,
    required this.nameAr,
    required this.shortCode,
    required this.orderIdx,
    required this.hadithCount,
    required this.bookCount,
  });

  factory Collection.fromRow(Map<String, Object?> r) => Collection(
        slug: r['slug'] as String,
        nameEn: r['name_en'] as String,
        nameAr: r['name_ar'] as String,
        shortCode: r['short_code'] as String,
        orderIdx: r['order_idx'] as int,
        hadithCount: r['hadith_count'] as int,
        bookCount: r['book_count'] as int,
      );
}

class Book {
  final String collectionSlug;
  final int bookNumber;
  final String nameEn;
  final int? hadithFirst;
  final int? hadithLast;

  const Book({
    required this.collectionSlug,
    required this.bookNumber,
    required this.nameEn,
    this.hadithFirst,
    this.hadithLast,
  });

  int get hadithCount {
    if (hadithFirst == null || hadithLast == null) return 0;
    return (hadithLast! - hadithFirst! + 1).clamp(0, 1 << 30);
  }

  factory Book.fromRow(Map<String, Object?> r) => Book(
        collectionSlug: r['collection_slug'] as String,
        bookNumber: r['book_number'] as int,
        nameEn: r['name_en'] as String,
        hadithFirst: r['hadith_first'] as int?,
        hadithLast: r['hadith_last'] as int?,
      );
}

class Hadith {
  final int id;
  final String collectionSlug;
  final int bookNumber;
  final int hadithNumber;
  final int? arabicNumber;
  final String textEn;
  final String textAr;
  final String? grade;

  const Hadith({
    required this.id,
    required this.collectionSlug,
    required this.bookNumber,
    required this.hadithNumber,
    required this.arabicNumber,
    required this.textEn,
    required this.textAr,
    this.grade,
  });

  factory Hadith.fromRow(Map<String, Object?> r) => Hadith(
        id: r['id'] as int,
        collectionSlug: r['collection_slug'] as String,
        bookNumber: r['book_number'] as int,
        hadithNumber: r['hadith_number'] as int,
        arabicNumber: r['arabic_number'] as int?,
        textEn: (r['text_en'] as String?) ?? '',
        textAr: (r['text_ar'] as String?) ?? '',
        grade: r['grade'] as String?,
      );
}

class SearchHit {
  final Hadith hadith;
  final String snippet;
  const SearchHit(this.hadith, this.snippet);
}
