class Book {
  final String? id;
  final String? title;
  final String? authorName;
  final String? authorKey;
  final String? coverUrl;
  final String? publishDate;
  final String? description;
  final int? firstPublishYear;
  final List<String>? isbn;
  final int? numberOfPages;

  Book({
    this.id,
    this.title,
    this.authorName,
    this.authorKey,
    this.coverUrl,
    this.publishDate,
    this.description,
    this.firstPublishYear,
    this.isbn,
    this.numberOfPages,
  });

  // Para resultados de búsqueda
  factory Book.fromSearchJson(Map<String, dynamic> json) {
    // Intentar obtener la URL de la portada
    String? coverUrl;
    if (json['cover_i'] != null) {
      coverUrl = 'https://covers.openlibrary.org/b/id/${json['cover_i']}-L.jpg';
    } else if (json['isbn'] != null && json['isbn'].isNotEmpty) {
      coverUrl = 'https://covers.openlibrary.org/b/isbn/${json['isbn'][0]}-L.jpg';
    }

    return Book(
      id: json['key']?.toString(),
      title: json['title'],
      authorName: json['author_name'] != null && json['author_name'].isNotEmpty 
          ? json['author_name'][0] 
          : null,
      authorKey: json['author_key'] != null && json['author_key'].isNotEmpty 
          ? json['author_key'][0] 
          : null,
      coverUrl: coverUrl,
      firstPublishYear: json['first_publish_year'],
      isbn: json['isbn']?.cast<String>(),
    );
  }

  // Para detalles del libro
  factory Book.fromDetailsJson(Map<String, dynamic> json, {String? id}) {
    String? description;
    if (json['description'] != null) {
      if (json['description'] is Map) {
        description = json['description']['value'];
      } else {
        description = json['description'].toString();
      }
    }

    return Book(
      id: id,
      title: json['title'],
      description: description,
      publishDate: json['publish_date'],
      coverUrl: json['covers'] != null && json['covers'].isNotEmpty
          ? 'https://covers.openlibrary.org/b/id/${json['covers'][0]}-L.jpg'
          : null,
    );
  }
}