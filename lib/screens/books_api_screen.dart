import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/book_api_service.dart';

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
          const SnackBar(
            content: Text('Could not open browser to read this book.'),
            backgroundColor: Color(0xFFA61C1C),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error opening book link: $e'),
          backgroundColor: const Color(0xFFA61C1C),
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
                        color: const Color(0xFF2C4A6E),
                        border: Border.all(color: const Color(0xFF222222)),
                        borderRadius: BorderRadius.circular(3),
                      ),
                      clipBehavior: Clip.hardEdge,
                      child: book.coverUrl != null
                          ? Image.network(
                              book.coverUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => const Icon(
                                Icons.menu_book,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.menu_book, color: Colors.white),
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
                                color: Colors.grey.shade700,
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
              backgroundColor: const Color(0xFFB8333A),
              foregroundColor: Colors.white,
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
          color: const Color(0xFFEDF7F0),
          border: Border.all(color: const Color(0xFF1E5631)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: const Text(
          'Free to Read',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E5631),
          ),
        ),
      );
    } else if (book.hasOnlineReader) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(
          color: const Color(0xFFEEF4FA),
          border: Border.all(color: const Color(0xFF2C4A6E)),
          borderRadius: BorderRadius.circular(3),
        ),
        child: const Text(
          'Borrow / Preview',
          style: TextStyle(
            fontSize: 10.5,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E3A5F),
          ),
        ),
      );
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F4F4),
        border: Border.all(color: Colors.grey.shade600),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Text(
        'Book Info',
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: Colors.grey.shade800,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Free Books (Open Library API)'),
        backgroundColor: const Color(0xFFB8333A),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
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
                    decoration: const InputDecoration(
                      hintText: 'Search subject (e.g. Networking, Math)',
                      isDense: true,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(color: Color(0xFF444444)),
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
                      backgroundColor: const Color(0xFF2C4A6E),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                        side: const BorderSide(color: Color(0xFF222222), width: 1.3),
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
                      color: const Color(0xFFEEF4FA),
                      border: Border.all(color: const Color(0xFF2C4A6E)),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      topic,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E3A5F),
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
                  activeColor: const Color(0xFFB8333A),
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
                  color: const Color(0xFFFDECEC),
                  border: Border.all(color: const Color(0xFFA61C1C), width: 1.2),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.error_outline, color: Color(0xFFA61C1C), size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Color(0xFF9B1C1C), fontSize: 13),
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
                                  color: Colors.white,
                                  border: Border.all(
                                    color: const Color(0xFF333333),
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
                                        color: const Color(0xFF2C4A6E),
                                        border: Border.all(color: const Color(0xFF222222)),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      clipBehavior: Clip.hardEdge,
                                      child: book.coverUrl != null
                                          ? Image.network(
                                              book.coverUrl!,
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, _, _) => const Icon(
                                                Icons.menu_book,
                                                color: Colors.white,
                                              ),
                                            )
                                          : const Icon(
                                              Icons.menu_book,
                                              color: Colors.white,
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
                                              color: Colors.grey.shade800,
                                            ),
                                          ),
                                          if (book.firstPublishYear != null) ...[
                                            const SizedBox(height: 2),
                                            Text(
                                              'First Published: ${book.firstPublishYear}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600,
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
                                                      const Color(0xFF222222),
                                                  side: const BorderSide(
                                                    color: Color(0xFF333333),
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
                                                      const Color(0xFF2C4A6E),
                                                  foregroundColor: Colors.white,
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
    );
  }
}
