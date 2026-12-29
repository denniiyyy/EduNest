import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/book_api_service.dart';
import '../theme/app_colors.dart';
import '../widgets/gradient_bar.dart';
import '../widgets/pattern_background.dart';

class BooksApiScreen extends StatefulWidget {
  const BooksApiScreen({super.key});

  @override
  State<BooksApiScreen> createState() => _BooksApiScreenState();
}

class _BooksApiScreenState extends State<BooksApiScreen> {
  final _searchController = TextEditingController(text: 'Cybersecurity');
  final List<String> _quickTopics = const [
    'Cybersecurity',
    'Mobile Computing',
    'Artificial Intelligence',
    'Mathematics',
    'Python',
    'Study Skills',
  ];

  List<BookResource> _books = [];
  bool _isLoading = false;
  bool _readableOnly = true;
  String? _errorMessage;
  bool _hasSearched = false;

  @override
  void initState() {
    super.initState();
    _performSearch('Cybersecurity');
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _errorMessage = 'Please enter a subject or book title before searching.';
        _books = [];
        _hasSearched = true;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _hasSearched = true;
    });

    try {
      final results = await BookApiService.searchBooks(
        query,
        readableOnly: _readableOnly,
      );
      if (!mounted) return;
      setState(() {
        _books = results;
        _isLoading = false;
        if (results.isEmpty) {
          _errorMessage = 'No books found for "$query". Try another subject keyword.';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _books = [];
        _errorMessage =
            'Unable to fetch books from Open Library API. Check your internet connection.\n($e)';
      });
    }
  }

  Future<void> _openBookReader(String urlString) async {
    final uri = Uri.parse(urlString);
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Could not open browser to read this book.'),
            backgroundColor: AppColors.of(context).error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening book link: $e'),
          backgroundColor: AppColors.of(context).error,
        ),
      );
    }
  }

  Future<void> _showBookDetailsDialog(BookResource book) async {
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          book.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        content: SizedBox(
          width: 340,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 60,
                      height: 84,
                      decoration: BoxDecoration(
                        color: AppColors.of(ctx).adminText,
                        border: Border.all(color: AppColors.of(ctx).border),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: book.coverUrl != null
                          ? Image.network(
                              book.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Icon(
                                Icons.menu_book,
                                color: AppColors.of(ctx).onFilled,
                              ),
                            )
                          : Icon(Icons.menu_book, color: AppColors.of(ctx).onFilled),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Author: ${book.author}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (book.firstPublishYear != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              'Published: ${book.firstPublishYear}',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.of(ctx).secondaryText,
                              ),
                            ),
                          ],
                          const SizedBox(height: 6),
                          _buildAccessBadge(book),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  'Book Summary',
                  style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 6),
                FutureBuilder<String>(
                  future: BookApiService.fetchBookDescription(book.workKey),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CircularProgressIndicator()),
                      );
                    }
                    return Text(
                      snapshot.data ?? 'No summary available.',
                      style: const TextStyle(fontSize: 13, height: 1.4),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _openBookReader(book.readUrl);
            },
            icon: const Icon(Icons.open_in_new, size: 16),
            label: Text(
              book.hasOnlineReader ? 'Read Book Online' : 'View on Open Library',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.of(ctx).primary,
              foregroundColor: AppColors.of(ctx).onFilled,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAccessBadge(BookResource book) {
    if (book.isFreeToRead) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.of(context).successTint,
          border: Border.all(color: AppColors.of(context).successText),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          'Free to Read',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: AppColors.of(context).successText,
          ),
        ),
      );
    } else if (book.hasOnlineReader) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: AppColors.of(context).adminTint,
          border: Border.all(color: AppColors.of(context).adminText),
          borderRadius: BorderRadius.circular(3),
        ),
        child: Text(
          'Borrow / Preview',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: AppColors.of(context).adminText,
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.of(context).mutedFill,
        border: Border.all(color: AppColors.of(context).secondaryText),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        'Book Info',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: AppColors.of(context).secondaryText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Free Books (Open Library API)'),
        flexibleSpace: const GradientBar(),
        backgroundColor: AppColors.of(context).gradientEdge,
        foregroundColor: AppColors.of(context).onFilled,
        elevation: 0,
      ),
      body: PatternBackground(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Search Row
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      textInputAction: TextInputAction.search,
                      onSubmitted: _performSearch,
                      decoration: InputDecoration(
                        hintText: 'Search subject (e.g. Networking, Math)',
                        isDense: true,
                        filled: true,
                        fillColor: AppColors.of(context).card,
                        border: const OutlineInputBorder(),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: AppColors.of(context).border),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    height: 44,
                    child: ElevatedButton(
                      onPressed: _isLoading
                          ? null
                          : () => _performSearch(_searchController.text),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.of(context).admin,
                        disabledBackgroundColor: AppColors.of(context).disabledButton,
                        foregroundColor: AppColors.of(context).onFilled,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5),
                          side: BorderSide(color: AppColors.of(context).border, width: 1.3),
                        ),
                      ),
                      child: const Text('Search'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Quick Topic Tags
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: _quickTopics.map((topic) {
                  return InkWell(
                    onTap: () {
                      _searchController.text = topic;
                      _performSearch(topic);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: AppColors.of(context).adminTint,
                        border: Border.all(color: AppColors.of(context).adminText),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        topic,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.of(context).adminText,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),

              // Readable eBooks Filter Checkbox
              Row(
                children: [
                  Checkbox(
                    value: _readableOnly,
                    activeColor: AppColors.of(context).accent,
                    visualDensity: VisualDensity.compact,
                    onChanged: (val) {
                      setState(() => _readableOnly = val ?? true);
                      _performSearch(_searchController.text);
                    },
                  ),
                  const Expanded(
                    child: Text(
                      'Show readable online eBooks only',
                      style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),

              // Error Box
              if (_errorMessage != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: AppColors.of(context).errorTint,
                    border: Border.all(color: AppColors.of(context).errorText, width: 1.2),
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.error_outline, color: AppColors.of(context).errorText, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: AppColors.of(context).errorText, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),

              // Loading / Results
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : !_hasSearched
                        ? const Center(
                            child: Text('Search a topic above to load free books.'),
                          )
                        : ListView.builder(
                            itemCount: _books.length,
                            itemBuilder: (context, index) {
                              final book = _books[index];
                              return InkWell(
                                onTap: () => _showBookDetailsDialog(book),
                                child: Container(
                                  margin: const EdgeInsets.only(bottom: 10),
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: AppColors.of(context).card,
                                    border: Border.all(
                                      color: AppColors.of(context).border,
                                      width: 1.2,
                                    ),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 50,
                                        height: 70,
                                        decoration: BoxDecoration(
                                          color: AppColors.of(context).adminText,
                                          border: Border.all(color: AppColors.of(context).border),
                                          borderRadius: BorderRadius.circular(3),
                                        ),
                                        clipBehavior: Clip.hardEdge,
                                        child: book.coverUrl != null
                                            ? Image.network(
                                                book.coverUrl!,
                                                fit: BoxFit.cover,
                                                errorBuilder: (_, _, _) => Icon(
                                                  Icons.menu_book,
                                                  color: AppColors.of(context).onFilled,
                                                ),
                                              )
                                            : Icon(
                                                Icons.menu_book,
                                                color: AppColors.of(context).onFilled,
                                              ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              book.title,
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              'Author: ${book.author}',
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                color: AppColors.of(context).secondaryText,
                                              ),
                                            ),
                                            if (book.firstPublishYear != null) ...[
                                              const SizedBox(height: 2),
                                              Text(
                                                'First Published: ${book.firstPublishYear}',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.of(context).secondaryText,
                                                ),
                                              ),
                                            ],
                                            const SizedBox(height: 8),
                                            Row(
                                              children: [
                                                _buildAccessBadge(book),
                                                const Spacer(),
                                                OutlinedButton(
                                                  onPressed: () =>
                                                      _showBookDetailsDialog(book),
                                                  style: OutlinedButton.styleFrom(
                                                    foregroundColor:
                                                        AppColors.of(context).text,
                                                    side: BorderSide(
                                                      color: AppColors.of(context).border,
                                                    ),
                                                    visualDensity: VisualDensity.compact,
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Details',
                                                    style: TextStyle(fontSize: 12),
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                ElevatedButton(
                                                  onPressed: () =>
                                                      _openBookReader(book.readUrl),
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor:
                                                        AppColors.of(context).admin,
                                                    foregroundColor: AppColors.of(context).onFilled,
                                                    elevation: 0,
                                                    visualDensity: VisualDensity.compact,
                                                    padding: const EdgeInsets.symmetric(
                                                      horizontal: 10,
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Read',
                                                    style: TextStyle(fontSize: 12),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
