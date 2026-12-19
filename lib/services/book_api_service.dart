import 'dart:convert';
import 'package:http/http.dart' as http;

class BookResource {
  final String title;
  final String author;
  final int? firstPublishYear;
  final String? coverUrl;
  final String? workKey;
  final String? iaId;
  final String ebookAccess;

  BookResource({
    required this.title,
    required this.author,
    this.firstPublishYear,
    this.coverUrl,
    this.workKey,
    this.iaId,
    this.ebookAccess = 'no_ebook',
  });

  bool get isFreeToRead => ebookAccess == 'public' && iaId != null;
  bool get hasOnlineReader => iaId != null;

  /// Direct URL to read the book on Internet Archive (or Open Library page fallback)
  String get readUrl {
    if (iaId != null && iaId!.isNotEmpty) {
      return 'https://archive.org/details/$iaId';
    }
    if (workKey != null && workKey!.isNotEmpty) {
      return 'https://openlibrary.org$workKey';
    }
    return 'https://openlibrary.org/search?q=${Uri.encodeComponent(title)}';
  }

  String get openLibraryUrl {
    if (workKey != null && workKey!.isNotEmpty) {
      return 'https://openlibrary.org$workKey';
    }
    return 'https://openlibrary.org/search?q=${Uri.encodeComponent(title)}';
  }

  factory BookResource.fromJson(Map<String, dynamic> json) {
    final coverId = json['cover_i'];
    final authors = json['author_name'] as List<dynamic>?;
    final iaList = json['ia'] as List<dynamic>?;
    return BookResource(
      title: json['title'] ?? 'Untitled',
      author: (authors != null && authors.isNotEmpty)
          ? authors.first.toString()
          : 'Unknown Author',
      firstPublishYear: json['first_publish_year'] as int?,
      coverUrl: coverId != null
          ? 'https://covers.openlibrary.org/b/id/$coverId-M.jpg'
          : null,
      workKey: json['key'] as String?,
      iaId: (iaList != null && iaList.isNotEmpty) ? iaList.first.toString() : null,
      ebookAccess: (json['ebook_access'] as String?) ?? 'no_ebook',
    );
  }
}

class BookApiService {
  static Future<List<BookResource>> searchBooks(
    String query, {
    bool readableOnly = false,
  }) async {
    if (query.trim().isEmpty) {
      throw Exception('Please enter a subject or book title to search.');
    }

    final filterParam = readableOnly ? '&has_fulltext=true' : '';
    final url = Uri.parse(
      'https://openlibrary.org/search.json?q=${Uri.encodeComponent(query.trim())}$filterParam&limit=12',
    );

    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final List<dynamic> docs = data['docs'] ?? [];
      return docs
          .map((item) => BookResource.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('API Error: Failed to fetch books (${response.statusCode})');
    }
  }

  /// Fetch full book description from Open Library Works API
  static Future<String> fetchBookDescription(String? workKey) async {
    if (workKey == null || workKey.isEmpty) {
      return 'No summary available for this book. Tap "Read Book Online" below to open it on Open Library.';
    }

    try {
      final url = Uri.parse('https://openlibrary.org$workKey.json');
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final desc = data['description'];
        if (desc is String && desc.trim().isNotEmpty) {
          return desc.trim();
        }
        if (desc is Map && desc['value'] is String) {
          return (desc['value'] as String).trim();
        }
      }
    } catch (_) {
      // Fall through to clean fallback text
    }

    return 'No summary text is listed on Open Library for this edition. Tap "Read Book Online" below to preview or read the book directly.';
  }
}
