import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:book_explorer/screens/book_detail_screen.dart';
import 'package:book_explorer/services/open_library_service.dart';
import 'package:book_explorer/models/book.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = 'programming';
  List<dynamic> _searchResults = [];
  bool _isLoading = false;
  String? _errorMessage;
  
  final OpenLibraryService _service = OpenLibraryService();
  final List<String> _suggestions = [
    'programming',
    'fantasy',
    'science fiction',
    'mystery',
    'history',
    'biography',
    'romance',
    'philosophy',
  ];

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {});
    });
    _performSearch(_searchQuery);
  }

  Future<void> _performSearch(String query) async {
    if (query.isEmpty) return;
    
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await _service.searchBooks(query);
      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bottomPadding = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
    
          SliverAppBar(
            expandedHeight: 100, 
            floating: true,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Book Explorer',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 18, // Texto más pequeño
                  fontWeight: FontWeight.w600,
                ),
              ),
              centerTitle: false,
              titlePadding: const EdgeInsets.only(left: 20, bottom: 12), 
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(60), 
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8), 
                child: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.grey[900] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search for books...',
                      hintStyle: const TextStyle(fontSize: 14), 
                      border: InputBorder.none,
                      prefixIcon: const Icon(Icons.search, size: 20), 
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 20),
                              onPressed: () {
                                _searchController.clear();
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12), 
                    ),
                    onSubmitted: (value) {
                      if (value.isNotEmpty) {
                        setState(() {
                          _searchQuery = value;
                        });
                        _performSearch(value);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),

          
          SliverToBoxAdapter(
            child: SizedBox(
              height: 40, 
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: _suggestions.length,
                itemBuilder: (context, index) {
                  final suggestion = _suggestions[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: FilterChip(
                      label: Text(
                        suggestion,
                        style: const TextStyle(fontSize: 12), 
                      ),
                      selected: _searchQuery == suggestion,
                      onSelected: (selected) {
                        setState(() {
                          _searchQuery = suggestion;
                          _searchController.text = suggestion;
                        });
                        _performSearch(suggestion);
                      },
                      backgroundColor: isDark ? Colors.grey[900] : Colors.grey[100],
                      selectedColor: Theme.of(context).colorScheme.primary,
                      labelStyle: TextStyle(
                        color: _searchQuery == suggestion
                            ? Colors.white
                            : isDark
                                ? Colors.white70
                                : Colors.black87,
                        fontSize: 12,
                      ),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap, 
                      visualDensity: VisualDensity.compact, 
                    ),
                  );
                },
              ),
            ),
          ),

          
          if (_isLoading)
            const SliverFillRemaining(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: CircularProgressIndicator(),
                ),
              ),
            )
          else if (_errorMessage != null)
            SliverFillRemaining(
              child: Center(
                child: SingleChildScrollView( 
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: 48, 
                        color: Colors.red[300],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Error loading books',
                        style: Theme.of(context).textTheme.titleMedium, 
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Could not connect to Open Library',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14, 
                        ),
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: () => _performSearch(_searchQuery),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(100, 36), 
                        ),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else if (_searchResults.isEmpty)
            SliverFillRemaining(
              child: Center(
                child: SingleChildScrollView( 
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.menu_book_outlined,
                        size: 64, 
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16), 
                      Text(
                        'No books found',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 20, 
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Try a different search term',
                        style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            )
          else
            
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                12, 
                8, 
                12, 
                bottomPadding + 8, 
              ),
              sliver: SliverGrid(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65, 
                  crossAxisSpacing: 12, 
                  mainAxisSpacing: 12, 
                ),
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      columnCount: 2,
                      duration: const Duration(milliseconds: 500),
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: _buildBookCard(
                            Book.fromSearchJson(_searchResults[index])
                          ),
                        ),
                      ),
                    );
                  },
                  childCount: _searchResults.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBookCard(Book book) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BookDetailScreen(book: book),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10), // Reducido de 12 a 10
          color: Theme.of(context).cardColor,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8, // Reducido
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Book Cover - Proporciones ajustadas
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(10),
                ),
                child: book.coverUrl != null
                    ? CachedNetworkImage(
                        imageUrl: book.coverUrl!,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[300],
                          child: const Center(
                            child: SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[300],
                          child: const Icon(
                            Icons.menu_book,
                            size: 30, // Reducido de 40 a 30
                            color: Colors.grey,
                          ),
                        ),
                      )
                    : Container(
                        color: Colors.grey[300],
                        child: const Center(
                          child: Icon(
                            Icons.menu_book,
                            size: 30,
                            color: Colors.grey,
                          ),
                        ),
                      ),
              ),
            ),
            
            // Book Info - Padding reducido
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(6), // Reducido de 8 a 6
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      book.title ?? 'Unknown Title',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 12, // Reducido de 14 a 12
                      ),
                    ),
                    const SizedBox(height: 2), // Reducido de 4 a 2
                    Text(
                      book.authorName ?? 'Unknown Author',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11, // Reducido de 12 a 11
                        color: Colors.grey[600],
                      ),
                    ),
                    if (book.firstPublishYear != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        '${book.firstPublishYear}',
                        style: TextStyle(
                          fontSize: 10, // Reducido de 11 a 10
                          color: Colors.grey[500],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}