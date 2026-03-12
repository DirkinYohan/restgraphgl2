import 'dart:convert';
import 'package:http/http.dart' as http;

class OpenLibraryService {
  static const String _baseUrl = 'https://openlibrary.org';
  
  Future<List<dynamic>> searchBooks(String query) async {
    final response = await http.get(
      Uri.parse('$_baseUrl/search.json?q=$query&limit=20&fields=key,title,author_name,author_key,first_publish_year,isbn,cover_i'),
      headers: {
        'User-Agent': 'BookExplorer/1.0',
      },
    );
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return data['docs'] ?? [];
    } else {
      throw Exception('Failed to search books: ${response.statusCode}');
    }
  }
  
  Future<Map<String, dynamic>> getBookDetails(String workId) async {
    // Asegurar que workId tenga el formato correcto
    if (!workId.startsWith('/works/')) {
      workId = '/works/$workId';
    }
    
    final response = await http.get(
      Uri.parse('$_baseUrl$workId.json'),
      headers: {
        'User-Agent': 'BookExplorer/1.0',
      },
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get book details: ${response.statusCode}');
    }
  }

  Future<Map<String, dynamic>> getAuthorDetails(String authorId) async {
    if (!authorId.startsWith('/authors/')) {
      authorId = '/authors/$authorId';
    }
    
    final response = await http.get(
      Uri.parse('$_baseUrl$authorId.json'),
      headers: {
        'User-Agent': 'BookExplorer/1.0',
      },
    );
    
    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to get author details: ${response.statusCode}');
    }
  }
}