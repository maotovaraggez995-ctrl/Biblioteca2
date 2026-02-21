import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/book.dart';

class BookService {
  static final BookService _instance = BookService._internal();
  factory BookService() => _instance;
  BookService._internal();

  final String baseUrl = 'http://localhost:3000/api/books';

  // Obtener libros destacados
  Future<List<Book>> getFeaturedBooks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/featured'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching featured books: $e');
    }
    
    // Retornar datos de ejemplo mientras tanto
    return Book.getSampleBooks().take(5).toList();
  }

  // Obtener novedades
  Future<List<Book>> getNewArrivals() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/new-arrivals'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching new arrivals: $e');
    }
    
    // Retornar datos de ejemplo mientras tanto
    return Book.getSampleBooks().reversed.take(5).toList();
  }

  // Obtener libros por categoría
  Future<List<Book>> getBooksByCategory(String category) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/category/$category'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error fetching books by category: $e');
    }
    
    return [];
  }

  // Buscar libros
  Future<List<Book>> searchBooks(String query) async {
    if (query.isEmpty) return [];
    
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/search?q=$query'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      print('Error searching books: $e');
    }
    
    // Búsqueda local de ejemplo
    return Book.getSampleBooks()
        .where((book) =>
            book.title.toLowerCase().contains(query.toLowerCase()) ||
            book.author.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }
}